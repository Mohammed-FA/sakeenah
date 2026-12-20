using System.ComponentModel.DataAnnotations;
using System.Text;
using Microsoft.AspNetCore.Cors;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Infrastructure.Data;
using Sakeenah.Infrastructure.Services;

namespace Sakeenah.Api.Controllers;

/// <summary>Public, read-only content for the mobile app. No account and no personal data.</summary>
[ApiController, Route("api/v1"), AllowAnonymous, Produces("application/json"), EnableCors("public")]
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

    /// <summary>
    /// Published duas as a calendar feed. On iPhone the calendar is the only free way for a web app to alert while closed.
    /// Times are floating (no time zone), so each phone reads them in its own local time and no location is needed.
    /// </summary>
    [HttpGet("calendar/duas.ics"), Produces("text/calendar"), ResponseCache(Duration = 3600)]
    public async Task<IActionResult> DuaCalendar([Range(30, 1440)] int every = 60, [Range(0, 23)] int from = 8, [Range(1, 24)] int to = 22, CancellationToken ct = default)
    {
        var now = DateTime.UtcNow;
        var texts = await db.ReminderMessages.AsNoTracking()
            .Where(m => m.IsActive && m.DeletedAtUtc == null && m.PublishedAtUtc != null && (m.ExpireAtUtc == null || m.ExpireAtUtc > now) && (m.StartAtUtc == null || m.StartAtUtc <= now))
            .OrderBy(m => m.SortOrder).ThenBy(m => m.Id).Select(m => m.BodyAr).ToListAsync(ct);
        return Content(DuaCalendarFeed.Build(texts, every, from, to, now), "text/calendar; charset=utf-8");
    }

    [HttpGet("media/{id:int}"), ResponseCache(Duration = 86400)]
    public async Task<IActionResult> Media(int id, CancellationToken ct)
    {
        var m = await db.MediaAssets.AsNoTracking().Where(x => x.Id == id).Select(x => new { x.ContentType, x.Data!.Bytes }).SingleOrDefaultAsync(ct);
        return m == null ? NotFound() : File(m.Bytes, m.ContentType);
    }
}

public record AppConfig(long ContentVersion, string? MinimumAppVersion, string? LatestAppVersion, string? SupportEmail);

public static class DuaCalendarFeed
{
    public static string Build(IReadOnlyList<string> texts, int every, int from, int to, DateTime nowUtc)
    {
        var slots = Enumerable.Range(0, 1440 / every).Select(i => i * every).Where(m => m >= from * 60 && m < to * 60).ToList();
        var days = slots.Count == 0 ? 0 : Math.Clamp(1000 / slots.Count, 1, 14);
        var sb = new StringBuilder();
        void Line(string s) => sb.Append(Fold(s)).Append("\r\n");
        foreach (var l in new[] { "BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Sakeenah//Duas//AR", "CALSCALE:GREGORIAN", "METHOD:PUBLISH",
                     "X-WR-CALNAME:أدعية سكينة", "REFRESH-INTERVAL;VALUE=DURATION:PT12H", "X-PUBLISHED-TTL:PT12H" }) Line(l);
        var stamp = nowUtc.ToString("yyyyMMdd'T'HHmmss'Z'");
        // Starts yesterday because "today" on the server may still be yesterday in the phone's time zone.
        var first = nowUtc.Date.AddDays(-1);
        for (var d = 0; texts.Count > 0 && d <= days; d++)
            for (var i = 0; i < slots.Count; i++)
            {
                var at = first.AddDays(d).AddMinutes(slots[i]);
                // Keyed by the slot, so a refresh replaces events instead of duplicating them.
                var text = Escape(texts[(int)((at.Ticks / TimeSpan.TicksPerDay * slots.Count + i) % texts.Count)]);
                var when = at.ToString("yyyyMMdd'T'HHmmss");
                foreach (var l in new[] { "BEGIN:VEVENT", $"UID:{when}-{every}@duas.sakeenah", $"DTSTAMP:{stamp}", $"DTSTART:{when}", "DURATION:PT1M",
                             "TRANSP:TRANSPARENT", $"SUMMARY:{text}", "BEGIN:VALARM", "ACTION:DISPLAY", "TRIGGER:PT0S", $"DESCRIPTION:{text}", "END:VALARM", "END:VEVENT" }) Line(l);
            }
        Line("END:VCALENDAR");
        return sb.ToString();
    }

    static string Escape(string s) => s.Replace("\\", "\\\\").Replace(";", "\\;").Replace(",", "\\,").Replace("\r", "").Replace("\n", "\\n");

    /// <summary>RFC 5545: lines of at most 75 bytes, never splitting a UTF-8 character.</summary>
    static string Fold(string s)
    {
        var sb = new StringBuilder();
        var bytes = 0;
        foreach (var r in s.EnumerateRunes())
        {
            var n = r.Utf8SequenceLength;
            if (bytes + n > 75) { sb.Append("\r\n "); bytes = 1; }
            sb.Append(r.ToString());
            bytes += n;
        }
        return sb.ToString();
    }
}
