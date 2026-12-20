using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;

namespace Sakeenah.Infrastructure.Services;

public record DispatchResult(int Processed, int Accepted, int Rejected);

/// <summary>
/// Sends queued announcements. Runs inside a request started by an external scheduler, because shared hosting stops
/// idle processes. Any number of runs may overlap: a row is claimed atomically, and each device has one log row.
/// </summary>
public class DispatchService(SakeenahDb db, IPushSender push, TimeProvider clock, ILogger<DispatchService> log)
{
    private const int MaxAttempts = 5;
    private static readonly TimeSpan Lock = TimeSpan.FromMinutes(5);
    private DateTime Now => clock.GetUtcNow().UtcDateTime;

    public async Task<DispatchResult> RunAsync(TimeSpan budget, CancellationToken ct)
    {
        var start = clock.GetTimestamp();
        bool OutOfTime() => clock.GetElapsedTime(start) >= budget;
        int processed = 0, accepted = 0, rejected = 0;
        while (!OutOfTime() && await ClaimAsync(ct) is { } item)
        {
            try
            {
                var h = await SendAsync(item, OutOfTime, ct);
                (processed, accepted, rejected) = (processed + 1, accepted + h.Accepted, rejected + h.Rejected);
            }
            catch (Exception e) when (e is not OperationCanceledException)
            {
                log.LogError(e, "Dispatch of {NotificationId} failed", item.Id);
                db.ChangeTracker.Clear();
                await ReleaseAsync(item, item.Attempts >= MaxAttempts ? QueueStatus.Failed : QueueStatus.Pending, Backoff(item.Attempts), "خطأ داخلي. راجع سجل الخادم.", ct);
            }
            db.ChangeTracker.Clear();
        }
        await CleanUpAsync(ct);
        return new(processed, accepted, rejected);
    }

    private async Task<NotificationQueueItem?> ClaimAsync(CancellationToken ct)
    {
        while (true)
        {
            DateTime now = Now, until = now + Lock;
            var due = db.NotificationQueue.Where(q => (q.Status == QueueStatus.Pending && q.NextAttemptAtUtc <= now)
                || (q.Status == QueueStatus.Sending && q.LockedUntilUtc < now));
            var id = await due.OrderBy(q => q.NextAttemptAtUtc).Select(q => (Guid?)q.Id).FirstOrDefaultAsync(ct);
            if (id == null) return null;
            var mine = Guid.NewGuid();
            var won = await due.Where(q => q.Id == id).ExecuteUpdateAsync(s => s.SetProperty(q => q.Status, QueueStatus.Sending)
                .SetProperty(q => q.Attempts, q => q.Attempts + 1).SetProperty(q => q.LockId, mine).SetProperty(q => q.LockedUntilUtc, until), ct);
            if (won == 1) return await db.NotificationQueue.AsNoTracking().SingleAsync(q => q.Id == id, ct);
        }
    }

    private async Task<NotificationHistory> SendAsync(NotificationQueueItem item, Func<bool> outOfTime, CancellationToken ct)
    {
        // Publishing first puts the announcement in every app's inbox at its next sync, with or without push.
        var history = await db.NotificationHistory.SingleOrDefaultAsync(h => h.QueueItemId == item.Id, ct);
        if (history == null)
        {
            db.Add(history = new() { QueueItemId = item.Id, SentAtUtc = Now });
            await db.SaveChangesAsync(ct);
        }
        if (!push.IsConfigured)
        {
            await ReleaseAsync(item, QueueStatus.Failed, TimeSpan.Zero, "خدمة Firebase غير مهيأة على الخادم. الإشعار متاح داخل التطبيق فقط.", ct);
            return history;
        }

        var image = item.ImageId == null ? null : await ImageUrlAsync(item.ImageId.Value, ct);
        var started = Now;
        while (true)
        {
            if (outOfTime())
            {
                await CountAsync(history, ct);
                await ReleaseAsync(item, QueueStatus.Pending, TimeSpan.Zero, null, ct, item.Attempts - 1);
                return history;
            }
            // Also renews the claim; losing it means another run took over after a stall.
            var until = Now + Lock;
            if (await db.NotificationQueue.Where(q => q.Id == item.Id && q.LockId == item.LockId)
                    .ExecuteUpdateAsync(s => s.SetProperty(q => q.LockedUntilUtc, until), ct) == 0) return history;

            var batch = await (
                from t in db.DeviceTokens
                join p in db.DevicePreferences on t.InstallationId equals p.InstallationId
                where p.PushEnabled && !db.NotificationDeliveryLogs.Any(l => l.QueueItemId == item.Id && l.InstallationId == t.InstallationId
                    && (l.Status != SubmissionStatus.Retry || l.UpdatedAtUtc >= started))
                orderby t.InstallationId
                select new { t.InstallationId, t.Token, p.Language }).AsNoTracking().Take(push.BatchSize).ToListAsync(ct);
            if (batch.Count == 0) break;

            // Recorded before sending: after a crash the outcome is unknown, and silence is better than a duplicate.
            var ids = batch.Select(x => x.InstallationId).ToList();
            var logs = await db.NotificationDeliveryLogs.Where(l => l.QueueItemId == item.Id && ids.Contains(l.InstallationId)).ToDictionaryAsync(l => l.InstallationId, ct);
            foreach (var id in ids)
            {
                if (!logs.TryGetValue(id, out var l)) db.Add(logs[id] = l = new() { QueueItemId = item.Id, InstallationId = id });
                (l.Status, l.UpdatedAtUtc) = (SubmissionStatus.Started, Now);
            }
            await db.SaveChangesAsync(ct);

            var dead = new List<string>();
            foreach (var group in batch.GroupBy(x => x.Language))
            {
                var targets = group.ToList();
                var message = new PushMessage(item.Id, SyncService.Pick(group.Key, item.TitleAr, item.TitleEn), SyncService.Pick(group.Key, item.BodyAr, item.BodyEn), item.Route, image);
                var results = await push.SendAsync(message, [.. targets.Select(x => x.Token)], ct);
                for (var i = 0; i < targets.Count; i++)
                {
                    var (l, r) = (logs[targets[i].InstallationId], results[i]);
                    l.Status = r.Accepted ? SubmissionStatus.Accepted : r.Retryable ? SubmissionStatus.Retry : SubmissionStatus.Rejected;
                    (l.ProviderMessageId, l.ErrorCode, l.UpdatedAtUtc) = (r.MessageId, r.Error, Now);
                    if (r.TokenInvalid) dead.Add(targets[i].Token);
                }
            }
            // The provider has already acted, so its answer is stored even if the caller has disconnected.
            await db.SaveChangesAsync(CancellationToken.None);
            if (dead.Count > 0) await db.DeviceTokens.Where(t => dead.Contains(t.Token)).ExecuteDeleteAsync(CancellationToken.None);
        }

        await CountAsync(history, ct);
        var retry = await db.NotificationDeliveryLogs.Where(l => l.QueueItemId == item.Id && l.Status == SubmissionStatus.Retry).Select(l => l.ErrorCode).ToListAsync(ct);
        if (retry.Count == 0) await ReleaseAsync(item, QueueStatus.Submitted, TimeSpan.Zero, null, ct);
        else await ReleaseAsync(item, item.Attempts >= MaxAttempts ? QueueStatus.Failed : QueueStatus.Pending, Backoff(item.Attempts), $"تعذّر الإرسال إلى {retry.Count} جهاز: {retry[0]}", ct);
        return history;
    }

    private static TimeSpan Backoff(int attempt) => TimeSpan.FromMinutes(Math.Pow(2, attempt));

    private async Task CountAsync(NotificationHistory h, CancellationToken ct)
    {
        var n = await db.NotificationDeliveryLogs.Where(l => l.QueueItemId == h.QueueItemId).GroupBy(l => l.Status).Select(g => new { g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.Count, ct);
        int total = n.Values.Sum(), ok = n.GetValueOrDefault(SubmissionStatus.Accepted), bad = n.GetValueOrDefault(SubmissionStatus.Rejected) + n.GetValueOrDefault(SubmissionStatus.Retry);
        // Not SaveChanges: statistics must not create a content version that every app would then download.
        await db.NotificationHistory.Where(x => x.Id == h.Id).ExecuteUpdateAsync(s => s.SetProperty(x => x.Targeted, total).SetProperty(x => x.Accepted, ok).SetProperty(x => x.Rejected, bad), ct);
        db.ChangeTracker.Clear();
        (h.Targeted, h.Accepted, h.Rejected) = (total, ok, bad);
    }

    private Task ReleaseAsync(NotificationQueueItem item, QueueStatus status, TimeSpan delay, string? error, CancellationToken ct, int? attempts = null)
    {
        var (next, n) = (Now + delay, attempts ?? item.Attempts);
        return db.NotificationQueue.Where(q => q.Id == item.Id && q.LockId == item.LockId).ExecuteUpdateAsync(s => s.SetProperty(q => q.Status, status)
            .SetProperty(q => q.NextAttemptAtUtc, next).SetProperty(q => q.LockId, (Guid?)null).SetProperty(q => q.LockedUntilUtc, (DateTime?)null)
            .SetProperty(q => q.LastError, error).SetProperty(q => q.Attempts, n), ct);
    }

    private async Task<string?> ImageUrlAsync(int id, CancellationToken ct)
    {
        var root = await db.ApplicationSettings.Where(s => s.Key == "PublicApiBaseUrl").Select(s => s.Value).SingleOrDefaultAsync(ct);
        return string.IsNullOrWhiteSpace(root) ? null : $"{root.TrimEnd('/')}/api/v1/media/{id}";
    }

    /// <summary>Keeps the database within a hosting quota and forgets devices that stopped using the app.</summary>
    private async Task CleanUpAsync(CancellationToken ct)
    {
        DateTime logs = Now.AddDays(-90), year = Now.AddDays(-365);
        await db.SyncLogs.Where(l => l.CreatedAtUtc < logs).ExecuteDeleteAsync(ct);
        // Logs of unfinished items stay: they are what prevents a second send.
        await db.NotificationDeliveryLogs.Where(l => l.UpdatedAtUtc < logs && db.NotificationQueue.Any(q => q.Id == l.QueueItemId
            && (q.Status == QueueStatus.Submitted || q.Status == QueueStatus.Cancelled))).ExecuteDeleteAsync(ct);
        await db.AuditLogs.Where(l => l.CreatedAtUtc < year).ExecuteDeleteAsync(ct);
        await db.DeviceInstallations.Where(d => (d.LastSyncAtUtc ?? d.CreatedAtUtc) < year).ExecuteDeleteAsync(ct);
    }
}
