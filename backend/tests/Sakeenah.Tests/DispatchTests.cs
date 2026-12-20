using System.Net;
using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Services;
using static Sakeenah.Tests.Host<Sakeenah.Api.Program>;

namespace Sakeenah.Tests;

/// <summary>Each test has its own database, because a dispatch run handles everything that is due.</summary>
public class DispatchTests : IAsyncLifetime
{
    private readonly Host<Api.Program> _host = new();
    public Task InitializeAsync() => Task.CompletedTask;
    public Task DisposeAsync() => ((IAsyncLifetime)_host).DisposeAsync();

    private Task Devices(int n, string language = "ar", bool push = true) => _host.Db(async db =>
    {
        for (var i = 0; i < n; i++)
        {
            var id = Guid.NewGuid();
            db.Add(new DeviceInstallation { Id = id, Platform = "android", AppVersion = "1", CreatedAtUtc = DateTime.UtcNow, Token = new() { Token = $"token-{id}" }, Preference = new() { Language = language, PushEnabled = push } });
        }
        return await db.SaveChangesAsync();
    });

    private async Task<Guid> Queue(string key = "k", DateTimeOffset? when = null)
    {
        using var s = _host.Services.CreateScope();
        return await s.ServiceProvider.GetRequiredService<NotificationService>().QueueAsync(new() { TitleAr = "عيد مبارك", BodyAr = "تقبل الله", TitleEn = "Eid Mubarak" }, when, key, default);
    }

    private async Task<DispatchResult> Run()
    {
        var r = new HttpRequestMessage(HttpMethod.Post, "/api/v1/dispatch/run");
        r.Headers.Add("X-Dispatch-Key", DispatchKey);
        return (await (await _host.Web().SendAsync(r)).EnsureSuccessStatusCode().Content.ReadFromJsonAsync<DispatchResult>())!;
    }

    private Task<NotificationQueueItem> Item(Guid id) => _host.Db(db => db.NotificationQueue.AsNoTracking().Include(q => q.History).SingleAsync(q => q.Id == id));

    [Fact]
    public async Task Overlapping_runs_send_once_per_device_in_its_language()
    {
        await Devices(5);
        await Devices(2, "en");
        await Devices(1, push: false);
        _host.Push.Delay = TimeSpan.FromMilliseconds(50);
        var id = await Queue();
        await Task.WhenAll(Enumerable.Range(0, 5).Select(_ => Run()));
        await Run();
        Assert.Equal(7, _host.Push.Sent.Count);
        Assert.Equal(7, _host.Push.Sent.Select(s => s.Token).Distinct().Count());
        Assert.Equal(2, _host.Push.Sent.Count(s => s.Message.Title == "Eid Mubarak"));
        var q = await Item(id);
        Assert.Equal((QueueStatus.Submitted, 7, 7, 0), (q.Status, q.History!.Targeted, q.History.Accepted, q.History.Rejected));
    }

    [Fact]
    public async Task The_same_key_queues_once_even_when_requests_race()
    {
        await Devices(1);
        var ids = await Task.WhenAll(Enumerable.Range(0, 6).Select(_ => Queue("same")));
        Assert.Single(ids.Distinct());
        await Run();
        Assert.Single(_host.Push.Sent);
    }

    [Fact]
    public async Task Failures_are_retried_later_only_for_the_devices_that_failed()
    {
        await Devices(4);
        var tokens = await _host.Db(db => db.DeviceTokens.Select(x => x.Token).ToListAsync());
        var (bad, dead) = (tokens[0], tokens[1]);
        _host.Push.Answer = t => t == bad ? new(false, Error: "Unavailable", Retryable: true) : t == dead ? new(false, Error: "Unregistered", TokenInvalid: true) : new(true, "id");
        var id = await Queue();
        await Run();
        Assert.Equal(QueueStatus.Pending, (await Item(id)).Status);
        Assert.False(await _host.Db(db => db.DeviceTokens.AnyAsync(t => t.Token == dead)));
        await Run(); // still backing off
        Assert.Equal(4, _host.Push.Sent.Count);

        _host.Push.Answer = _ => new(true, "id");
        _host.Clock.Offset = TimeSpan.FromMinutes(5);
        await Run();
        Assert.Equal((5, bad), (_host.Push.Sent.Count, _host.Push.Sent[^1].Token));
        var q = await Item(id);
        Assert.Equal((QueueStatus.Submitted, 3, 1), (q.Status, q.History!.Accepted, q.History.Rejected));
    }

    [Fact]
    public async Task Permanent_trouble_ends_as_failed()
    {
        await Devices(1);
        _host.Push.Answer = _ => new(false, Error: "Unavailable", Retryable: true);
        var id = await Queue();
        for (var i = 0; i < 8; i++)
        {
            await Run();
            _host.Clock.Offset += TimeSpan.FromHours(1);
        }
        Assert.Equal((QueueStatus.Failed, 5), ((await Item(id)).Status, _host.Push.Sent.Count));
    }

    [Fact]
    public async Task A_crashed_run_is_taken_over_without_repeating_what_it_started()
    {
        await Devices(3);
        var id = await Queue();
        await _host.Db(async db =>
        {
            var first = await db.DeviceTokens.Select(t => t.InstallationId).FirstAsync();
            db.Add(new NotificationDeliveryLog { QueueItemId = id, InstallationId = first, Status = SubmissionStatus.Started, UpdatedAtUtc = DateTime.UtcNow });
            await db.SaveChangesAsync();
            return await db.NotificationQueue.ExecuteUpdateAsync(s => s.SetProperty(q => q.Status, QueueStatus.Sending).SetProperty(q => q.LockId, Guid.NewGuid()).SetProperty(q => q.LockedUntilUtc, DateTime.UtcNow.AddMinutes(5)));
        });
        await Run();
        Assert.Empty(_host.Push.Sent);
        _host.Clock.Offset = TimeSpan.FromMinutes(6);
        await Run();
        Assert.Equal(2, _host.Push.Sent.Count);
    }

    [Fact]
    public async Task Scheduled_announcements_wait_and_then_reach_the_app_inbox()
    {
        var id = await Queue(when: DateTimeOffset.UtcNow.AddHours(2));
        async Task<int> Inbox(long since) => (await Json(await _host.Web().GetAsync($"/api/v1/content/sync?since={since}"))).GetProperty("announcements").GetArrayLength();
        var before = await _host.Db(db => db.CurrentVersionAsync());
        Assert.Equal(0, (await Run()).Processed);
        Assert.Equal(0, await Inbox(0));
        _host.Clock.Offset = TimeSpan.FromHours(3);
        Assert.Equal(1, (await Run()).Processed);
        Assert.Equal(1, await Inbox(before)); // incremental sync sees it as well
        Assert.Equal(QueueStatus.Submitted, (await Item(id)).Status);
    }

    [Fact]
    public async Task Missing_credentials_are_reported_instead_of_claiming_success()
    {
        await Devices(1);
        _host.Push.IsConfigured = false;
        var id = await Queue();
        await Run();
        var q = await Item(id);
        Assert.Equal((QueueStatus.Failed, 0), (q.Status, q.History!.Accepted));
        Assert.Contains("Firebase", q.LastError);
    }

    [Fact]
    public async Task The_endpoint_needs_its_key()
    {
        Assert.Equal(HttpStatusCode.Unauthorized, (await _host.Web().PostAsync("/api/v1/dispatch/run", null)).StatusCode);
        await Assert.ThrowsAsync<RuleException>(() => Queue(when: DateTimeOffset.UtcNow.AddMinutes(-1)));
    }

    [Fact]
    public async Task Sending_through_the_api_twice_with_one_key_sends_once()
    {
        await Devices(2);
        var api = await _host.ApiAsAsync(Roles.Admin);
        for (var i = 0; i < 2; i++)
        {
            var r = new HttpRequestMessage(HttpMethod.Post, "/api/v1/admin/notifications/send") { Content = JsonContent.Create(new { titleAr = "إعلان", bodyAr = "نص" }) };
            r.Headers.Add("Idempotency-Key", "press-1");
            Assert.Equal("Submitted", (await Json(await api.SendAsync(r))).GetProperty("status").GetString());
        }
        Assert.Equal(2, _host.Push.Sent.Count);
        Assert.Equal(HttpStatusCode.BadRequest, (await api.PostAsJsonAsync("/api/v1/admin/notifications/send", new { titleAr = "x", bodyAr = "x" })).StatusCode);
    }
}
