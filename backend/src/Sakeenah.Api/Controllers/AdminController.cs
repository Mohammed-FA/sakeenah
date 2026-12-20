using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;
using Sakeenah.Infrastructure.Services;

namespace Sakeenah.Api.Controllers;

public class LoginInput
{
    [Required, StringLength(256)] public string Email { get; set; } = "";
    [Required, StringLength(200)] public string Password { get; set; } = "";
    /// <summary>Required only for accounts with two-factor authentication.</summary>
    [StringLength(10)] public string? TwoFactorCode { get; set; }
}

public record LoginResult(string AccessToken, DateTime ExpiresAtUtc);

[ApiController, Route("api/v1/admin"), Authorize]
public class AdminController(ReminderService reminders, ScheduleService schedules, NotificationService notifications, DispatchService dispatch, StatisticsService statistics)
    : ControllerBase
{
    [HttpPost("auth/login"), AllowAnonymous, EnableRateLimiting("login")]
    [ProducesResponseType<LoginResult>(200), ProducesResponseType<ProblemDetails>(401)]
    public async Task<IActionResult> Login(LoginInput input, [FromServices] UserManager<AdminUser> users, [FromServices] SignInManager<AdminUser> signIn,
        [FromServices] JwtIssuer jwt, [FromServices] SakeenahDb db)
    {
        var user = await users.FindByEmailAsync(input.Email);
        var ok = user != null && (await signIn.CheckPasswordSignInAsync(user, input.Password, lockoutOnFailure: true)).Succeeded;
        if (ok && await users.GetTwoFactorEnabledAsync(user!))
        {
            ok = await users.VerifyTwoFactorTokenAsync(user!, TokenOptions.DefaultAuthenticatorProvider, input.TwoFactorCode?.Replace(" ", "") ?? "");
            if (!ok && !string.IsNullOrEmpty(input.TwoFactorCode)) await users.AccessFailedAsync(user!);
        }
        db.Audit(ok ? "Login" : "LoginFailed", "Api", userName: input.Email);
        await db.SaveChangesAsync();
        // One answer for every reason, so accounts cannot be discovered.
        if (!ok) return Problem(statusCode: 401, title: "بيانات الدخول غير صحيحة أو الحساب موقوف مؤقتاً.");
        var (token, expires) = await jwt.IssueAsync(user!, signIn);
        return Ok(new LoginResult(token, expires));
    }

    [HttpGet("reminders"), Authorize(Permissions.Reminders)]
    public Task<Paged<ReminderDto>> Reminders([FromQuery] ReminderQuery q, CancellationToken ct) => reminders.ListAsync(q, ct);

    [HttpPost("reminders"), Authorize(Permissions.Reminders)]
    public async Task<ActionResult<ReminderDto>> Create(ReminderInput input, CancellationToken ct) => StatusCode(201, await reminders.CreateAsync(input, ct));

    [HttpPut("reminders/{id:int}"), Authorize(Permissions.Reminders)]
    public Task<ReminderDto> Update(int id, ReminderInput input, CancellationToken ct) => reminders.UpdateAsync(id, input, ct);

    [HttpDelete("reminders/{id:int}"), Authorize(Permissions.Reminders)]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        await reminders.DeleteAsync(id, ct);
        return NoContent();
    }

    [HttpGet("schedules"), Authorize(Permissions.Schedules)]
    public Task<Paged<ScheduleDto>> Schedules([FromQuery] PagedQuery q, CancellationToken ct) => schedules.ListAsync(q, ct);

    [HttpPost("schedules"), Authorize(Permissions.Schedules)]
    public async Task<ActionResult<ScheduleDto>> CreateSchedule(ScheduleInput input, CancellationToken ct) => StatusCode(201, await schedules.CreateAsync(input, ct));

    [HttpPut("schedules/{id:int}"), Authorize(Permissions.Schedules)]
    public Task<ScheduleDto> UpdateSchedule(int id, ScheduleInput input, CancellationToken ct) => schedules.UpdateAsync(id, input, ct);

    /// <summary>Queues and submits now. Repeating the same Idempotency-Key never sends twice.</summary>
    [HttpPost("notifications/send"), Authorize(Permissions.Notifications)]
    public async Task<NotificationDto> Send(NotificationInput input, [FromHeader(Name = "Idempotency-Key"), Required] string key, CancellationToken ct)
    {
        var id = await notifications.QueueAsync(input, null, key, ct);
        await dispatch.RunAsync(TimeSpan.FromSeconds(20), ct); // whatever does not fit is finished by the scheduler
        return await notifications.GetAsync(id, ct);
    }

    [HttpPost("notifications/schedule"), Authorize(Permissions.Notifications)]
    public async Task<NotificationDto> ScheduleSend(ScheduledNotificationInput input, [FromHeader(Name = "Idempotency-Key"), Required] string key, CancellationToken ct) =>
        await notifications.GetAsync(await notifications.QueueAsync(input, input.ScheduledAtUtc, key, ct), ct);

    /// <summary>Counts describe submission to the push provider, not delivery to people.</summary>
    [HttpGet("notifications/history"), Authorize(Permissions.Logs)]
    public Task<Paged<NotificationDto>> History([FromQuery] PagedQuery q, QueueStatus? status, CancellationToken ct) => notifications.HistoryAsync(q, status, ct);

    [HttpGet("dashboard/statistics")]
    public Task<Statistics> Statistics(CancellationToken ct) => statistics.GetAsync(ct);
}
