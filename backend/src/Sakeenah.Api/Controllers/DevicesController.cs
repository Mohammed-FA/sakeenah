using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Sakeenah.Application;
using Sakeenah.Infrastructure.Services;

namespace Sakeenah.Api.Controllers;

/// <summary>Anonymous installations. Calls after registration carry X-Installation-Id and X-Installation-Secret.</summary>
[ApiController, Route("api/v1/devices"), AllowAnonymous]
public class DevicesController(DeviceService devices) : ControllerBase
{
    private Guid Installation => (Guid)HttpContext.Items[InstallationAuthAttribute.Id]!;

    /// <summary>Returns the secret once; only its hash is stored.</summary>
    [HttpPost("register"), EnableRateLimiting("register")]
    public Task<RegisterResult> Register(RegisterInput input, CancellationToken ct) => devices.RegisterAsync(input, ct);

    [HttpPut("token"), InstallationAuth]
    public async Task<IActionResult> Token(TokenInput input, CancellationToken ct)
    {
        await devices.SetTokenAsync(Installation, input.Token, ct);
        return NoContent();
    }

    [HttpPut("preferences"), InstallationAuth]
    public async Task<IActionResult> Preferences(PreferencesInput input, CancellationToken ct)
    {
        await devices.SetPreferencesAsync(Installation, input, ct);
        return NoContent();
    }

    [HttpPost("sync"), InstallationAuth]
    public async Task<IActionResult> Sync(DeviceSyncInput input, CancellationToken ct)
    {
        await devices.RecordSyncAsync(Installation, input.ContentVersion, ct);
        return NoContent();
    }

    /// <summary>Deletes the record, its token and its logs for good.</summary>
    [HttpDelete("registration"), InstallationAuth]
    public async Task<IActionResult> Delete(CancellationToken ct)
    {
        await devices.DeleteAsync(Installation, ct);
        return NoContent();
    }
}
