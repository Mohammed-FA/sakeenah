using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;
using Sakeenah.Infrastructure.Services;

namespace Sakeenah.Admin.Controllers;

public class HomeController(StatisticsService statistics, SakeenahDb db, IPushSender push) : PanelController
{
    public async Task<IActionResult> Index()
    {
        ViewData["Push"] = push.IsConfigured;
        return View(await statistics.GetAsync(Ct));
    }

    public async Task<IActionResult> Statistics() => View(await statistics.GetAsync(Ct));

    [Authorize(Permissions.Devices)]
    public async Task<IActionResult> Devices(string? platform, int page = 1)
    {
        var (skip, p) = Paging(page);
        var rows = db.DeviceInstallations.AsNoTracking().Include(d => d.Preference).Where(d => platform == null || d.Platform == platform);
        SetPages(p, await rows.CountAsync(Ct));
        ViewData["Platform"] = platform;
        var list = await rows.OrderByDescending(d => d.LastSyncAtUtc).ThenBy(d => d.Id).Skip(skip).Take(PageSize).ToListAsync(Ct);
        var ids = list.Select(d => d.Id).ToList();
        // Only whether a token exists: the token itself never leaves the server.
        ViewData["Reachable"] = (await db.DeviceTokens.Where(t => ids.Contains(t.InstallationId)).Select(t => t.InstallationId).ToListAsync(Ct)).ToHashSet();
        return View(list);
    }

    [HttpPost, Authorize(Permissions.Devices)]
    public Task<IActionResult> DeleteDevice(Guid id, [FromServices] DeviceService devices) => Act(async () =>
    {
        await devices.DeleteAsync(id, Ct);
        db.Audit("Deleted", nameof(DeviceInstallation), id.ToString());
        await db.SaveChangesAsync(Ct);
    }, "تم حذف سجل الجهاز.", nameof(Devices));

    [Authorize(Permissions.Logs)]
    public async Task<IActionResult> Audit(string? user, int page = 1)
    {
        var (skip, p) = Paging(page);
        var rows = db.AuditLogs.AsNoTracking().Where(a => string.IsNullOrEmpty(user) || a.UserName!.Contains(user));
        SetPages(p, await rows.CountAsync(Ct));
        ViewData["User"] = user;
        return View(await rows.OrderByDescending(a => a.Id).Skip(skip).Take(PageSize).ToListAsync(Ct));
    }
}
