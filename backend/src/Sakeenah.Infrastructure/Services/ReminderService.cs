using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;

namespace Sakeenah.Infrastructure.Services;

public class ReminderService(SakeenahDb db, TimeProvider clock)
{
    private DateTime Now => clock.GetUtcNow().UtcDateTime;

    public async Task<Paged<ReminderDto>> ListAsync(ReminderQuery q, CancellationToken ct)
    {
        var now = Now;
        var rows = db.ReminderMessages.AsNoTracking();
        if (q.CategoryId is { } c) rows = rows.Where(m => m.CategoryId == c);
        if (!string.IsNullOrWhiteSpace(q.Search)) rows = rows.Where(m => m.TitleAr.Contains(q.Search) || m.BodyAr.Contains(q.Search) || m.TitleEn!.Contains(q.Search) || m.BodyEn!.Contains(q.Search));
        rows = q.State switch
        {
            "active" => rows.Where(m => m.IsActive && m.PublishedAtUtc != null && (m.ExpireAtUtc == null || m.ExpireAtUtc > now)),
            "inactive" => rows.Where(m => !m.IsActive),
            "draft" => rows.Where(m => m.PublishedAtUtc == null),
            "expired" => rows.Where(m => m.ExpireAtUtc <= now),
            _ => rows
        };
        var total = await rows.CountAsync(ct);
        var page = await rows.Include(m => m.Category).OrderBy(m => m.SortOrder).ThenBy(m => m.Id).Skip((q.Page - 1) * q.PageSize).Take(q.PageSize).ToListAsync(ct);
        return new([.. page.Select(ToDto)], q.Page, q.PageSize, total);
    }

    public async Task<ReminderDto> GetAsync(int id, CancellationToken ct) => ToDto(await FindAsync(id, ct));

    public async Task<ReminderDto> CreateAsync(ReminderInput input, CancellationToken ct)
    {
        var m = new ReminderMessage();
        await ApplyAsync(m, input, ct);
        db.Add(m);
        await db.SaveChangesAsync(ct);
        return await GetAsync(m.Id, ct);
    }

    public async Task<ReminderDto> UpdateAsync(int id, ReminderInput input, CancellationToken ct)
    {
        var m = await FindAsync(id, ct);
        if (input.RowVersion is { Length: > 0 } v) db.Entry(m).Property(x => x.RowVersion).OriginalValue = v;
        await ApplyAsync(m, input, ct);
        await db.SaveChangesAsync(ct);
        return await GetAsync(id, ct);
    }

    public async Task DeleteAsync(int id, CancellationToken ct)
    {
        db.Remove(await FindAsync(id, ct));
        await db.SaveChangesAsync(ct);
    }

    public async Task ToggleAsync(int id, CancellationToken ct)
    {
        var m = await FindAsync(id, ct);
        m.IsActive = !m.IsActive;
        await db.SaveChangesAsync(ct);
    }

    /// <summary>Publishes immediately, whatever start date was planned.</summary>
    public async Task PublishAsync(int id, CancellationToken ct)
    {
        var m = await FindAsync(id, ct);
        if (m.ExpireAtUtc <= Now) throw new RuleException("انتهت صلاحية هذا التذكير. عدّل تاريخ الانتهاء أولاً.");
        m.PublishedAtUtc = Now;
        m.StartAtUtc = null;
        m.IsActive = true;
        await db.SaveChangesAsync(ct);
    }

    /// <summary>The copy starts as a draft.</summary>
    public async Task<int> DuplicateAsync(int id, CancellationToken ct)
    {
        var m = await FindAsync(id, ct);
        var copy = new ReminderMessage
        {
            CategoryId = m.CategoryId, TitleAr = m.TitleAr, BodyAr = m.BodyAr, TitleEn = m.TitleEn, BodyEn = m.BodyEn, IconKey = m.IconKey,
            SoundKey = m.SoundKey, Priority = m.Priority, SortOrder = m.SortOrder + 1, StartAtUtc = m.StartAtUtc, ExpireAtUtc = m.ExpireAtUtc
        };
        db.Add(copy);
        await db.SaveChangesAsync(ct);
        return copy.Id;
    }

    private async Task<ReminderMessage> FindAsync(int id, CancellationToken ct) =>
        await db.ReminderMessages.Include(m => m.Category).SingleOrDefaultAsync(m => m.Id == id, ct) ?? throw new NotFoundException();

    private async Task ApplyAsync(ReminderMessage m, ReminderInput i, CancellationToken ct)
    {
        if (!await db.ReminderCategories.AnyAsync(c => c.Id == i.CategoryId, ct)) throw new RuleException("التصنيف غير موجود.", nameof(i.CategoryId));
        m.CategoryId = i.CategoryId;
        (m.TitleAr, m.BodyAr) = (i.TitleAr.Trim(), i.BodyAr.Trim());
        (m.TitleEn, m.BodyEn) = (Clean(i.TitleEn), Clean(i.BodyEn));
        (m.IconKey, m.SoundKey, m.Priority, m.SortOrder, m.IsActive) = (i.IconKey, i.SoundKey, i.Priority, i.SortOrder, i.IsActive);
        (m.StartAtUtc, m.ExpireAtUtc) = (i.StartAtUtc?.UtcDateTime, i.ExpireAtUtc?.UtcDateTime);
        m.PublishedAtUtc = i.IsPublished ? m.PublishedAtUtc ?? Now : null;
    }

    internal static string? Clean(string? s) => string.IsNullOrWhiteSpace(s) ? null : s.Trim();

    private static ReminderDto ToDto(ReminderMessage m) => new(m.Id, m.CategoryId, m.Category!.NameAr, m.TitleAr, m.BodyAr, m.TitleEn, m.BodyEn,
        m.IconKey, m.SoundKey, m.Priority, m.SortOrder, m.IsActive, m.PublishedAtUtc, m.StartAtUtc, m.ExpireAtUtc, m.CreatedAtUtc, m.UpdatedAtUtc,
        m.Version, m.RowVersion);
}
