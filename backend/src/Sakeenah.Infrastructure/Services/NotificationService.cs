using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;

namespace Sakeenah.Infrastructure.Services;

public class NotificationService(SakeenahDb db, ICurrentUser user, TimeProvider clock)
{
    private DateTime Now => clock.GetUtcNow().UtcDateTime;

    /// <summary>Queues an announcement. Repeating a key returns the first item instead of queuing a second one.</summary>
    public async Task<Guid> QueueAsync(NotificationInput i, DateTimeOffset? when, string idempotencyKey, CancellationToken ct)
    {
        if (string.IsNullOrWhiteSpace(idempotencyKey) || idempotencyKey.Length > 100) throw new RuleException("مفتاح منع التكرار غير صالح.", "Idempotency-Key");
        if (await ByKeyAsync(idempotencyKey, ct) is { } existing) return existing;
        var at = when?.UtcDateTime ?? Now;
        if (when != null && at <= Now) throw new RuleException("اختر موعداً في المستقبل.", nameof(ScheduledNotificationInput.ScheduledAtUtc));
        if (i.ImageId != null && !await db.MediaAssets.AnyAsync(m => m.Id == i.ImageId, ct)) throw new RuleException("الصورة غير موجودة.", nameof(i.ImageId));
        var item = new NotificationQueueItem
        {
            Id = Guid.CreateVersion7(), IdempotencyKey = idempotencyKey, TitleAr = i.TitleAr.Trim(), BodyAr = i.BodyAr.Trim(),
            TitleEn = ReminderService.Clean(i.TitleEn), BodyEn = ReminderService.Clean(i.BodyEn), Route = i.Route, ImageId = i.ImageId,
            ScheduledAtUtc = at, NextAttemptAtUtc = at, CreatedAtUtc = Now, CreatedBy = user.Name
        };
        db.Add(item);
        db.Audit(when == null ? "Send" : "Schedule", "Notification", item.Id.ToString(), item.TitleAr);
        try
        {
            await db.SaveChangesAsync(ct);
            return item.Id;
        }
        catch (DbUpdateException)
        {
            // Two identical requests arrived together: the unique index let one through.
            db.ChangeTracker.Clear();
            if (await ByKeyAsync(idempotencyKey, ct) is { } winner) return winner;
            throw;
        }
    }

    private Task<Guid?> ByKeyAsync(string key, CancellationToken ct) =>
        db.NotificationQueue.Where(q => q.IdempotencyKey == key).Select(q => (Guid?)q.Id).SingleOrDefaultAsync(ct);

    public async Task<Paged<NotificationDto>> HistoryAsync(PagedQuery q, QueueStatus? status, CancellationToken ct)
    {
        var rows = db.NotificationQueue.AsNoTracking().Where(x => status == null || x.Status == status);
        var page = await Project(rows.OrderByDescending(x => x.ScheduledAtUtc).ThenBy(x => x.Id).Skip((q.Page - 1) * q.PageSize).Take(q.PageSize)).ToListAsync(ct);
        return new(page, q.Page, q.PageSize, await rows.CountAsync(ct));
    }

    public async Task<NotificationDto> GetAsync(Guid id, CancellationToken ct) =>
        await Project(db.NotificationQueue.AsNoTracking().Where(x => x.Id == id)).SingleOrDefaultAsync(ct) ?? throw new NotFoundException();

    private static IQueryable<NotificationDto> Project(IQueryable<NotificationQueueItem> q) => q.Select(x => new NotificationDto(x.Id, x.TitleAr, x.BodyAr,
        x.Route, x.Status, x.ScheduledAtUtc, x.Attempts, x.LastError, x.CreatedBy, x.History == null ? null : x.History.SentAtUtc,
        x.History == null ? 0 : x.History.Targeted, x.History == null ? 0 : x.History.Accepted, x.History == null ? 0 : x.History.Rejected));

    public Task CancelAsync(Guid id, CancellationToken ct) => MoveAsync(id, "Cancel", QueueStatus.Pending, QueueStatus.Cancelled, "لا يمكن إلغاء إشعار بدأ إرساله.", ct);

    /// <summary>Devices that already accepted or permanently rejected the message are not contacted again.</summary>
    public Task RetryAsync(Guid id, CancellationToken ct) => MoveAsync(id, "Retry", QueueStatus.Failed, QueueStatus.Pending, "إعادة المحاولة متاحة للإشعارات الفاشلة فقط.", ct);

    private async Task MoveAsync(Guid id, string action, QueueStatus from, QueueStatus to, string error, CancellationToken ct)
    {
        var now = Now;
        // One atomic statement, so it cannot race with a dispatcher claiming the same row.
        var n = await db.NotificationQueue.Where(x => x.Id == id && x.Status == from)
            .ExecuteUpdateAsync(s => s.SetProperty(x => x.Status, to).SetProperty(x => x.Attempts, 0).SetProperty(x => x.NextAttemptAtUtc, now), ct);
        if (n == 0) throw new RuleException(error);
        db.Audit(action, "Notification", id.ToString());
        await db.SaveChangesAsync(ct);
    }
}
