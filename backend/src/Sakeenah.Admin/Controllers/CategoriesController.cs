using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;

namespace Sakeenah.Admin.Controllers;

[Authorize(Permissions.Reminders)]
public class CategoriesController(SakeenahDb db) : PanelController
{
    public async Task<IActionResult> Index() => View(await db.ReminderCategories.AsNoTracking().Include(c => c.Messages).OrderBy(c => c.SortOrder).ToListAsync(Ct));

    public async Task<IActionResult> Edit(int id)
    {
        if (id == 0) return View(new CategoryForm());
        var c = await db.ReminderCategories.FindAsync([id], Ct);
        return c == null ? NotFound() : View(new CategoryForm
        {
            Id = c.Id, Key = c.Key, NameAr = c.NameAr, NameEn = c.NameEn, IconKey = c.IconKey, SortOrder = c.SortOrder, IsActive = c.IsActive, RowVersion = c.RowVersion
        });
    }

    [HttpPost]
    public async Task<IActionResult> Edit(CategoryForm f) => await Save(async () =>
    {
        if (!Catalog.Icons.ContainsKey(f.IconKey)) throw new RuleException("الأيقونة غير معروفة.", nameof(f.IconKey));
        // Deleted categories keep their key, so look past the filter.
        if (await db.ReminderCategories.IgnoreQueryFilters().AnyAsync(x => x.Key == f.Key && x.Id != f.Id, Ct)) throw new RuleException("هذا المفتاح مستخدم من قبل.", nameof(f.Key));
        var c = f.Id == 0 ? db.Add(new ReminderCategory()).Entity : await FindAsync(f.Id);
        if (f.RowVersion is { Length: > 0 }) db.Entry(c).Property(x => x.RowVersion).OriginalValue = f.RowVersion;
        if (f.Id != 0 && (c.IsActive != f.IsActive || c.Key != f.Key)) await TouchMessagesAsync(f.Id);
        (c.Key, c.NameAr, c.NameEn, c.IconKey, c.SortOrder, c.IsActive) = (f.Key, f.NameAr.Trim(), f.NameEn?.Trim(), f.IconKey, f.SortOrder, f.IsActive);
        await db.SaveChangesAsync(Ct);
    }, "تم حفظ التصنيف.") ? RedirectToAction(nameof(Index)) : View(f);

    [HttpPost]
    public Task<IActionResult> Delete(int id) => Act(async () =>
    {
        var c = await FindAsync(id);
        if (await db.ReminderMessages.AnyAsync(m => m.CategoryId == id, Ct)) throw new RuleException("انقل تذكيرات هذا التصنيف أو احذفها أولاً، أو أوقف التصنيف بدلاً من حذفه.");
        db.Remove(c);
        await db.SaveChangesAsync(Ct);
    }, "تم حذف التصنيف.");

    /// <summary>Devices only receive changed messages, so a category switched on or off must mark its messages as changed.</summary>
    private async Task TouchMessagesAsync(int id)
    {
        foreach (var m in await db.ReminderMessages.Where(m => m.CategoryId == id).ToListAsync(Ct)) db.Entry(m).Property(x => x.UpdatedAtUtc).IsModified = true;
    }

    private async Task<ReminderCategory> FindAsync(int id) => await db.ReminderCategories.FindAsync([id], Ct) ?? throw new NotFoundException();
}
