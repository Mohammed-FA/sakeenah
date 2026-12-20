using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Infrastructure.Data;
using Sakeenah.Infrastructure.Services;

namespace Sakeenah.Api.Controllers;

/// <summary>Public, read-only content for the mobile app. No account and no personal data.</summary>
[ApiController, Route("api/v1"), AllowAnonymous, Produces("application/json")]
public class AppController(SakeenahDb db, SyncService sync) : ControllerBase
{
    [HttpGet("app/config")]
    public async Task<AppConfig> Config(CancellationToken ct)
    {
        var s = await db.ApplicationSettings.AsNoTracking().ToDictionaryAsync(x => x.Key, x => x.Value, ct);
        return new(await db.CurrentVersionAsync(ct), s.GetValueOrDefault("MinimumAppVersion"), s.GetValueOrDefault("LatestAppVersion"), s.GetValueOrDefault("SupportEmail"));
    }

    [HttpGet("reminders")]
    public Task<Paged<SyncReminder>> Reminders([FromQuery] PagedQuery q, [StringLength(40)] string? category, CancellationToken ct) => sync.RemindersAsync(q, category, ct);

    [HttpGet("reminders/categories")]
    public Task<IReadOnlyList<SyncCategory>> Categories(CancellationToken ct) => sync.CategoriesAsync(ct);

    [HttpGet("reminders/schedule")]
    public Task<IReadOnlyList<SyncSchedule>> Schedule(CancellationToken ct) => sync.SchedulesAsync(ct);

    [HttpGet("content/version")]
    public async Task<object> Version(CancellationToken ct) => new { version = await db.CurrentVersionAsync(ct) };

    /// <summary>Changes after <paramref name="since"/>. Answers 304 when the ETag still names the current version.</summary>
    [HttpGet("content/sync")]
    [ProducesResponseType<SyncPayload>(200), ProducesResponseType(304)]
    public async Task<IActionResult> Sync([Range(0, long.MaxValue)] long since, [RegularExpression("ar|en")] string lang = "ar", CancellationToken ct = default)
    {
        var current = await db.CurrentVersionAsync(ct);
        Response.Headers.ETag = $"\"{current}\"";
        Response.Headers.CacheControl = "no-cache";
        if (since > 0 && Request.Headers.IfNoneMatch.ToString() == $"\"{current}\"") return StatusCode(304);
        var payload = await sync.GetAsync(since, lang, ct);
        Response.Headers.ETag = $"\"{payload.Version}\"";
        return Ok(payload);
    }

    [HttpGet("media/{id:int}"), ResponseCache(Duration = 86400)]
    public async Task<IActionResult> Media(int id, CancellationToken ct)
    {
        var m = await db.MediaAssets.AsNoTracking().Where(x => x.Id == id).Select(x => new { x.ContentType, x.Data!.Bytes }).SingleOrDefaultAsync(ct);
        return m == null ? NotFound() : File(m.Bytes, m.ContentType);
    }
}

public record AppConfig(long ContentVersion, string? MinimumAppVersion, string? LatestAppVersion, string? SupportEmail);
