using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Sakeenah.Infrastructure.Data;

namespace Sakeenah.Admin.Controllers;

public class AccountController(SignInManager<AdminUser> signIn, UserManager<AdminUser> users, SakeenahDb db, TimeProvider clock) : PanelController
{
    [AllowAnonymous]
    public IActionResult Login(string? returnUrl) => User.Identity!.IsAuthenticated ? RedirectToAction("Index", "Home") : View(new LoginForm { ReturnUrl = returnUrl });

    [HttpPost, AllowAnonymous, EnableRateLimiting("login")]
    public async Task<IActionResult> Login(LoginForm f)
    {
        if (!ModelState.IsValid) return View(f);
        var user = await users.FindByEmailAsync(f.Email);
        var r = user == null ? Microsoft.AspNetCore.Identity.SignInResult.Failed : await signIn.PasswordSignInAsync(user, f.Password, false, lockoutOnFailure: true);
        if (r.RequiresTwoFactor) return RedirectToAction(nameof(TwoFactor), new { f.ReturnUrl });
        return await Finish(r.Succeeded ? user : null, f.Email, f.ReturnUrl) ?? Fail(f, "بيانات الدخول غير صحيحة أو الحساب موقوف مؤقتاً.");
    }

    [AllowAnonymous]
    public async Task<IActionResult> TwoFactor(string? returnUrl) =>
        await signIn.GetTwoFactorAuthenticationUserAsync() == null ? RedirectToAction(nameof(Login)) : View(new CodeForm { ReturnUrl = returnUrl });

    [HttpPost, AllowAnonymous, EnableRateLimiting("login")]
    public async Task<IActionResult> TwoFactor(CodeForm f)
    {
        var user = await signIn.GetTwoFactorAuthenticationUserAsync();
        if (user == null) return RedirectToAction(nameof(Login));
        if (!ModelState.IsValid) return View(f);
        var code = f.Code.Replace(" ", "");
        var r = code.Length == 6 ? await signIn.TwoFactorAuthenticatorSignInAsync(code, false, false) : await signIn.TwoFactorRecoveryCodeSignInAsync(code);
        return await Finish(r.Succeeded ? user : null, user.Email!, f.ReturnUrl) ?? Fail(f, "الرمز غير صحيح.");
    }

    private ViewResult Fail(object form, string text)
    {
        ModelState.AddModelError("", text);
        return View(form);
    }

    private async Task<IActionResult?> Finish(AdminUser? user, string email, string? returnUrl)
    {
        if (user != null) user.LastLoginAtUtc = clock.GetUtcNow().UtcDateTime;
        db.Audit(user != null ? "Login" : "LoginFailed", "Dashboard", userName: email.Length > 256 ? email[..256] : email);
        await db.SaveChangesAsync();
        return user == null ? null : Url.IsLocalUrl(returnUrl) ? LocalRedirect(returnUrl!) : RedirectToAction("Index", "Home");
    }

    [HttpPost]
    public async Task<IActionResult> Logout()
    {
        await signIn.SignOutAsync();
        return RedirectToAction(nameof(Login));
    }

    public async Task<IActionResult> Security()
    {
        await FillSecurity();
        return View(new PasswordForm());
    }

    private async Task FillSecurity()
    {
        var user = (await users.GetUserAsync(User))!;
        ViewData["TwoFactor"] = user.TwoFactorEnabled;
        if (user.TwoFactorEnabled) return;
        if (await users.GetAuthenticatorKeyAsync(user) == null) await users.ResetAuthenticatorKeyAsync(user);
        ViewData["Key"] = await users.GetAuthenticatorKeyAsync(user);
        ViewData["Email"] = user.Email;
    }

    [HttpPost]
    public async Task<IActionResult> ChangePassword(PasswordForm f)
    {
        var user = (await users.GetUserAsync(User))!;
        if (ModelState.IsValid)
        {
            var r = await users.ChangePasswordAsync(user, f.Current, f.New);
            if (r.Succeeded)
            {
                await signIn.RefreshSignInAsync(user); // other sessions end, this one stays
                db.Audit("PasswordChanged", "Account", user.Id.ToString());
                await db.SaveChangesAsync();
                Done("تم تغيير كلمة المرور.");
                return RedirectToAction(nameof(Security));
            }
            foreach (var e in r.Errors) ModelState.AddModelError("", IdentityText.Arabic(e));
        }
        await FillSecurity();
        return View(nameof(Security), f);
    }

    [HttpPost]
    public async Task<IActionResult> EnableTwoFactor(string? code)
    {
        var user = (await users.GetUserAsync(User))!;
        if (!await users.VerifyTwoFactorTokenAsync(user, TokenOptions.DefaultAuthenticatorProvider, (code ?? "").Replace(" ", "")))
        {
            TempData["error"] = "الرمز غير صحيح. تأكد من ضبط وقت هاتفك ثم جرّب الرمز الجديد.";
            return RedirectToAction(nameof(Security));
        }
        await users.SetTwoFactorEnabledAsync(user, true);
        var codes = await users.GenerateNewTwoFactorRecoveryCodesAsync(user, 10);
        await signIn.RefreshSignInAsync(user);
        db.Audit("TwoFactorEnabled", "Account", user.Id.ToString());
        await db.SaveChangesAsync();
        return View("RecoveryCodes", codes!.ToList());
    }

    [HttpPost]
    public async Task<IActionResult> DisableTwoFactor(string? password)
    {
        var user = (await users.GetUserAsync(User))!;
        if (!await users.CheckPasswordAsync(user, password ?? ""))
        {
            TempData["error"] = "كلمة المرور غير صحيحة.";
            return RedirectToAction(nameof(Security));
        }
        await users.SetTwoFactorEnabledAsync(user, false);
        await users.ResetAuthenticatorKeyAsync(user);
        await signIn.RefreshSignInAsync(user);
        db.Audit("TwoFactorDisabled", "Account", user.Id.ToString());
        await db.SaveChangesAsync();
        Done("تم إيقاف التحقق بخطوتين.");
        return RedirectToAction(nameof(Security));
    }

    [AllowAnonymous]
    public IActionResult Denied() => View("Error", 403);

    // Re-executed for failed POST requests too, whose token was already checked.
    [AllowAnonymous, IgnoreAntiforgeryToken]
    public IActionResult Error(int code = 500) => View(code);
}

public static class IdentityText
{
    public static string Arabic(IdentityError e) => e.Code switch
    {
        "PasswordTooShort" => "كلمة المرور قصيرة: 12 حرفاً على الأقل.",
        "PasswordRequiresUniqueChars" => "استخدم 5 أحرف مختلفة على الأقل في كلمة المرور.",
        "PasswordRequiresDigit" => "أضف رقماً إلى كلمة المرور.",
        "PasswordRequiresLower" => "أضف حرفاً إنجليزياً صغيراً إلى كلمة المرور.",
        "PasswordRequiresUpper" => "أضف حرفاً إنجليزياً كبيراً إلى كلمة المرور.",
        "PasswordRequiresNonAlphanumeric" => "أضف رمزاً مثل ! أو # إلى كلمة المرور.",
        "PasswordMismatch" => "كلمة المرور الحالية غير صحيحة.",
        "DuplicateEmail" or "DuplicateUserName" => "هذا البريد مسجل بالفعل.",
        _ => "تعذّر الحفظ. راجع البيانات."
    };
}
