using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;

namespace Sakeenah.Infrastructure.Services;

/// <summary>Edits a campaign together with its delivery rule, which is how the dashboard presents them.</summary>
public class ScheduleService(SakeenahDb db)
{
    private IQueryable<ReminderSchedule> Rows => db.ReminderSchedules.Include(s => s.Campaign!).ThenInclude(c => c.Categories);

    public async Task<Paged<ScheduleDto>> ListAsync(PagedQuery q, CancellationToken ct)
    {
        var rows = await Rows.AsNoTracking().OrderByDescending(s => s.Id).Skip((q.Page - 1) * q.PageSize).Take(q.PageSize).AsSplitQuery().ToListAsync(ct);
        return new([.. rows.Select(ToDto)], q.Page, q.PageSize, await db.ReminderSchedules.CountAsync(ct));
    }

    public async Task<ScheduleDto> GetAsync(int id, CancellationToken ct) => ToDto(await FindAsync(id, ct));

    public async Task<ScheduleDto> CreateAsync(ScheduleInput input, CancellationToken ct)
    {
        var s = new ReminderSchedule { Campaign = new() };
        await ApplyAsync(s, input, ct);
        db.Add(s);
        await db.SaveChangesAsync(ct);
        return ToDto(s);
    }

    public async Task<ScheduleDto> UpdateAsync(int id, ScheduleInput input, CancellationToken ct)
    {
        var s = await FindAsync(id, ct);
        if (input.RowVersion is { Length: > 0 } v)
        {
            db.Entry(s).Property(x => x.RowVersion).OriginalValue = v;
            db.Entry(s).State = EntityState.Modified; // checks the version even when only the campaign changed
        }
        await ApplyAsync(s, input, ct);
        await db.SaveChangesAsync(ct);
        return ToDto(s);
    }

    public async Task ToggleAsync(int id, CancellationToken ct)
    {
        var s = await FindAsync(id, ct);
        s.IsActive = !s.IsActive;
        await db.SaveChangesAsync(ct);
    }

    public async Task DeleteAsync(int id, CancellationToken ct)
    {
        var s = await FindAsync(id, ct);
        var campaign = s.Campaign!;
        s.DeletedAtUtc = campaign.DeletedAtUtc = DateTime.UtcNow;
        db.Audit("Deleted", nameof(ReminderSchedule), id.ToString(), campaign.Name);
        await db.SaveChangesAsync(ct);
    }

    private async Task<ReminderSchedule> FindAsync(int id, CancellationToken ct) =>
        await Rows.SingleOrDefaultAsync(s => s.Id == id, ct) ?? throw new NotFoundException();

    private async Task ApplyAsync(ReminderSchedule s, ScheduleInput i, CancellationToken ct)
    {
        var ids = i.CategoryIds.Distinct().ToList();
        var categories = await db.ReminderCategories.Where(c => ids.Contains(c.Id)).ToListAsync(ct);
        if (categories.Count != ids.Count) throw new RuleException("أحد التصنيفات غير موجود.", nameof(i.CategoryIds));
        var c = s.Campaign!;
        c.Name = i.Name.Trim();
        (c.StartAtUtc, c.EndAtUtc) = (i.StartAtUtc?.UtcDateTime, i.EndAtUtc?.UtcDateTime);
        c.Categories.RemoveAll(x => !ids.Contains(x.Id));
        c.Categories.AddRange(categories.Where(x => !c.Categories.Contains(x)).ToList());
        s.ScheduleType = i.ScheduleType;
        (s.IntervalMinutes, s.StartTime, s.EndTime) = (i.IntervalMinutes, i.StartTime, i.EndTime);
        s.SpecificMinutes = i.ScheduleType == ScheduleType.SpecificTimes ? [.. i.SpecificTimes.Select(t => t.Hour * 60 + t.Minute).Distinct().Order()] : [];
        (s.QuietHoursStart, s.QuietHoursEnd) = (i.QuietHoursStart, i.QuietHoursEnd);
        (s.MaximumDailyNotifications, s.DaysOfWeek, s.SelectionMode, s.IsActive) = (i.MaximumDailyNotifications, i.DaysOfWeek, i.SelectionMode, i.IsEnabled);
    }

    private static ScheduleDto ToDto(ReminderSchedule s) => new(s.Id, s.CampaignId, s.Campaign!.Name, [.. s.Campaign.Categories.Select(c => c.Id)],
        [.. s.Campaign.Categories.Select(c => c.NameAr)], s.Campaign.StartAtUtc, s.Campaign.EndAtUtc, s.ScheduleType, s.IntervalMinutes, s.StartTime, s.EndTime,
        [.. s.SpecificMinutes.Select(m => new TimeOnly(m / 60, m % 60))], s.QuietHoursStart, s.QuietHoursEnd, s.MaximumDailyNotifications,
        s.DaysOfWeek, s.SelectionMode, s.IsActive, s.UpdatedAtUtc, s.RowVersion);
}
