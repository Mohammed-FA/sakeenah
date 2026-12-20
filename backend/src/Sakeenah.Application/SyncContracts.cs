using Sakeenah.Domain;

namespace Sakeenah.Application;

public record SyncPayload(bool Full, long Version, IReadOnlyList<SyncReminder> Reminders, IReadOnlyList<int> DeletedReminderIds,
    IReadOnlyList<SyncSchedule> Schedules, IReadOnlyList<SyncCategory> Categories, IReadOnlyList<SyncContent> Content,
    IReadOnlyList<SyncAnnouncement> Announcements);

public record SyncReminder(int Id, string Category, string TitleAr, string BodyAr, string? TitleEn, string? BodyEn, string IconKey,
    string SoundKey, int Priority, int SortOrder, bool IsActive, DateTime? StartAtUtc, DateTime? ExpireAtUtc, long Version);

public record SyncCategory(string Key, string NameAr, string? NameEn, string IconKey);
public record SyncContent(string Key, string TitleAr, string BodyAr, string? BodyEn);
public record SyncAnnouncement(Guid Id, string Title, string Body, string Route, DateTime SentAtUtc);

/// <summary>A delivery rule in the form the device planner uses: minutes after its own local midnight.</summary>
public record SyncSchedule(int IntervalMinutes, int StartMinute, int EndMinute, int? QuietStartMinute, int? QuietEndMinute,
    int MaximumDailyNotifications, int DaysOfWeek, string SelectionMode, IReadOnlyList<int> SpecificMinutes, DateTime? StartAtUtc,
    DateTime? ExpireAtUtc, IReadOnlyList<string> Categories)
{
    public static SyncSchedule From(ReminderSchedule s, ReminderSettings defaults)
    {
        static int Minute(TimeOnly t) => t.Hour * 60 + t.Minute;
        var quiet = s.QuietHoursStart != null ? (s.QuietHoursStart, s.QuietHoursEnd) : (defaults.QuietHoursStart, defaults.QuietHoursEnd);
        return new(
            s.IntervalMinutes ?? defaults.DefaultIntervalMinutes,
            Minute(s.StartTime),
            Minute(s.EndTime),
            quiet.Item1 is { } a ? Minute(a) : null,
            quiet.Item2 is { } b ? Minute(b) : null,
            s.MaximumDailyNotifications ?? defaults.MaximumDailyNotifications,
            s.DaysOfWeek,
            (s.SelectionMode ?? defaults.SelectionMode).ToString(),
            s.ScheduleType switch
            {
                ScheduleType.Daily => [Minute(s.StartTime)],
                ScheduleType.SpecificTimes => [.. s.SpecificMinutes.Distinct().Order()],
                _ => []
            },
            s.Campaign!.StartAtUtc,
            s.Campaign.EndAtUtc,
            [.. s.Campaign.Categories.Where(c => c.IsActive && c.DeletedAtUtc == null).Select(c => c.Key).Order()]);
    }
}
