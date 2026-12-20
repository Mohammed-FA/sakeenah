using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;

namespace Sakeenah.Admin.Controllers;

[Authorize(Permissions.Content)]
public class ContentController(SakeenahDb db) : PanelController
{
    private const int MaxImageBytes = 1024 * 1024;

    public async Task<IActionResult> Index() => View(await db.ContentItems.AsNoTracking().OrderBy(c => c.Key).ToListAsync(Ct));

    public async Task<IActionResult> Edit(int id, string? key)
    {
        if (id == 0) return View(new ContentForm { Key = key ?? "" });
        var c = await db.ContentItems.FindAsync([id], Ct);
        return c == null ? NotFound() : View(new ContentForm { Id = c.Id, Key = c.Key, TitleAr = c.TitleAr, BodyAr = c.BodyAr, BodyEn = c.BodyEn, IsActive = c.IsActive, RowVersion = c.RowVersion });
    }

    [HttpPost]
    public async Task<IActionResult> Edit(ContentForm f) => await Save(async () =>
    {
        // A deleted item is revived, because its key stays reserved.
        var c = await db.ContentItems.IgnoreQueryFilters().SingleOrDefaultAsync(x => x.Key == f.Key, Ct);
        if (c != null && c.Id != f.Id && c.DeletedAtUtc == null) throw new RuleException("هذا المفتاح مستخدم من قبل.", nameof(f.Key));
        if (f.Id != 0) c = await db.ContentItems.FindAsync([f.Id], Ct) ?? throw new NotFoundException();
        c ??= db.Add(new ContentItem()).Entity;
        if (f.RowVersion is { Length: > 0 }) db.Entry(c).Property(x => x.RowVersion).OriginalValue = f.RowVersion;
        (c.Key, c.TitleAr, c.BodyAr, c.BodyEn, c.IsActive, c.DeletedAtUtc) = (f.Key, f.TitleAr.Trim(), f.BodyAr.Trim(), f.BodyEn?.Trim(), f.IsActive, null);
        await db.SaveChangesAsync(Ct);
    }, "تم حفظ المحتوى.") ? RedirectToAction(nameof(Index)) : View(f);

    [HttpPost]
    public Task<IActionResult> Delete(int id) => Act(async () =>
    {
        db.Remove(await db.ContentItems.FindAsync([id], Ct) ?? throw new NotFoundException());
        await db.SaveChangesAsync(Ct);
    }, "تم الحذف، وسيعود التطبيق إلى النص المدمج.");

    public async Task<IActionResult> Media(int page = 1)
    {
        var (skip, p) = Paging(page);
        SetPages(p, await db.MediaAssets.CountAsync(Ct));
        return View(await db.MediaAssets.AsNoTracking().OrderByDescending(m => m.Id).Skip(skip).Take(PageSize).ToListAsync(Ct));
    }

    [HttpPost, RequestSizeLimit(2 * MaxImageBytes)]
    public Task<IActionResult> Upload(IFormFile? file, string? altAr) => Act(async () =>
    {
        if (file == null || file.Length == 0) throw new RuleException("اختر صورة.");
        if (file.Length > MaxImageBytes) throw new RuleException("الحد الأقصى لحجم الصورة 1 ميجابايت.");
        if (string.IsNullOrWhiteSpace(altAr) || altAr.Length > 200) throw new RuleException("اكتب وصفاً للصورة حتى 200 حرف.");
        using var ms = new MemoryStream();
        await file.CopyToAsync(ms, Ct);
        var bytes = ms.ToArray();
        // The content decides the type; the browser's claim and the file name are not trusted.
        var type = ImageType(bytes) ?? throw new RuleException("الصيغ المدعومة: JPG وPNG وWebP.");
        var name = Path.GetFileName(file.FileName);
        db.Add(new MediaAsset { FileName = name.Length > 150 ? name[..150] : name, ContentType = type, SizeBytes = bytes.Length, AltAr = altAr.Trim(), Data = new() { Bytes = bytes } });
        await db.SaveChangesAsync(Ct);
    }, "تم رفع الصورة.", nameof(Media));

    private static string? ImageType(ReadOnlySpan<byte> b) =>
        b.StartsWith<byte>([0xFF, 0xD8, 0xFF]) ? "image/jpeg"
        : b.StartsWith<byte>([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]) ? "image/png"
        : b.Length > 12 && b.StartsWith("RIFF"u8) && b[8..12].SequenceEqual("WEBP"u8) ? "image/webp" : null;

    [HttpPost]
    public Task<IActionResult> DeleteMedia(int id) => Act(async () =>
    {
        db.Remove(await db.MediaAssets.FindAsync([id], Ct) ?? throw new NotFoundException());
        await db.SaveChangesAsync(Ct);
    }, "تم حذف الصورة.", nameof(Media));

    [Authorize, ResponseCache(Duration = 3600, Location = ResponseCacheLocation.Client)]
    public async Task<IActionResult> Image(int id)
    {
        var m = await db.MediaAssets.AsNoTracking().Where(x => x.Id == id).Select(x => new { x.ContentType, x.Data!.Bytes }).SingleOrDefaultAsync(Ct);
        return m == null ? NotFound() : File(m.Bytes, m.ContentType);
    }
}
