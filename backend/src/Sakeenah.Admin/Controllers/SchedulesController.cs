using System.Globalization;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;
using Sakeenah.Infrastructure.Services;

namespace Sakeenah.Admin.Controllers;

[Authorize(Permissions.Schedules)]
public class SchedulesController(ScheduleService schedules, SakeenahDb db, LocalTime time) : PanelController
{
    public override async Task OnActionExecutionAsync(ActionExecutingContext ctx, ActionExecutionDelegate next)
    {
        ViewData["Categories"] = await db.ReminderCategories.AsNoTracking().OrderBy(c => c.SortOrder).ToListAsync(Ct);
        ViewData["Defaults"] = await db.ReminderSettings.AsNoTracking().SingleAsync(Ct);
        await next();
    }

    public async Task<IActionResult> Index(int page = 1)
    {
        var list = await schedules.ListAsync(new() { Page = Paging(page).Page, PageSize = PageSize }, Ct);
        SetPages(list.Page, list.Total);
        return View(list.Items);
    }

    public IActionResult Create() => View("Edit", new ScheduleForm());

    public async Task<IActionResult> Edit(int id)
    {
        ScheduleDto s;
        try
        {
            s = await schedules.GetAsync(id, Ct);
        }
        catch (NotFoundException)
        {
            return NotFound();
        }
        return View(new ScheduleForm
        {
            Name = s.Name, CategoryIds = [.. s.CategoryIds], StartLocal = time.ToLocal(s.StartAtUtc), EndLocal = time.ToLocal(s.EndAtUtc),
            ScheduleType = s.ScheduleType, IntervalMinutes = s.IntervalMinutes, StartTime = s.StartTime, EndTime = s.EndTime,
            TimesText = string.Join("، ", s.SpecificTimes.Select(t => t.ToString("HH:mm", CultureInfo.InvariantCulture))),
            QuietHoursStart = s.QuietHoursStart, QuietHoursEnd = s.QuietHoursEnd, MaximumDailyNotifications = s.MaximumDailyNotifications,
            Days = [.. Enumerable.Range(0, 7).Where(d => (s.DaysOfWeek & (1 << d)) != 0)], SelectionMode = s.SelectionMode, IsEnabled = s.IsEnabled, RowVersion = s.RowVersion
        });
    }

    [HttpPost]
    public Task<IActionResult> Create(ScheduleForm f) => SaveAsync(f, () => schedules.CreateAsync(f, Ct));

    [HttpPost]
    public Task<IActionResult> Edit(int id, ScheduleForm f) => SaveAsync(f, () => schedules.UpdateAsync(id, f, Ct));

    private async Task<IActionResult> SaveAsync(ScheduleForm f, Func<Task> work)
    {
        (f.StartAtUtc, f.EndAtUtc) = (time.ToUtc(f.StartLocal), time.ToUtc(f.EndLocal));
        f.DaysOfWeek = f.Days.Where(d => d is >= 0 and < 7).Aggregate(0, (mask, d) => mask | (1 << d));
        f.SpecificTimes = [];
        if (f.DaysOfWeek == 0) ModelState.AddModelError(nameof(f.Days), "اختر يوماً واحداً على الأقل.");
        if (f.EndAtUtc <= f.StartAtUtc) ModelState.AddModelError(nameof(f.EndLocal), "يجب أن تكون نهاية الحملة بعد بدايتها.");
        foreach (var part in (f.TimesText ?? "").Split([',', '،', ' ', '\n', '\r'], StringSplitOptions.RemoveEmptyEntries))
        {
            if (TimeOnly.TryParseExact(part, ["H:mm", "HH:mm"], CultureInfo.InvariantCulture, DateTimeStyles.None, out var t)) f.SpecificTimes.Add(t);
            else ModelState.AddModelError(nameof(f.TimesText), $"الوقت «{part}» غير صالح. اكتبه بصيغة 13:30.");
        }
        ModelState.Remove(nameof(f.SpecificTimes)); // was empty when the form was bound
        if (f.ScheduleType == ScheduleType.SpecificTimes && f.SpecificTimes.Count is 0 or > 48) ModelState.AddModelError(nameof(f.TimesText), "أضف من وقت واحد إلى 48 وقتاً.");
        return await Save(work, "تم حفظ الجدولة.") ? RedirectToAction(nameof(Index)) : View("Edit", f);
    }

    [HttpPost]
    public Task<IActionResult> Toggle(int id) => Act(() => schedules.ToggleAsync(id, Ct), "تم تغيير حالة الجدولة.");

    [HttpPost]
    public Task<IActionResult> Delete(int id) => Act(() => schedules.DeleteAsync(id, Ct), "تم حذف الجدولة.");

    private Task<ReminderSettings> DefaultsAsync() => db.ReminderSettings.SingleAsync(Ct);

    public async Task<IActionResult> Recurrence()
    {
        var s = await DefaultsAsync();
        return View(new RecurrenceForm { DefaultIntervalMinutes = s.DefaultIntervalMinutes, MaximumDailyNotifications = s.MaximumDailyNotifications, SelectionMode = s.SelectionMode });
    }

    [HttpPost]
    public async Task<IActionResult> Recurrence(RecurrenceForm f) => await Save(async () =>
    {
        var s = await DefaultsAsync();
        (s.DefaultIntervalMinutes, s.MaximumDailyNotifications, s.SelectionMode) = (f.DefaultIntervalMinutes, f.MaximumDailyNotifications, f.SelectionMode);
        await db.SaveChangesAsync(Ct);
    }, "تم حفظ إعدادات التكرار.") ? RedirectToAction(nameof(Recurrence)) : View(f);

    public async Task<IActionResult> Quiet()
    {
        var s = await DefaultsAsync();
        return View(new QuietForm { QuietHoursStart = s.QuietHoursStart, QuietHoursEnd = s.QuietHoursEnd });
    }

    [HttpPost]
    public async Task<IActionResult> Quiet(QuietForm f) => await Save(async () =>
    {
        var s = await DefaultsAsync();
        (s.QuietHoursStart, s.QuietHoursEnd) = (f.QuietHoursStart, f.QuietHoursEnd);
        await db.SaveChangesAsync(Ct);
    }, "تم حفظ ساعات الهدوء.") ? RedirectToAction(nameof(Quiet)) : View(f);
}
