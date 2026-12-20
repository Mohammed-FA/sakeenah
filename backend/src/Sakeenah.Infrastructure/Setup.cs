using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;
using Sakeenah.Infrastructure.Services;
using Serilog;

namespace Sakeenah.Infrastructure;

public static class Setup
{
    /// <summary>Everything the API and the dashboard share.</summary>
    public static IdentityBuilder AddSakeenah(this WebApplicationBuilder builder)
    {
        builder.Host.UseSerilog((ctx, log) => log.ReadFrom.Configuration(ctx.Configuration));
        var services = builder.Services;
        services.AddHttpContextAccessor();
        services.AddScoped<ICurrentUser, HttpUser>();
        services.AddSingleton(TimeProvider.System);
        services.AddDbContext<SakeenahDb>((sp, o) => o.UseSqlServer(sp.GetRequiredService<IConfiguration>().GetConnectionString("Sakeenah")
            ?? throw new InvalidOperationException("ConnectionStrings:Sakeenah is not configured. See deployment/documentation.")));
        services.AddSingleton<IPushSender, FirebasePushSender>();
        services.AddScoped<SyncService>().AddScoped<ReminderService>().AddScoped<ScheduleService>().AddScoped<NotificationService>()
            .AddScoped<DispatchService>().AddScoped<DeviceService>().AddScoped<StatisticsService>();
        services.AddHealthChecks().AddCheck<DatabaseCheck>("database");
        services.AddAuthorization(o =>
        {
            foreach (var p in Permissions.All.Keys)
                o.AddPolicy(p, b => b.RequireAuthenticatedUser().RequireAssertion(c => c.User.IsInRole(Roles.SuperAdmin) || c.User.HasClaim(Permissions.ClaimType, p)));
            o.AddPolicy(Permissions.Admins, b => b.RequireRole(Roles.SuperAdmin));
            o.FallbackPolicy = o.DefaultPolicy; // an endpoint is private unless it says otherwise
        });
        return services.AddIdentityCore<AdminUser>(o =>
        {
            o.Password.RequiredLength = 12;
            o.Password.RequiredUniqueChars = 5;
            o.Lockout.MaxFailedAccessAttempts = 5;
            o.Lockout.DefaultLockoutTimeSpan = TimeSpan.FromMinutes(15);
            o.User.RequireUniqueEmail = true;
        }).AddRoles<IdentityRole<Guid>>().AddEntityFrameworkStores<SakeenahDb>().AddSignInManager<AdminSignInManager>().AddDefaultTokenProviders();
    }

    /// <summary>
    /// Migrates when asked to, and creates the first SuperAdmin from Bootstrap:SuperAdminEmail and
    /// Bootstrap:SuperAdminPassword while none exists. Returns true after a one-time <c>--setup</c> run.
    /// </summary>
    public static async Task<bool> InitializeAsync(this WebApplication app, string[] args)
    {
        var setup = args.Contains("--setup");
        using var scope = app.Services.CreateScope();
        var (sp, config) = (scope.ServiceProvider, app.Configuration);
        var log = sp.GetRequiredService<ILoggerFactory>().CreateLogger("Setup");
        if (setup || config.GetValue<bool>("Database:MigrateOnStartup")) await sp.GetRequiredService<SakeenahDb>().Database.MigrateAsync();

        var (email, password) = (config["Bootstrap:SuperAdminEmail"], config["Bootstrap:SuperAdminPassword"]);
        if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(password)) return setup;
        var users = sp.GetRequiredService<UserManager<AdminUser>>();
        if ((await users.GetUsersInRoleAsync(Roles.SuperAdmin)).Count > 0)
        {
            log.LogWarning("A SuperAdmin already exists. Remove the Bootstrap settings");
            return setup;
        }
        var u = new AdminUser { UserName = email, Email = email, EmailConfirmed = true, DisplayName = "المدير العام", CreatedAtUtc = DateTime.UtcNow };
        var r = await users.CreateAsync(u, password);
        if (r.Succeeded) r = await users.AddToRoleAsync(u, Roles.SuperAdmin);
        if (!r.Succeeded) throw new InvalidOperationException("SuperAdmin was not created: " + string.Join(" ", r.Errors.Select(e => e.Description)));
        log.LogWarning("SuperAdmin created. Remove the Bootstrap settings now");
        return setup;
    }
}

/// <summary>Deactivated administrators cannot sign in, and lose their session at the next validation.</summary>
public class AdminSignInManager(UserManager<AdminUser> users, IHttpContextAccessor http, IUserClaimsPrincipalFactory<AdminUser> claims,
    IOptions<IdentityOptions> options, ILogger<SignInManager<AdminUser>> log, IAuthenticationSchemeProvider schemes, IUserConfirmation<AdminUser> confirmation)
    : SignInManager<AdminUser>(users, http, claims, options, log, schemes, confirmation)
{
    public override async Task<bool> CanSignInAsync(AdminUser user) => user.IsActive && await base.CanSignInAsync(user);
}

public class HttpUser(IHttpContextAccessor http) : ICurrentUser
{
    public string? Name => http.HttpContext?.User.Identity?.Name;
    public string? IpAddress => http.HttpContext?.Connection.RemoteIpAddress?.ToString();
}

public class DatabaseCheck(SakeenahDb db) : IHealthCheck
{
    public async Task<HealthCheckResult> CheckHealthAsync(HealthCheckContext context, CancellationToken ct = default) =>
        await db.Database.CanConnectAsync(ct) ? HealthCheckResult.Healthy() : HealthCheckResult.Unhealthy();
}
