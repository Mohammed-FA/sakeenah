using System.Security.Cryptography;
using System.Text;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;
using Sakeenah.Infrastructure.Services;

namespace Sakeenah.Api.Controllers;

[ApiController, Route("api/v1/dispatch"), AllowAnonymous]
public class DispatchController(DispatchService dispatch, IOptions<DispatchOptions> options) : ControllerBase
{
    /// <summary>Called every minute or so by an external scheduler with the X-Dispatch-Key header. Safe to call concurrently.</summary>
    [HttpPost("run")]
    public async Task<ActionResult<DispatchResult>> Run([FromHeader(Name = "X-Dispatch-Key")] string? key, CancellationToken ct)
    {
        var expected = options.Value.Key;
        if (expected.Length == 0 || !CryptographicOperations.FixedTimeEquals(Encoding.UTF8.GetBytes(key ?? ""), Encoding.UTF8.GetBytes(expected)))
            return Problem(statusCode: 401, title: "Invalid dispatch key");
        return await dispatch.RunAsync(TimeSpan.FromSeconds(options.Value.BudgetSeconds), ct);
    }
}
