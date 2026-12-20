using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;

namespace Sakeenah.Tests;

/// <summary>Real time plus an offset, so tests can wait for hours in an instant.</summary>
public class Clock : TimeProvider
{
    public TimeSpan Offset;
    public override DateTimeOffset GetUtcNow() => base.GetUtcNow() + Offset;
}

/// <summary>Stands in for FCM and remembers every submission.</summary>
public class FakePush : IPushSender
{
    public bool IsConfigured { get; set; } = true;
    public int BatchSize => 3;
    public List<(string Token, PushMessage Message)> Sent { get; } = [];
    public Func<string, PushResult> Answer { get; set; } = _ => new(true, "id");
    public TimeSpan Delay { get; set; }

    public async Task<IReadOnlyList<PushResult>> SendAsync(PushMessage m, IReadOnlyList<string> tokens, CancellationToken ct)
    {
        await Task.Delay(Delay, ct);
        lock (Sent) Sent.AddRange(tokens.Select(t => (t, m)));
        return [.. tokens.Select(Answer)];
    }
}

/// <summary>One site against its own real SQL Server database, built by the migrations.</summary>
public class Host<T> : WebApplicationFactory<T>, IAsyncLifetime where T : class
{
    public const string Password = "Str0ng!Passw0rd", DispatchKey = "test-dispatch-key-0123456789-0123456789";
    private readonly string _db = "SakeenahTest_" + Guid.NewGuid().ToString("N");
    public Clock Clock { get; } = new();
    public FakePush Push { get; } = new();

    protected override void ConfigureWebHost(IWebHostBuilder b)
    {
        // SAKEENAH_TEST_SQL may name another server, for example in CI.
        var server = Environment.GetEnvironmentVariable("SAKEENAH_TEST_SQL") ?? "Server=(localdb)\\MSSQLLocalDB;Trusted_Connection=True;TrustServerCertificate=True";
        b.UseEnvironment("Testing");
        b.UseSetting("ConnectionStrings:Sakeenah", $"{server};Database={_db}");
        b.UseSetting("Database:MigrateOnStartup", "true");
        b.UseSetting("Jwt:Key", new string('k', 40));
        b.UseSetting("Dispatch:Key", DispatchKey);
        b.UseSetting("Swagger:Enabled", "true");
        b.UseSetting("Serilog:MinimumLevel:Default", "Fatal");
        b.ConfigureTestServices(s =>
        {
            s.AddSingleton<TimeProvider>(Clock);
            s.AddSingleton<IPushSender>(Push);
        });
    }

    public HttpClient Web() => CreateClient(new() { BaseAddress = new("https://localhost"), AllowAutoRedirect = false });

    public async Task<TResult> Db<TResult>(Func<SakeenahDb, Task<TResult>> f)
    {
        using var s = Services.CreateScope();
        return await f(s.ServiceProvider.GetRequiredService<SakeenahDb>());
    }

    public async Task<string> AdminAsync(string role = Roles.SuperAdmin)
    {
        using var s = Services.CreateScope();
        var users = s.ServiceProvider.GetRequiredService<UserManager<AdminUser>>();
        var u = new AdminUser { UserName = $"{Guid.NewGuid():N}@example.test", DisplayName = "Test", EmailConfirmed = true };
        u.Email = u.UserName;
        Assert.True((await users.CreateAsync(u, Password)).Succeeded);
        Assert.True((await users.AddToRoleAsync(u, role)).Succeeded);
        return u.Email;
    }

    public async Task<HttpClient> ApiAsAsync(string role = Roles.SuperAdmin, string? email = null)
    {
        var http = Web();
        var r = await http.PostAsJsonAsync("/api/v1/admin/auth/login", new { email = email ?? await AdminAsync(role), password = Password });
        r.EnsureSuccessStatusCode();
        http.DefaultRequestHeaders.Authorization = new("Bearer", (await Json(r)).GetProperty("accessToken").GetString());
        return http;
    }

    public static async Task<JsonElement> Json(HttpResponseMessage r) => JsonDocument.Parse(await r.Content.ReadAsStringAsync()).RootElement;

    public Task InitializeAsync() => Task.CompletedTask;

    async Task IAsyncLifetime.DisposeAsync()
    {
        await Db(d => d.Database.EnsureDeletedAsync());
        await base.DisposeAsync();
    }
}
