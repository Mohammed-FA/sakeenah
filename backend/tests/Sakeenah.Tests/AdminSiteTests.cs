using System.Net;
using System.Text.RegularExpressions;
using Microsoft.EntityFrameworkCore;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Services;
using Site = Sakeenah.Tests.Host<Sakeenah.Admin.Program>;

namespace Sakeenah.Tests;

public partial class AdminSiteTests(Site host) : IClassFixture<Site>
{
    [GeneratedRegex("name=\"__RequestVerificationToken\"[^>]*value=\"([^\"]+)\"")] private static partial Regex Csrf();

    private static async Task<HttpResponseMessage> Post(HttpClient http, string page, string action, params (string Name, string Value)[] fields)
    {
        var token = Csrf().Match(await http.GetStringAsync(page)).Groups[1].Value;
        return await http.PostAsync(action, new FormUrlEncodedContent(fields.Select(f => KeyValuePair.Create(f.Name, f.Value)).Append(new("__RequestVerificationToken", token))));
    }

    private static async Task<string> Text(HttpResponseMessage r) => WebUtility.HtmlDecode(await r.Content.ReadAsStringAsync());

    private async Task<HttpClient> SignIn(string role = Roles.SuperAdmin)
    {
        var http = host.Web();
        var r = await Post(http, "/Account/Login", "/Account/Login", ("Email", await host.AdminAsync(role)), ("Password", Site.Password));
        Assert.Equal(HttpStatusCode.Redirect, r.StatusCode);
        var cookie = r.Headers.GetValues("Set-Cookie").Single(c => c.StartsWith("__Host-sakeenah="));
        foreach (var flag in new[] { "secure", "httponly", "samesite=strict" }) Assert.Contains(flag, cookie);
        return http;
    }

    private static readonly string[] Pages =
    [
        "/", "/Home/Statistics", "/Home/Devices", "/Home/Audit", "/Reminders", "/Reminders/Create", "/Reminders/Edit/1", "/Reminders/Preview/1", "/Categories", "/Categories/Edit", "/Categories/Edit/1",
        "/Schedules", "/Schedules/Create", "/Schedules/Edit/1", "/Schedules/Recurrence", "/Schedules/Quiet", "/Notifications/Send", "/Notifications/History", "/Content", "/Content/Edit", "/Content/Media",
        "/System/Settings", "/System/Admins", "/System/EditAdmin", "/System/Access", "/Account/Security"
    ];

    [Fact]
    public async Task Every_page_opens_for_the_super_admin_and_none_for_visitors()
    {
        var (admin, visitor) = (await SignIn(), host.Web());
        foreach (var p in Pages)
        {
            var r = await admin.GetAsync(p);
            Assert.True(r.StatusCode == HttpStatusCode.OK, $"{p}: {r.StatusCode}");
            Assert.Contains("dir=\"rtl\"", await r.Content.ReadAsStringAsync());
            var v = await visitor.GetAsync(p);
            Assert.True(v.StatusCode == HttpStatusCode.Redirect && v.Headers.Location!.OriginalString.Contains("/Account/Login"), p);
        }
    }

    [Fact]
    public async Task Roles_limit_pages_and_posts_need_the_form_token()
    {
        var editor = await SignIn(Roles.ContentManager);
        Assert.Equal(HttpStatusCode.OK, (await editor.GetAsync("/Reminders")).StatusCode);
        foreach (var p in new[] { "/Schedules", "/System/Admins", "/System/Access", "/System/Settings", "/Notifications/Send" })
            Assert.Contains("/Account/Denied", (await editor.GetAsync(p)).Headers.Location!.OriginalString);
        Assert.Equal(HttpStatusCode.BadRequest, (await editor.PostAsync("/Reminders/Delete/1", null)).StatusCode);
        Assert.True(await host.Db(db => db.ReminderMessages.AnyAsync(m => m.Id == 1)));
    }

    [Fact]
    public async Task Reminder_lifecycle_through_the_forms()
    {
        var http = await SignIn();
        const string body = "تذكير من اللوحة";
        (string Name, string Value)[] form = [("CategoryId", "1"), ("TitleAr", "سكينة"), ("BodyAr", body), ("IconKey", "bell"), ("SoundKey", "chime"), ("Priority", "0"), ("SortOrder", "3"), ("IsActive", "true"), ("IsPublished", "false"), ("StartLocal", "2030-07-01T12:00")];
        Assert.Equal(HttpStatusCode.Redirect, (await Post(http, "/Reminders/Create", "/Reminders/Create", form)).StatusCode);
        Task<ReminderMessage> Mine() => host.Db(db => db.ReminderMessages.AsNoTracking().OrderBy(m => m.Id).FirstAsync(m => m.BodyAr == body));
        var m = await Mine();
        Assert.Null(m.PublishedAtUtc);
        Assert.Equal(new DateTime(2030, 7, 1, 9, 0, 0), m.StartAtUtc); // Cairo summer time is UTC+3
        Assert.True(await host.Db(db => db.AuditLogs.AnyAsync(a => a.EntityType == "ReminderMessage" && a.EntityId == m.Id.ToString() && a.Action == "Added")));
        await Post(http, "/Reminders", $"/Reminders/Publish/{m.Id}");
        Assert.NotNull((await Mine()).PublishedAtUtc);
        Assert.Contains("/Reminders/Edit/", (await Post(http, "/Reminders", $"/Reminders/Duplicate/{m.Id}")).Headers.Location!.OriginalString);

        var bad = await Post(http, "/Reminders/Create", "/Reminders/Create", [.. form.Select(f => f.Name == "BodyAr" ? ("BodyAr", "") : f)]);
        Assert.Contains("اكتب نص التذكير", await Text(bad));
    }

    [Fact]
    public async Task Switching_a_category_off_removes_its_messages_from_devices()
    {
        var http = await SignIn();
        var since = await host.Db(db => db.CurrentVersionAsync());
        var r = await Post(http, "/Categories/Edit/6", "/Categories/Edit/6", ("Id", "6"), ("Key", "prayer"), ("NameAr", "الصلاة"), ("IconKey", "mosque"), ("SortOrder", "6"), ("IsActive", "false"));
        Assert.Equal(HttpStatusCode.Redirect, r.StatusCode);
        var sync = await host.Db(db => new SyncService(db, TimeProvider.System).GetAsync(since, "ar", default));
        Assert.Contains(7, sync.DeletedReminderIds);
        Assert.DoesNotContain("prayer", sync.Categories.Select(c => c.Key));
    }

    [Fact]
    public async Task Schedule_form_reads_times_days_and_shows_errors()
    {
        var http = await SignIn();
        (string Name, string Value)[] form = [("Name", "أوقات"), ("ScheduleType", "SpecificTimes"), ("TimesText", "06:30، 13:00"), ("StartTime", "08:00"), ("EndTime", "22:00"), ("Days", "-1"), ("Days", "4"), ("IsEnabled", "true")];
        var r = await Post(http, "/Schedules/Create", "/Schedules/Create", form);
        Assert.True(r.StatusCode == HttpStatusCode.Redirect, await Text(r));
        var s = await host.Db(db => db.ReminderSchedules.AsNoTracking().OrderBy(x => x.Id).LastAsync());
        Assert.Equal([390, 780], s.SpecificMinutes);
        Assert.Equal(16, s.DaysOfWeek);
        var html = await Text(await Post(http, "/Schedules/Create", "/Schedules/Create", [.. form.Select(f => f.Name == "TimesText" ? ("TimesText", "25:99") : f).Where(f => f != ("Days", "4"))]));
        Assert.Contains("الوقت «25:99» غير صالح", html);
        Assert.Contains("اختر يوماً واحداً على الأقل", html);
    }

    [Fact]
    public async Task Super_admin_creates_accounts_with_strong_passwords_only()
    {
        var http = await SignIn();
        var email = $"{Guid.NewGuid():N}@example.test";
        (string, string)[] Form(string mail, string password) => [("Id", Guid.Empty.ToString()), ("DisplayName", "جديد"), ("Email", mail), ("Role", "Admin"), ("Password", password), ("IsActive", "true")];
        Assert.Equal(HttpStatusCode.Redirect, (await Post(http, "/System/EditAdmin", "/System/EditAdmin", Form(email, Site.Password))).StatusCode);
        Assert.True(await host.Db(db => db.Users.AnyAsync(u => u.Email == email)));
        Assert.Contains("أضف رقماً", await Text(await Post(http, "/System/EditAdmin", "/System/EditAdmin", Form("weak@example.test", "aaaaaaaaaaaaaa"))));
        Assert.False(await host.Db(db => db.Users.AnyAsync(u => u.Email == "weak@example.test")));
    }

    [Fact]
    public async Task Permission_changes_are_saved()
    {
        var http = await SignIn();
        await Post(http, "/System/Access", "/System/Access", ("grants", "Admin:schedules"), ("grants", "Admin:admins"), ("grants", "ContentManager:reminders"), ("grants", "ContentManager:content"));
        var saved = await host.Db(db => db.RoleClaims.Select(c => c.ClaimValue!).ToListAsync());
        Assert.Equal(["content", "reminders", "schedules"], saved.Order()); // "admins" cannot be granted
    }

    [Fact]
    public async Task Uploads_are_checked_by_content()
    {
        var http = await SignIn();
        async Task Upload(byte[] bytes, string alt)
        {
            var token = Csrf().Match(await http.GetStringAsync("/Content/Media")).Groups[1].Value;
            await http.PostAsync("/Content/Upload", new MultipartFormDataContent { { new StringContent(token), "__RequestVerificationToken" }, { new StringContent(alt), "altAr" }, { new ByteArrayContent(bytes), "file", "x.png" } });
        }
        await Upload("<script>"u8.ToArray(), "سيئة");
        await Upload([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0], "جيدة");
        var m = Assert.Single(await host.Db(db => db.MediaAssets.AsNoTracking().ToListAsync()));
        Assert.Equal(("جيدة", "image/png"), (m.AltAr, m.ContentType));
        Assert.Equal("image/png", (await http.GetAsync($"/Content/Image/{m.Id}")).Content.Headers.ContentType!.MediaType);
    }
}
