using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Sakeenah.Domain;

namespace Sakeenah.Infrastructure.Data;

/// <summary>Reference data, part of the migrations. Contains no accounts: see <see cref="Setup"/>.</summary>
public static class Seed
{
    private static readonly DateTime At = new(2026, 12, 1, 0, 0, 0, DateTimeKind.Utc);

    public static void Apply(ModelBuilder b)
    {
        b.Entity<ContentVersion>().HasData(new ContentVersion { Id = 1, CreatedAtUtc = At, CreatedBy = "seed" });

        // Keys match defaultCategories in the app.
        (string Key, string Ar, string En, string Icon)[] categories =
        [
            ("dhikr", "ذكر الله", "Remembrance", "tasbih"), ("istighfar", "الاستغفار", "Seeking forgiveness", "repeat"),
            ("salawat", "الصلاة على النبي", "Blessings on the Prophet", "star"), ("quran", "القرآن الكريم", "Quran", "quran"),
            ("dua", "الدعاء", "Supplication", "moon"), ("prayer", "الصلاة", "Prayer", "mosque"),
            ("daily_adhkar", "الأذكار اليومية", "Daily adhkar", "sunrise"), ("general", "تذكيرات عامة", "General", "bell")
        ];
        b.Entity<ReminderCategory>().HasData(categories.Select((c, i) => new ReminderCategory
        {
            Id = i + 1, Key = c.Key, NameAr = c.Ar, NameEn = c.En, IconKey = c.Icon, SortOrder = i + 1, Version = 1, CreatedAtUtc = At, UpdatedAtUtc = At
        }));

        (int Category, string TitleAr, string BodyAr, string TitleEn, string BodyEn)[] messages =
        [
            (1, "سكينة | ذكر الله", "سبحان الله وبحمده، سبحان الله العظيم.", "Sakeenah | Remembrance", "Glory and praise be to Allah; glory be to Allah, the Most Great."),
            (3, "سكينة | الصلاة على النبي", "صلِّ على النبي ﷺ.", "Sakeenah | Salawat", "Send blessings upon the Prophet ﷺ."),
            (4, "سكينة | القرآن الكريم", "لا تنسَ قراءة وردك اليومي من القرآن.", "Sakeenah | Quran", "Remember your daily portion of the Quran."),
            (2, "سكينة | الاستغفار", "أستغفر الله العظيم وأتوب إليه.", "Sakeenah | Istighfar", "I seek forgiveness from Allah the Almighty and repent to Him."),
            (1, "سكينة | ذكر الله", "لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير.", "Sakeenah | Remembrance", "There is no god but Allah alone, without partner. His is the dominion and the praise, and He has power over all things."),
            (1, "سكينة | ذكر الله", "لا حول ولا قوة إلا بالله.", "Sakeenah | Remembrance", "There is no might nor power except with Allah."),
            (6, "سكينة | قيام الليل", "اجعل لك نصيباً من قيام الليل.", "Sakeenah | Night prayer", "Keep a share of the night for prayer."),
            (5, "سكينة | الدعاء", "خصّص لحظة الآن للدعاء لنفسك ولوالديك وللمسلمين.", "Sakeenah | Supplication", "Take a moment to pray for yourself, your parents and all Muslims.")
        ];
        b.Entity<ReminderMessage>().HasData(messages.Select((m, i) => new ReminderMessage
        {
            Id = i + 1, CategoryId = m.Category, TitleAr = m.TitleAr, BodyAr = m.BodyAr, TitleEn = m.TitleEn, BodyEn = m.BodyEn,
            IconKey = categories[m.Category - 1].Icon, SortOrder = i + 1, PublishedAtUtc = At, Version = 1, CreatedAtUtc = At, UpdatedAtUtc = At
        }));

        b.Entity<ReminderSettings>().HasData(new ReminderSettings
        {
            Id = 1, QuietHoursStart = new(22, 0), QuietHoursEnd = new(8, 0), Version = 1, CreatedAtUtc = At, UpdatedAtUtc = At
        });
        b.Entity<ReminderCampaign>().HasData(new ReminderCampaign { Id = 1, Name = "التذكيرات اليومية", Version = 1, CreatedAtUtc = At, UpdatedAtUtc = At });
        b.Entity<ReminderSchedule>().HasData(new ReminderSchedule { Id = 1, CampaignId = 1, Version = 1, CreatedAtUtc = At, UpdatedAtUtc = At });

        b.Entity<ApplicationSetting>().HasData(
            Setting("MinimumAppVersion", "1.0.0", "أقل إصدار مدعوم من التطبيق"),
            Setting("LatestAppVersion", "1.0.0", "أحدث إصدار منشور في المتاجر"),
            Setting("SupportEmail", "", "بريد الدعم الذي يظهر للمستخدمين (اختياري)"),
            Setting("PublicApiBaseUrl", "", "عنوان الـ API العام https://… ويلزم لإرفاق الصور بالإشعارات"));

        // Fixed identifiers keep the generated migrations stable.
        var roles = Roles.All.Keys.Select((name, i) => new IdentityRole<Guid>
        {
            Id = new Guid($"5a4ee4a0-0000-4000-8000-00000000000{i + 1}"), Name = name, NormalizedName = name.ToUpperInvariant(), ConcurrencyStamp = $"seed-{i + 1}"
        }).ToArray();
        b.Entity<IdentityRole<Guid>>().HasData(roles);
        var grants = Permissions.All.Keys.Select(p => (Role: roles[1], Permission: p))
            .Concat(new[] { Permissions.Reminders, Permissions.Content }.Select(p => (Role: roles[2], Permission: p)));
        b.Entity<IdentityRoleClaim<Guid>>().HasData(grants.Select((g, i) => new IdentityRoleClaim<Guid>
        {
            Id = i + 1, RoleId = g.Role.Id, ClaimType = Permissions.ClaimType, ClaimValue = g.Permission
        }));
    }

    private static ApplicationSetting Setting(string key, string value, string description) =>
        new() { Key = key, Value = value, DescriptionAr = description, UpdatedAtUtc = At };
}
