using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;
using Sakeenah.Infrastructure.Services;

namespace Sakeenah.Admin.Controllers;

public class NotificationsController(NotificationService notifications, DispatchService dispatch, SakeenahDb db, LocalTime time, IPushSender push) : PanelController
{
    private async Task<ViewResult> Form(NotificationForm f)
    {
        ViewData["Push"] = push.IsConfigured;
        ViewData["Images"] = await db.MediaAssets.AsNoTracking().OrderByDescending(m => m.Id).Take(50).ToListAsync(Ct);
        return View(nameof(Send), f);
    }

    /// <summary>The key is created with the form, so pressing the button twice still sends once.</summary>
    [Authorize(Permissions.Notifications)]
    public Task<ViewResult> Send() => Form(new() { Key = Guid.NewGuid().ToString("N") });

    [HttpPost, Authorize(Permissions.Notifications)]
    public async Task<IActionResult> Send(NotificationForm f)
    {
        var when = time.ToUtc(f.ScheduledLocal);
        var saved = await Save(async () =>
        {
            await notifications.QueueAsync(f, when, f.Key, Ct);
            if (when == null) await dispatch.RunAsync(TimeSpan.FromSeconds(20), Ct);
        }, when == null ? "تم تنفيذ طلب الإرسال. راجع النتيجة في السجل." : "تمت جدولة الإشعار.");
        if (!saved) return await Form(f);
        return User.IsInRole(Roles.SuperAdmin) || User.HasClaim(Permissions.ClaimType, Permissions.Logs) ? RedirectToAction(nameof(History)) : RedirectToAction(nameof(Send));
    }

    [Authorize(Permissions.Logs)]
    public async Task<IActionResult> History(QueueStatus? status, int page = 1)
    {
        var list = await notifications.HistoryAsync(new() { Page = Paging(page).Page, PageSize = PageSize }, status, Ct);
        SetPages(list.Page, list.Total);
        ViewData["Status"] = status;
        return View(list.Items);
    }

    [HttpPost, Authorize(Permissions.Notifications)]
    public Task<IActionResult> Cancel(Guid id) => Act(() => notifications.CancelAsync(id, Ct), "تم إلغاء الإشعار.", nameof(History));

    [HttpPost, Authorize(Permissions.Notifications)]
    public Task<IActionResult> Retry(Guid id) => Act(async () =>
    {
        await notifications.RetryAsync(id, Ct);
        await dispatch.RunAsync(TimeSpan.FromSeconds(20), Ct);
    }, "أُعيدت المحاولة. راجع النتيجة.", nameof(History));
}
