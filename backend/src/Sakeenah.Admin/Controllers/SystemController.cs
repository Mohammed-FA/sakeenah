using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;

namespace Sakeenah.Admin.Controllers;

public class SystemController(SakeenahDb db, UserManager<AdminUser> users, RoleManager<IdentityRole<Guid>> roles, IPushSender push, TimeProvider clock) : PanelController
{
    [Authorize(Permissions.Settings)]
    public async Task<IActionResult> Settings()
    {
        ViewData["Push"] = push.IsConfigured;
        return View(await db.ApplicationSettings.AsNoTracking().OrderBy(s => s.Key).ToListAsync(Ct));
    }

    [HttpPost, Authorize(Permissions.Settings)]
    public Task<IActionResult> Settings(Dictionary<string, string?> values) => Act(async () =>
    {
        foreach (var s in await db.ApplicationSettings.ToListAsync(Ct))
        {
            if (!values.TryGetValue(s.Key, out var v)) continue;
            v = (v ?? "").Trim();
            if (v == s.Value) continue;
            if (v.Length > 1000) throw new RuleException("القيمة أطول من المسموح.");
            if (s.Key.EndsWith("AppVersion") && !Version.TryParse(v, out _)) throw new RuleException("اكتب رقم الإصدار بصيغة 1.0.0.");
            if (s.Key == "PublicApiBaseUrl" && v != "" && !(Uri.TryCreate(v, UriKind.Absolute, out var u) && u.Scheme == "https")) throw new RuleException("يجب أن يبدأ عنوان الـ API بـ https://");
            db.Audit("Modified", nameof(ApplicationSetting), s.Key, $"{s.Value} → {v}");
            (s.Value, s.UpdatedAtUtc) = (v, clock.GetUtcNow().UtcDateTime);
        }
        await db.SaveChangesAsync(Ct);
    }, "تم حفظ الإعدادات.", nameof(Settings));

    [Authorize(Permissions.Admins)]
    public async Task<IActionResult> Admins()
    {
        var rows = await (from u in db.Users
            join ur in db.UserRoles on u.Id equals ur.UserId
            join r in db.Roles on ur.RoleId equals r.Id
            orderby u.DisplayName
            select new AdminRow(u.Id, u.DisplayName, u.Email!, r.Name!, u.IsActive, u.TwoFactorEnabled, u.LastLoginAtUtc)).ToListAsync(Ct);
        return View(rows);
    }

    [Authorize(Permissions.Admins)]
    public async Task<IActionResult> EditAdmin(Guid id)
    {
        if (id == Guid.Empty) return View(new AdminForm { Role = Roles.ContentManager });
        var u = await users.FindByIdAsync(id.ToString());
        return u == null ? NotFound() : View(new AdminForm { Id = id, DisplayName = u.DisplayName, Email = u.Email!, IsActive = u.IsActive, Role = (await users.GetRolesAsync(u)).FirstOrDefault() ?? "" });
    }

    [HttpPost, Authorize(Permissions.Admins)]
    public async Task<IActionResult> EditAdmin(AdminForm f) => await Save(async () =>
    {
        if (!Roles.All.ContainsKey(f.Role)) throw new RuleException("الدور غير معروف.", nameof(f.Role));
        if (f.Id == Guid.Empty && f.Password == null) throw new RuleException("اكتب كلمة مرور أولية.", nameof(f.Password));
        if (f.Id.ToString() == users.GetUserId(User) && (!f.IsActive || f.Role != Roles.SuperAdmin)) throw new RuleException("لا يمكنك إيقاف حسابك أو تخفيض صلاحيته بنفسك.");
        // All or nothing: a half-created administrator would have no role.
        await using var tx = await db.Database.BeginTransactionAsync(Ct);
        var u = f.Id == Guid.Empty ? new AdminUser { CreatedAtUtc = clock.GetUtcNow().UtcDateTime, EmailConfirmed = true } : await users.FindByIdAsync(f.Id.ToString()) ?? throw new NotFoundException();
        (u.DisplayName, u.Email, u.UserName, u.IsActive) = (f.DisplayName.Trim(), f.Email.Trim(), f.Email.Trim(), f.IsActive);
        Check(f.Id == Guid.Empty ? await users.CreateAsync(u, f.Password!) : await users.UpdateAsync(u));
        if (f.Id != Guid.Empty && f.Password != null) Check(await users.ResetPasswordAsync(u, await users.GeneratePasswordResetTokenAsync(u), f.Password));
        var old = await users.GetRolesAsync(u);
        if (!old.SequenceEqual([f.Role]))
        {
            Check(await users.RemoveFromRolesAsync(u, old));
            Check(await users.AddToRoleAsync(u, f.Role));
        }
        Check(await users.UpdateSecurityStampAsync(u)); // ends the sessions and API tokens issued before this change
        db.Audit(f.Id == Guid.Empty ? "Added" : "Modified", "Administrator", u.Id.ToString(), $"{u.Email} · {f.Role} · {(f.IsActive ? "active" : "inactive")}{(f.Password != null ? " · password set" : "")}");
        await db.SaveChangesAsync(Ct);
        await tx.CommitAsync(Ct);
    }, "تم حفظ حساب المدير.") ? RedirectToAction(nameof(Admins)) : View(f);

    private static void Check(IdentityResult r)
    {
        if (!r.Succeeded) throw new RuleException(string.Join(" ", r.Errors.Select(IdentityText.Arabic).Distinct()));
    }

    [Authorize(Permissions.Admins)]
    public async Task<IActionResult> Access()
    {
        var granted = await (from c in db.RoleClaims join r in db.Roles on c.RoleId equals r.Id where c.ClaimType == Permissions.ClaimType select r.Name + ":" + c.ClaimValue).ToListAsync(Ct);
        return View(granted.ToHashSet());
    }

    /// <summary><paramref name="grants"/> holds "Role:permission" for every ticked box.</summary>
    [HttpPost, Authorize(Permissions.Admins)]
    public Task<IActionResult> Access(List<string> grants) => Act(async () =>
    {
        await using var tx = await db.Database.BeginTransactionAsync(Ct);
        foreach (var name in new[] { Roles.Admin, Roles.ContentManager })
        {
            var role = (await roles.FindByNameAsync(name))!;
            var now = (await roles.GetClaimsAsync(role)).Where(c => c.Type == Permissions.ClaimType).Select(c => c.Value).ToHashSet();
            var wanted = Permissions.All.Keys.Where(p => grants.Contains($"{name}:{p}")).ToHashSet();
            if (now.SetEquals(wanted)) continue;
            foreach (var p in now.Except(wanted)) await roles.RemoveClaimAsync(role, new Claim(Permissions.ClaimType, p));
            foreach (var p in wanted.Except(now)) await roles.AddClaimAsync(role, new Claim(Permissions.ClaimType, p));
            db.Audit("Modified", "Permissions", name, string.Join(", ", wanted));
            // API tokens carry the old permissions, so they are revoked.
            foreach (var u in await users.GetUsersInRoleAsync(name)) await users.UpdateSecurityStampAsync(u);
        }
        await db.SaveChangesAsync(Ct);
        await tx.CommitAsync(Ct);
    }, "تم حفظ الصلاحيات. سيُطلب من المتأثرين تسجيل الدخول من جديد.", nameof(Access));
}
