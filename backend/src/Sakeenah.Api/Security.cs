using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;
using Sakeenah.Infrastructure.Services;

namespace Sakeenah.Api;

public class JwtOptions
{
    public string Key { get; set; } = "";
    public string Issuer { get; set; } = "sakeenah";
    public int Minutes { get; set; } = 30;
}

public class DispatchOptions
{
    /// <summary>Empty switches the endpoint off.</summary>
    public string Key { get; set; } = "";
    public int BudgetSeconds { get; set; } = 25;
}

public class JwtIssuer(IOptions<JwtOptions> options, TimeProvider clock)
{
    private const string Stamp = "stamp";

    public async Task<(string Token, DateTime ExpiresAtUtc)> IssueAsync(AdminUser user, SignInManager<AdminUser> signIn)
    {
        var all = (await signIn.CreateUserPrincipalAsync(user)).Claims;
        var claims = new List<Claim> { new("sub", user.Id.ToString()), new("name", user.UserName!), new(Stamp, Hash(user.SecurityStamp)) };
        foreach (var c in all)
        {
            if (c.Type == ClaimTypes.Role) claims.Add(new("role", c.Value));
            if (c.Type == Permissions.ClaimType) claims.Add(new(c.Type, c.Value));
        }
        var (o, now) = (options.Value, clock.GetUtcNow().UtcDateTime);
        var expires = now.AddMinutes(o.Minutes);
        return (new JsonWebTokenHandler().CreateToken(new SecurityTokenDescriptor
        {
            Issuer = o.Issuer, Audience = o.Issuer, Subject = new(claims), IssuedAt = now, NotBefore = now, Expires = expires,
            SigningCredentials = new(new SymmetricSecurityKey(Encoding.UTF8.GetBytes(o.Key)), SecurityAlgorithms.HmacSha256)
        }), expires);
    }

    // The stamp itself is a secret that Identity derives codes from, so the readable token only carries a hash.
    private static string Hash(string? stamp) => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(stamp ?? "")));

    public static async Task CheckStillValidAsync(TokenValidatedContext ctx)
    {
        var users = ctx.HttpContext.RequestServices.GetRequiredService<UserManager<AdminUser>>();
        var user = await users.FindByIdAsync(ctx.Principal?.FindFirstValue("sub") ?? "");
        if (user is not { IsActive: true } || ctx.Principal!.FindFirstValue(Stamp) != Hash(user.SecurityStamp)) ctx.Fail("The session is no longer valid.");
    }
}

/// <summary>Identifies an anonymous installation by the id and secret it received at registration.</summary>
public class InstallationAuthAttribute : Attribute, IAsyncAuthorizationFilter
{
    public const string Id = "X-Installation-Id", Secret = "X-Installation-Secret";

    public async Task OnAuthorizationAsync(AuthorizationFilterContext ctx)
    {
        var (h, http) = (ctx.HttpContext.Request.Headers, ctx.HttpContext);
        var devices = http.RequestServices.GetRequiredService<DeviceService>();
        if (!Guid.TryParse(h[Id], out var id) || !await devices.AuthenticateAsync(id, h[Secret].ToString(), http.RequestAborted))
            ctx.Result = new ObjectResult(new ProblemDetails { Status = 401, Title = "Unknown installation" }) { StatusCode = 401 };
        else http.Items[Id] = id;
    }
}
