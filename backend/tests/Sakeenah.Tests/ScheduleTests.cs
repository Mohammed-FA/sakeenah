using System.ComponentModel.DataAnnotations;
using Sakeenah.Application;
using Sakeenah.Domain;

namespace Sakeenah.Tests;

public class ScheduleTests
{
    private static readonly ReminderSettings Defaults = new() { DefaultIntervalMinutes = 120, MaximumDailyNotifications = 5, SelectionMode = SelectionMode.Sequential, QuietHoursStart = new(22, 0), QuietHoursEnd = new(7, 30) };

    [Fact]
    public void Empty_values_inherit_the_general_settings()
    {
        var s = SyncSchedule.From(new() { Campaign = new() }, Defaults);
        Assert.Equal((120, 5, "Sequential", 1320, 450), (s.IntervalMinutes, s.MaximumDailyNotifications, s.SelectionMode, s.QuietStartMinute, s.QuietEndMinute));
        Assert.Equal((480, 1320), (s.StartMinute, s.EndMinute));
        Assert.Empty(s.SpecificMinutes);
    }

    [Fact]
    public void Own_values_win_over_the_general_settings()
    {
        var s = SyncSchedule.From(new() { Campaign = new(), IntervalMinutes = 45, MaximumDailyNotifications = 2, SelectionMode = SelectionMode.Random, QuietHoursStart = new(0, 0), QuietHoursEnd = new(6, 0) }, Defaults);
        Assert.Equal((45, 2, "Random", 0, 360), (s.IntervalMinutes, s.MaximumDailyNotifications, s.SelectionMode, s.QuietStartMinute, s.QuietEndMinute));
    }

    [Fact]
    public void Daily_and_specific_times_become_minutes()
    {
        Assert.Equal([390], SyncSchedule.From(new() { Campaign = new(), ScheduleType = ScheduleType.Daily, StartTime = new(6, 30) }, Defaults).SpecificMinutes);
        Assert.Equal([60, 900], SyncSchedule.From(new() { Campaign = new(), ScheduleType = ScheduleType.SpecificTimes, SpecificMinutes = [900, 60, 900] }, Defaults).SpecificMinutes);
    }

    [Theory]
    [InlineData(14, false), InlineData(15, true), InlineData(1440, true), InlineData(1441, false)]
    public void Intervals_have_limits(int minutes, bool ok) => Assert.Equal(ok, Valid(new ScheduleInput { Name = "x", IntervalMinutes = minutes }));

    [Fact]
    public void Contradictions_are_refused()
    {
        Assert.False(Valid(new ScheduleInput { Name = "x", DaysOfWeek = 0 }));
        Assert.False(Valid(new ScheduleInput { Name = "x", StartTime = new(10, 0), EndTime = new(9, 0) }));
        Assert.False(Valid(new ScheduleInput { Name = "x", ScheduleType = ScheduleType.SpecificTimes }));
        Assert.False(Valid(new ScheduleInput { Name = "x", QuietHoursStart = new(9, 0) }));
        Assert.False(Valid(new ReminderInput { CategoryId = 1, TitleAr = "x", BodyAr = "x", SoundKey = "missing" }));
        Assert.False(Valid(new NotificationInput { TitleAr = "x", BodyAr = "x", Route = "https://evil.example" }));
        Assert.True(Valid(new NotificationInput { TitleAr = "x", BodyAr = "x", Route = "/adhkar/morning" }));
    }

    private static bool Valid(object o) => Validator.TryValidateObject(o, new(o), null, true);
}
