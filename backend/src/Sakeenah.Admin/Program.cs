using System.ComponentModel.DataAnnotations;
using System.Globalization;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.ModelBinding.Metadata;
using Microsoft.AspNetCore.RateLimiting;
using Sakeenah.Admin;
using Sakeenah.Infrastructure;
using Serilog;

var builder = WebApplication.CreateBuilder(args);
var identity = builder.AddSakeenah();
var services = builder.Services;
services.AddSingleton<LocalTime>();
// On shared hosting the default key store is lost with every restart, and with it every session.
services.AddDataProtection().SetApplicationName("Sakeenah.Admin")
    .PersistKeysToFileSystem(new(Path.Combine(builder.Environment.ContentRootPath, "App_Data", "keys")));

services.AddAuthentication(IdentityConstants.ApplicationScheme).AddIdentityCookies();
// Roles, permissions and deactivation reach open sessions within this interval.
services.Configure<SecurityStampValidatorOptions>(o => o.ValidationInterval = TimeSpan.FromMinutes(1));
services.ConfigureApplicationCookie(o =>
{
    o.Cookie.Name = "__Host-sakeenah";
    o.Cookie.SecurePolicy = CookieSecurePolicy.Always;
    o.Cookie.HttpOnly = true;
    o.Cookie.SameSite = SameSiteMode.Strict;
    o.ExpireTimeSpan = TimeSpan.FromMinutes(60);
    o.SlidingExpiration = true;
    o.LoginPath = "/Account/Login";
    o.AccessDeniedPath = "/Account/Denied";
});
services.AddAntiforgery(o =>
{
    o.Cookie.Name = "__Host-sakeenah-csrf";
    o.Cookie.SecurePolicy = CookieSecurePolicy.Always;
});
services.AddControllersWithViews(o =>
{
    o.Filters.Add(new AutoValidateAntiforgeryTokenAttribute());
    o.ModelMetadataDetailsProviders.Add(new ArabicMessages());
    var m = o.ModelBindingMessageProvider;
    m.SetValueMustNotBeNullAccessor(_ => "هذا الحقل مطلوب.");
    m.SetAttemptedValueIsInvalidAccessor((v, _) => $"القيمة «{v}» غير صالحة.");
    m.SetValueIsInvalidAccessor(v => $"القيمة «{v}» غير صالحة.");
    m.SetValueMustBeANumberAccessor(_ => "اكتب رقماً.");
    m.SetNonPropertyAttemptedValueIsInvalidAccessor(v => $"القيمة «{v}» غير صالحة.");
});
services.AddRateLimiter(o =>
{
    o.RejectionStatusCode = 429;
    o.AddPolicy("login", c => System.Threading.RateLimiting.RateLimitPartition.GetFixedWindowLimiter(
        c.Connection.RemoteIpAddress?.ToString() ?? "unknown", _ => new() { PermitLimit = 10, Window = TimeSpan.FromMinutes(1) }));
});

// Arabic text with Latin digits and the Gregorian calendar, as in the app.
var culture = new CultureInfo("ar-EG");
culture.NumberFormat = CultureInfo.InvariantCulture.NumberFormat;
culture.DateTimeFormat.Calendar = new GregorianCalendar();
culture.DateTimeFormat.DateSeparator = "/"; // the default adds a direction mark that reorders the parts
CultureInfo.DefaultThreadCurrentCulture = CultureInfo.DefaultThreadCurrentUICulture = culture;

var app = builder.Build();
if (await app.InitializeAsync(args)) return;

app.UseExceptionHandler("/Account/Error");
app.UseStatusCodePagesWithReExecute("/Account/Error", "?code={0}");
if (!app.Environment.IsDevelopment()) app.UseHsts();
app.UseHttpsRedirection();
app.Use((ctx, next) =>
{
    var h = ctx.Response.Headers;
    h.ContentSecurityPolicy = "default-src 'self'; img-src 'self' data:; style-src 'self' 'unsafe-inline'; frame-ancestors 'none'; form-action 'self'; base-uri 'self'; object-src 'none'";
    h.XContentTypeOptions = "nosniff";
    h["Referrer-Policy"] = "same-origin";
    return next();
});
app.UseSerilogRequestLogging();
app.UseStaticFiles();
app.UseRouting();
app.UseRateLimiter();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllerRoute("default", "{controller=Home}/{action=Index}/{id?}");
app.MapHealthChecks("/health").AllowAnonymous();
app.Run();

namespace Sakeenah.Admin
{
    public class ArabicMessages : IValidationMetadataProvider
    {
        public void CreateValidationMetadata(ValidationMetadataProviderContext c)
        {
            foreach (var a in c.ValidationMetadata.ValidatorMetadata.OfType<ValidationAttribute>().Where(a => a.ErrorMessage == null && a.ErrorMessageResourceName == null))
                a.ErrorMessage = a switch
                {
                    RequiredAttribute => "هذا الحقل مطلوب.",
                    StringLengthAttribute { MinimumLength: > 0 } => "الطول بين {2} و{1} حرفاً.",
                    StringLengthAttribute => "الحد الأقصى {1} حرفاً.",
                    RangeAttribute => "القيمة بين {1} و{2}.",
                    EmailAddressAttribute => "اكتب بريداً إلكترونياً صحيحاً.",
                    CompareAttribute => "القيمتان غير متطابقتين.",
                    _ => "القيمة غير صالحة."
                };
        }
    }

    /// <summary>Administrators type and read times in one configured zone; the database only holds UTC.</summary>
    public class LocalTime(IConfiguration config)
    {
        public TimeZoneInfo Zone { get; } = TimeZoneInfo.FindSystemTimeZoneById(config["Dashboard:TimeZone"] ?? "Africa/Cairo");
        public DateTimeOffset? ToUtc(DateTime? local) => local is { } t ? new DateTimeOffset(DateTime.SpecifyKind(t, DateTimeKind.Unspecified), Zone.GetUtcOffset(t)).ToUniversalTime() : null;
        public DateTime? ToLocal(DateTime? utc) => utc is { } t ? TimeZoneInfo.ConvertTimeFromUtc(t, Zone) : null;
        public string Show(DateTime? utc) => ToLocal(utc)?.ToString("yyyy/MM/dd HH:mm", CultureInfo.InvariantCulture) ?? "—";
    }

    public partial class Program;
}
