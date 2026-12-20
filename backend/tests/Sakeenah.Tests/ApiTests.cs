using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;
using static Sakeenah.Tests.Host<Sakeenah.Api.Program>;

namespace Sakeenah.Tests;

public class ApiTests(Host<Api.Program> host) : IClassFixture<Host<Api.Program>>
{
    private static object Reminder(string body = "نص", bool published = true, string? rowVersion = null) => new { categoryId = 1, titleAr = "عنوان", bodyAr = body, isPublished = published, rowVersion };
    private async Task<JsonElement> Sync(long since) => await Json(await host.Web().GetAsync($"/api/v1/content/sync?since={since}"));
    private static int[] Ids(JsonElement e, string list = "reminders") => [.. e.GetProperty(list).EnumerateArray().Select(x => x.ValueKind == JsonValueKind.Number ? x.GetInt32() : x.GetProperty("id").GetInt32())];

    [Fact]
    public async Task First_sync_is_complete_and_matches_what_the_app_reads()
    {
        var s = await Sync(0);
        Assert.True(s.GetProperty("full").GetBoolean());
        Assert.True(s.GetProperty("version").GetInt64() >= 1);
        var m = s.GetProperty("reminders")[0];
        foreach (var k in new[] { "id", "category", "titleAr", "bodyAr", "titleEn", "bodyEn", "iconKey", "soundKey", "priority", "sortOrder", "isActive", "startAtUtc", "expireAtUtc" }) Assert.True(m.TryGetProperty(k, out _), k);
        var rule = s.GetProperty("schedules")[0];
        foreach (var k in new[] { "intervalMinutes", "startMinute", "endMinute", "quietStartMinute", "quietEndMinute", "maximumDailyNotifications", "daysOfWeek", "selectionMode", "specificMinutes", "startAtUtc", "expireAtUtc", "categories" }) Assert.True(rule.TryGetProperty(k, out _), k);
        Assert.Contains("dhikr", s.GetProperty("categories").EnumerateArray().Select(c => c.GetProperty("key").GetString()));
        foreach (var k in new[] { "deletedReminderIds", "content", "announcements" }) Assert.Equal(JsonValueKind.Array, s.GetProperty(k).ValueKind);
    }

    [Fact]
    public async Task Edits_drafts_deactivation_and_deletion_reach_devices_incrementally()
    {
        var api = await host.ApiAsAsync();
        async Task<int> Add(object o) => (await Json(await api.PostAsJsonAsync("/api/v1/admin/reminders", o))).GetProperty("id").GetInt32();
        int a = await Add(Reminder()), b = await Add(Reminder()), c = await Add(Reminder()), draft = await Add(Reminder(published: false));
        var full = await Sync(0);
        Assert.Contains(a, Ids(full));
        Assert.DoesNotContain(draft, Ids(full));

        var v = full.GetProperty("version").GetInt64();
        (await api.PutAsJsonAsync($"/api/v1/admin/reminders/{a}", new { categoryId = 1, titleAr = "عنوان", bodyAr = "معدّل", startAtUtc = "2030-01-01T10:00:00+02:00" })).EnsureSuccessStatusCode();
        (await api.PutAsJsonAsync($"/api/v1/admin/reminders/{b}", new { categoryId = 1, titleAr = "عنوان", bodyAr = "نص", isActive = false })).EnsureSuccessStatusCode();
        Assert.Equal(HttpStatusCode.NoContent, (await api.DeleteAsync($"/api/v1/admin/reminders/{c}")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await api.DeleteAsync($"/api/v1/admin/reminders/{c}")).StatusCode);

        var d = await Sync(v);
        Assert.False(d.GetProperty("full").GetBoolean());
        var m = Assert.Single(d.GetProperty("reminders").EnumerateArray());
        Assert.Equal((a, "معدّل", "2030-01-01T08:00:00Z"), (m.GetProperty("id").GetInt32(), m.GetProperty("bodyAr").GetString(), m.GetProperty("startAtUtc").GetString()));
        Assert.Equal([b, c], Ids(d, "deletedReminderIds").Order());
        Assert.True((await Sync(1_000_000)).GetProperty("full").GetBoolean()); // the server database was rebuilt
    }

    [Fact]
    public async Task Unchanged_content_answers_304()
    {
        var v = (await Sync(0)).GetProperty("version").GetInt64();
        var r = new HttpRequestMessage(HttpMethod.Get, $"/api/v1/content/sync?since={v}");
        r.Headers.TryAddWithoutValidation("If-None-Match", $"\"{v}\"");
        Assert.Equal(HttpStatusCode.NotModified, (await host.Web().SendAsync(r)).StatusCode);
    }

    [Fact]
    public async Task Simultaneous_edits_get_different_versions()
    {
        var api = await host.ApiAsAsync();
        var made = await Task.WhenAll(Enumerable.Range(0, 8).Select(async i => await Json(await api.PostAsJsonAsync("/api/v1/admin/reminders", Reminder("متزامن " + i)))));
        Assert.Equal(8, made.Select(m => m.GetProperty("version").GetInt64()).Distinct().Count());
    }

    [Fact]
    public async Task A_stale_edit_is_refused_and_bad_input_is_explained()
    {
        var api = await host.ApiAsAsync();
        var m = await Json(await api.PostAsJsonAsync("/api/v1/admin/reminders", Reminder()));
        var (url, v) = ($"/api/v1/admin/reminders/{m.GetProperty("id")}", m.GetProperty("rowVersion").GetString());
        Assert.Equal(HttpStatusCode.OK, (await api.PutAsJsonAsync(url, Reminder("أول", rowVersion: v))).StatusCode);
        Assert.Equal(HttpStatusCode.Conflict, (await api.PutAsJsonAsync(url, Reminder("ثانٍ", rowVersion: v))).StatusCode);

        var bad = await api.PostAsJsonAsync("/api/v1/admin/reminders", new { categoryId = 1, titleAr = "", bodyAr = "x" });
        Assert.Equal(HttpStatusCode.BadRequest, bad.StatusCode);
        Assert.Equal("application/problem+json", bad.Content.Headers.ContentType!.MediaType);
        Assert.True((await Json(bad)).GetProperty("errors").TryGetProperty("TitleAr", out _));
        Assert.Equal(HttpStatusCode.BadRequest, (await api.PostAsJsonAsync("/api/v1/admin/reminders", new { categoryId = 999, titleAr = "x", bodyAr = "x" })).StatusCode);
    }

    [Fact]
    public async Task Schedule_changes_reach_devices()
    {
        var api = await host.ApiAsAsync();
        var made = await Json(await api.PostAsJsonAsync("/api/v1/admin/schedules", new { name = "رمضان", categoryIds = new[] { 4 }, intervalMinutes = 30, startTime = "09:00", endTime = "20:00" }));
        var url = $"/api/v1/admin/schedules/{made.GetProperty("id")}";
        JsonElement? Mine(JsonElement s) => s.GetProperty("schedules").EnumerateArray().Where(x => x.GetProperty("startMinute").GetInt32() == 540).Cast<JsonElement?>().SingleOrDefault();
        var s = await Sync(0);
        Assert.Equal((30, "quran"), (Mine(s)!.Value.GetProperty("intervalMinutes").GetInt32(), Mine(s)!.Value.GetProperty("categories")[0].GetString()));

        // Only the category list changes here: it must still produce a new version.
        (await api.PutAsJsonAsync(url, new { name = "رمضان", categoryIds = new[] { 5 }, intervalMinutes = 30, startTime = "09:00", endTime = "20:00" })).EnsureSuccessStatusCode();
        var next = await Sync(s.GetProperty("version").GetInt64());
        Assert.True(next.GetProperty("version").GetInt64() > s.GetProperty("version").GetInt64());
        Assert.Equal("dua", Mine(next)!.Value.GetProperty("categories")[0].GetString());

        (await api.PutAsJsonAsync(url, new { name = "رمضان", intervalMinutes = 30, startTime = "09:00", endTime = "20:00", isEnabled = false })).EnsureSuccessStatusCode();
        Assert.Null(Mine(await Sync(0)));
    }

    [Fact]
    public async Task Administration_needs_a_valid_account_with_the_right_permission()
    {
        foreach (var path in new[] { "reminders", "schedules", "notifications/history", "dashboard/statistics" })
            Assert.Equal(HttpStatusCode.Unauthorized, (await host.Web().GetAsync("/api/v1/admin/" + path)).StatusCode);
        var editor = await host.ApiAsAsync(Roles.ContentManager);
        Assert.Equal(HttpStatusCode.OK, (await editor.GetAsync("/api/v1/admin/reminders")).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await editor.GetAsync("/api/v1/admin/schedules")).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await editor.PostAsJsonAsync("/api/v1/admin/notifications/send", new { titleAr = "x", bodyAr = "x" })).StatusCode);
    }

    [Fact]
    public async Task Repeated_wrong_passwords_lock_the_account_and_deactivation_ends_sessions()
    {
        var email = await host.AdminAsync();
        var api = await host.ApiAsAsync(email: email);
        Task<HttpResponseMessage> Login(string p) => host.Web().PostAsJsonAsync("/api/v1/admin/auth/login", new { email, password = p });
        await host.Db(db => db.Users.Where(u => u.Email == email).ExecuteUpdateAsync(s => s.SetProperty(u => u.AccessFailedCount, 4)));
        Assert.Equal(HttpStatusCode.Unauthorized, (await Login("wrong")).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await Login(Password)).StatusCode); // right, but locked

        Assert.Equal(HttpStatusCode.OK, (await api.GetAsync("/api/v1/admin/reminders")).StatusCode);
        await host.Db(db => db.Users.Where(u => u.Email == email).ExecuteUpdateAsync(s => s.SetProperty(u => u.IsActive, false)));
        Assert.Equal(HttpStatusCode.Unauthorized, (await api.GetAsync("/api/v1/admin/reminders")).StatusCode);
    }

    [Fact]
    public async Task Two_factor_accounts_need_the_code()
    {
        var email = await host.AdminAsync();
        await host.Db(db => db.Users.Where(u => u.Email == email).ExecuteUpdateAsync(s => s.SetProperty(u => u.TwoFactorEnabled, true)));
        Assert.Equal(HttpStatusCode.Unauthorized, (await host.Web().PostAsJsonAsync("/api/v1/admin/auth/login", new { email, password = Password })).StatusCode);
    }

    [Fact]
    public async Task Weak_passwords_are_refused()
    {
        using var s = host.Services.CreateScope();
        var users = s.ServiceProvider.GetRequiredService<UserManager<AdminUser>>();
        foreach (var p in new[] { "short1!A", "alllowercase123!", "NoDigitsHere!!", "NoSymbols12345" })
            Assert.False((await users.CreateAsync(new() { UserName = "w@example.test", Email = "w@example.test" }, p)).Succeeded, p);
    }

    [Fact]
    public async Task A_device_lives_and_is_fully_deleted()
    {
        var http = host.Web();
        var reg = await Json(await http.PostAsJsonAsync("/api/v1/devices/register", new { platform = "android", appVersion = "1.0.0", language = "ar" }));
        var (id, secret) = (Guid.Parse(reg.GetProperty("installationId").GetString()!), reg.GetProperty("secret").GetString());
        Assert.Equal(HttpStatusCode.Unauthorized, (await http.PostAsJsonAsync("/api/v1/devices/sync", new { contentVersion = 1 })).StatusCode);
        http.DefaultRequestHeaders.Add("X-Installation-Id", id.ToString());
        http.DefaultRequestHeaders.Add("X-Installation-Secret", "wrong");
        Assert.Equal(HttpStatusCode.Unauthorized, (await http.DeleteAsync("/api/v1/devices/registration")).StatusCode);
        http.DefaultRequestHeaders.Remove("X-Installation-Secret");
        http.DefaultRequestHeaders.Add("X-Installation-Secret", secret);

        for (var i = 0; i < 2; i++) // repeating a request changes nothing
        {
            (await http.PutAsJsonAsync("/api/v1/devices/preferences", new { language = "en", pushEnabled = true, generalReminders = true })).EnsureSuccessStatusCode();
            (await http.PutAsJsonAsync("/api/v1/devices/token", new { token = new string('t', 40) })).EnsureSuccessStatusCode();
        }
        (await http.PostAsJsonAsync("/api/v1/devices/sync", new { contentVersion = 3 })).EnsureSuccessStatusCode();
        var d = await host.Db(db => db.DeviceInstallations.AsNoTracking().Include(x => x.Token).SingleAsync(x => x.Id == id));
        Assert.NotNull(d.Token);
        Assert.NotEqual(secret, d.SecretHash);
        Assert.Equal(3, d.ContentVersion);

        (await http.PutAsJsonAsync("/api/v1/devices/preferences", new { language = "en", pushEnabled = false, generalReminders = true })).EnsureSuccessStatusCode();
        Assert.False(await host.Db(db => db.DeviceTokens.AnyAsync(t => t.InstallationId == id)));
        (await http.DeleteAsync("/api/v1/devices/registration")).EnsureSuccessStatusCode();
        Assert.False(await host.Db(db => db.DeviceInstallations.AnyAsync(x => x.Id == id)));
        Assert.False(await host.Db(db => db.SyncLogs.AnyAsync(x => x.InstallationId == id)));
    }

    [Fact]
    public async Task Public_endpoints_health_and_documentation_answer()
    {
        var http = host.Web();
        foreach (var p in new[] { "/health", "/api/v1/app/config", "/api/v1/reminders?pageSize=2", "/api/v1/reminders/categories", "/api/v1/reminders/schedule", "/api/v1/content/version" })
            Assert.Equal(HttpStatusCode.OK, (await http.GetAsync(p)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await http.GetAsync("/api/v1/reminders?pageSize=5000")).StatusCode);
        var paths = (await Json(await http.GetAsync("/swagger/v1/swagger.json"))).GetProperty("paths").EnumerateObject().SelectMany(p => p.Value.EnumerateObject().Select(m => $"{m.Name.ToUpper()} {p.Name}")).ToHashSet();
        foreach (var e in new[] { "GET /api/v1/app/config", "GET /api/v1/reminders", "GET /api/v1/reminders/categories", "GET /api/v1/reminders/schedule", "GET /api/v1/content/version", "GET /api/v1/content/sync",
            "POST /api/v1/devices/register", "PUT /api/v1/devices/token", "PUT /api/v1/devices/preferences", "POST /api/v1/devices/sync", "DELETE /api/v1/devices/registration", "POST /api/v1/admin/auth/login",
            "GET /api/v1/admin/reminders", "POST /api/v1/admin/reminders", "PUT /api/v1/admin/reminders/{id}", "DELETE /api/v1/admin/reminders/{id}", "GET /api/v1/admin/schedules", "POST /api/v1/admin/schedules",
            "PUT /api/v1/admin/schedules/{id}", "POST /api/v1/admin/notifications/send", "POST /api/v1/admin/notifications/schedule", "GET /api/v1/admin/notifications/history", "GET /api/v1/admin/dashboard/statistics" })
            Assert.Contains(e, paths);
    }

    [Fact]
    public async Task Dua_calendar_is_valid_and_public_content_is_readable_from_the_browser_version()
    {
        var http = host.Web();
        var r = await http.GetAsync("/api/v1/calendar/duas.ics?every=60&from=8&to=22");
        Assert.Equal("text/calendar", r.Content.Headers.ContentType?.MediaType);
        var ics = await r.Content.ReadAsStringAsync();
        var lines = ics.Split("\r\n", StringSplitOptions.RemoveEmptyEntries);
        Assert.All(lines, l => Assert.True(System.Text.Encoding.UTF8.GetByteCount(l) <= 75, l));
        var events = lines.Count(l => l == "BEGIN:VEVENT");
        Assert.Equal(15 * 14, events); // 08:00 to 21:00 hourly, yesterday plus 14 days
        Assert.Equal(events, lines.Where(l => l.StartsWith("UID:")).Distinct().Count());
        // Floating times: each phone reads them in its own time zone.
        Assert.All(lines.Where(l => l.StartsWith("DTSTART:")), l => Assert.False(l.EndsWith('Z'), l));
        Assert.Equal(HttpStatusCode.BadRequest, (await http.GetAsync("/api/v1/calendar/duas.ics?every=2")).StatusCode);

        var get = new HttpRequestMessage(HttpMethod.Get, "/api/v1/content/version");
        get.Headers.Add("Origin", "https://example.test");
        Assert.Equal("*", (await http.SendAsync(get)).Headers.GetValues("Access-Control-Allow-Origin").Single());
        var admin = new HttpRequestMessage(HttpMethod.Get, "/api/v1/admin/reminders");
        admin.Headers.Add("Origin", "https://example.test");
        Assert.False((await http.SendAsync(admin)).Headers.Contains("Access-Control-Allow-Origin"));
    }

    [Fact]
    public async Task Migrations_match_the_model() => Assert.False(await host.Db(db => Task.FromResult(db.Database.HasPendingModelChanges())));
}
