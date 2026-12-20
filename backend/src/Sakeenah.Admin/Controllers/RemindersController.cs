using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;
using Sakeenah.Infrastructure.Services;

namespace Sakeenah.Admin.Controllers;

[Authorize(Permissions.Reminders)]
public class RemindersController(ReminderService reminders, SakeenahDb db, LocalTime time) : PanelController
{
    public override async Task OnActionExecutionAsync(ActionExecutingContext ctx, ActionExecutionDelegate next)
    {
        ViewData["Categories"] = new SelectList(await db.ReminderCategories.AsNoTracking().OrderBy(c => c.SortOrder).ToListAsync(Ct), "Id", "NameAr");
        await next();
    }

    public async Task<IActionResult> Index(ReminderQuery q)
    {
        if (!ModelState.IsValid) q = new();
        var page = await reminders.ListAsync(q, Ct);
        ViewData["Query"] = q;
        SetPages(page.Page, page.Total);
        return View(page);
    }

    public IActionResult Create() => View("Edit", new ReminderForm());

    public async Task<IActionResult> Edit(int id)
    {
        var m = await FindAsync(id);
        return m == null ? NotFound() : View(new ReminderForm
        {
            CategoryId = m.CategoryId, TitleAr = m.TitleAr, BodyAr = m.BodyAr, TitleEn = m.TitleEn, BodyEn = m.BodyEn, IconKey = m.IconKey,
            SoundKey = m.SoundKey, Priority = m.Priority, SortOrder = m.SortOrder, IsActive = m.IsActive, IsPublished = m.PublishedAtUtc != null,
            StartLocal = time.ToLocal(m.StartAtUtc), ExpireLocal = time.ToLocal(m.ExpireAtUtc), RowVersion = m.RowVersion
        });
    }

    [HttpPost]
    public Task<IActionResult> Create(ReminderForm f) => SaveAsync(f, () => reminders.CreateAsync(f, Ct), "تمت إضافة التذكير.");

    [HttpPost]
    public Task<IActionResult> Edit(int id, ReminderForm f) => SaveAsync(f, () => reminders.UpdateAsync(id, f, Ct), "تم حفظ التذكير. سيصل التعديل للتطبيق عند المزامنة القادمة.");

    private async Task<IActionResult> SaveAsync(ReminderForm f, Func<Task> work, string ok)
    {
        (f.StartAtUtc, f.ExpireAtUtc) = (time.ToUtc(f.StartLocal), time.ToUtc(f.ExpireLocal));
        if (f.ExpireAtUtc <= f.StartAtUtc) ModelState.AddModelError(nameof(f.ExpireLocal), "يجب أن يكون تاريخ الانتهاء بعد تاريخ البداية.");
        return await Save(work, ok) ? RedirectToAction(nameof(Index)) : View("Edit", f);
    }

    public async Task<IActionResult> Preview(int id) => await FindAsync(id) is { } m ? View(m) : NotFound();

    private async Task<ReminderDto?> FindAsync(int id)
    {
        try
        {
            return await reminders.GetAsync(id, Ct);
        }
        catch (NotFoundException)
        {
            return null;
        }
    }

    [HttpPost]
    public Task<IActionResult> Delete(int id) => Act(() => reminders.DeleteAsync(id, Ct), "تم حذف التذكير، وسيُحذف من الأجهزة عند المزامنة.");

    [HttpPost]
    public Task<IActionResult> Toggle(int id) => Act(() => reminders.ToggleAsync(id, Ct), "تم تغيير حالة التذكير.");

    [HttpPost]
    public Task<IActionResult> Publish(int id) => Act(() => reminders.PublishAsync(id, Ct), "تم نشر التذكير.");

    [HttpPost]
    public async Task<IActionResult> Duplicate(int id)
    {
        if (await FindAsync(id) == null) return NotFound();
        var copy = await reminders.DuplicateAsync(id, Ct);
        Done("هذه نسخة جديدة محفوظة كمسودة.");
        return RedirectToAction(nameof(Edit), new { id = copy });
    }
}
