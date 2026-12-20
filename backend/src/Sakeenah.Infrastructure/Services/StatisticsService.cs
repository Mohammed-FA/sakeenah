using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;

namespace Sakeenah.Infrastructure.Services;

public class StatisticsService(SakeenahDb db, TimeProvider clock)
{
    public async Task<Statistics> GetAsync(CancellationToken ct)
    {
        var now = clock.GetUtcNow().UtcDateTime;
        DateTime week = now.AddDays(-7), month = now.AddDays(-30), days = now.Date.AddDays(-13);
        var d = db.DeviceInstallations;
        var m = db.ReminderMessages.Where(x => x.PublishedAtUtc != null);
        var byDay = await db.SyncLogs.Where(l => l.CreatedAtUtc >= days).GroupBy(l => l.CreatedAtUtc.Date)
            .Select(g => new { g.Key, Count = g.Select(l => l.InstallationId).Distinct().Count() }).ToDictionaryAsync(x => DateOnly.FromDateTime(x.Key), x => x.Count, ct);
        return new(
            await d.CountAsync(ct),
            await d.CountAsync(x => x.LastSyncAtUtc >= week, ct),
            await d.CountAsync(x => x.LastSyncAtUtc >= month, ct),
            await d.CountAsync(x => x.Token != null && x.Preference!.PushEnabled, ct),
            await m.CountAsync(x => x.IsActive && (x.ExpireAtUtc == null || x.ExpireAtUtc > now) && (x.StartAtUtc == null || x.StartAtUtc <= now), ct),
            await m.CountAsync(ct),
            await db.ReminderSchedules.CountAsync(s => s.IsActive && s.Campaign!.IsActive && (s.Campaign.EndAtUtc == null || s.Campaign.EndAtUtc > now), ct),
            await db.NotificationQueue.CountAsync(q => q.Status == QueueStatus.Pending || q.Status == QueueStatus.Sending, ct),
            await db.NotificationQueue.CountAsync(q => q.Status == QueueStatus.Failed, ct),
            await db.NotificationHistory.SumAsync(h => (long)h.Accepted, ct),
            await db.NotificationHistory.SumAsync(h => (long)h.Rejected, ct),
            await d.MaxAsync(x => x.LastSyncAtUtc, ct),
            await db.CurrentVersionAsync(ct),
            await d.GroupBy(x => x.Platform).Select(g => new { g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.Count, ct),
            Enumerable.Range(0, 14).Select(i => DateOnly.FromDateTime(days.AddDays(i))).ToDictionary(x => x, x => byDay.GetValueOrDefault(x)));
    }
}
