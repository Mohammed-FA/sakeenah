using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;

namespace Sakeenah.Infrastructure.Services;

/// <summary>Read side for the mobile app.</summary>
public class SyncService(SakeenahDb db, TimeProvider clock)
{
    private DateTime Now => clock.GetUtcNow().UtcDateTime;

    /// <summary>Everything that changed after <paramref name="since"/>; 0 or an unknown version returns a full copy.</summary>
    public async Task<SyncPayload> GetAsync(long since, string language, CancellationToken ct)
    {
        // Read the version first: a change committed meanwhile is then delivered twice, never missed.
        var version = await db.CurrentVersionAsync(ct);
        var full = since <= 0 || since > version;
        var changed = await db.ReminderMessages.IgnoreQueryFilters().AsNoTracking().Include(m => m.Category)
            .Where(m => full ? m.DeletedAtUtc == null && m.IsActive && m.PublishedAtUtc != null : m.Version > since)
            .OrderBy(m => m.SortOrder).ThenBy(m => m.Id).ToListAsync(ct);
        var visible = changed.ToLookup(m => m.IsVisibleToApp(Now) && m.Category!.IsActive && m.Category.DeletedAtUtc == null);

        var recent = Now.AddDays(-30);
        var announcements = await db.NotificationHistory.AsNoTracking().Include(h => h.QueueItem)
            .Where(h => h.SentAtUtc > recent && (full || h.Version > since)).OrderByDescending(h => h.SentAtUtc).Take(20).ToListAsync(ct);

        return new(full, version,
            [.. visible[true].Select(ToSync)],
            full ? [] : [.. visible[false].Select(m => m.Id)],
            await SchedulesAsync(ct), await CategoriesAsync(ct), await ContentAsync(ct),
            [.. announcements.Select(h => new SyncAnnouncement(h.QueueItemId, Pick(language, h.QueueItem!.TitleAr, h.QueueItem.TitleEn),
                Pick(language, h.QueueItem.BodyAr, h.QueueItem.BodyEn), h.QueueItem.Route, h.SentAtUtc))]);
    }

    public static string Pick(string language, string ar, string? en) => language == "en" && !string.IsNullOrWhiteSpace(en) ? en : ar;

    private static SyncReminder ToSync(ReminderMessage m) => new(m.Id, m.Category!.Key, m.TitleAr, m.BodyAr, m.TitleEn, m.BodyEn, m.IconKey,
        m.SoundKey, m.Priority, m.SortOrder, m.IsActive, m.StartAtUtc, m.ExpireAtUtc, m.Version);

    public async Task<Paged<SyncReminder>> RemindersAsync(PagedQuery q, string? category, CancellationToken ct)
    {
        var now = Now;
        var all = db.ReminderMessages.AsNoTracking().Include(m => m.Category)
            .Where(m => m.IsActive && m.PublishedAtUtc != null && (m.ExpireAtUtc == null || m.ExpireAtUtc > now) && m.Category!.IsActive
                && (category == null || m.Category.Key == category));
        var rows = await all.OrderBy(m => m.SortOrder).ThenBy(m => m.Id).Skip((q.Page - 1) * q.PageSize).Take(q.PageSize).ToListAsync(ct);
        return new([.. rows.Select(ToSync)], q.Page, q.PageSize, await all.CountAsync(ct));
    }

    public async Task<IReadOnlyList<SyncSchedule>> SchedulesAsync(CancellationToken ct)
    {
        var now = Now;
        var defaults = await db.ReminderSettings.AsNoTracking().SingleAsync(ct);
        var rows = await db.ReminderSchedules.AsNoTracking().AsSplitQuery().Include(s => s.Campaign!).ThenInclude(c => c.Categories)
            .Where(s => s.IsActive && s.Campaign!.IsActive && (s.Campaign.EndAtUtc == null || s.Campaign.EndAtUtc > now))
            .OrderBy(s => s.Id).ToListAsync(ct);
        // An empty category list means "all", so a campaign whose categories are all switched off must not be sent.
        return [.. rows.Where(s => s.Campaign!.Categories.Count == 0 || s.Campaign.Categories.Any(c => c.IsActive)).Select(s => SyncSchedule.From(s, defaults))];
    }

    public async Task<IReadOnlyList<SyncCategory>> CategoriesAsync(CancellationToken ct) =>
        await db.ReminderCategories.AsNoTracking().Where(c => c.IsActive).OrderBy(c => c.SortOrder)
            .Select(c => new SyncCategory(c.Key, c.NameAr, c.NameEn, c.IconKey)).ToListAsync(ct);

    private async Task<IReadOnlyList<SyncContent>> ContentAsync(CancellationToken ct) =>
        await db.ContentItems.AsNoTracking().Where(c => c.IsActive).OrderBy(c => c.Key)
            .Select(c => new SyncContent(c.Key, c.TitleAr, c.BodyAr, c.BodyEn)).ToListAsync(ct);
}
