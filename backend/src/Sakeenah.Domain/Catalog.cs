namespace Sakeenah.Domain;

/// <summary>Keys the mobile app understands. Keep in step with SIcon.known, alerts.dart and the app router.</summary>
public static class Catalog
{
    public static readonly IReadOnlyDictionary<string, string> Icons = new Dictionary<string, string>
    {
        ["bell"] = "جرس", ["tasbih"] = "مسبحة", ["repeat"] = "تكرار", ["star"] = "نجمة", ["quran"] = "مصحف",
        ["moon"] = "هلال", ["mosque"] = "مسجد", ["sunrise"] = "شروق", ["sunset"] = "غروب", ["sun"] = "شمس",
        ["kaaba"] = "الكعبة", ["heart"] = "قلب", ["clock"] = "ساعة", ["calendar"] = "تقويم", ["compass"] = "بوصلة",
        ["headphones"] = "سماعات", ["info"] = "معلومة", ["bookmark"] = "علامة", ["shield"] = "درع", ["globe"] = "عالم"
    };

    public static readonly IReadOnlyDictionary<string, string> Sounds = new Dictionary<string, string>
    {
        ["default"] = "صوت الجهاز", ["chime"] = "نغمة هادئة", ["adhan_1"] = "أذان بصوت عاقب عزيز",
        ["adhan_2"] = "أذان آخر", ["silent"] = "بدون صوت"
    };

    public static readonly IReadOnlyDictionary<string, string> Routes = new Dictionary<string, string>
    {
        ["/inbox"] = "صندوق الإشعارات", ["/home"] = "الرئيسية", ["/quran"] = "المصحف", ["/audio"] = "التلاوات",
        ["/adhkar"] = "الأذكار", ["/adhkar/morning"] = "أذكار الصباح", ["/adhkar/evening"] = "أذكار المساء",
        ["/duas"] = "الأدعية", ["/tasbeeh"] = "التسبيح", ["/prayers"] = "مواقيت الصلاة", ["/qibla"] = "القبلة",
        ["/hijri"] = "التقويم الهجري", ["/names"] = "أسماء الله الحسنى", ["/reminders"] = "التذكيرات"
    };
}

public static class Roles
{
    public const string SuperAdmin = nameof(SuperAdmin), Admin = nameof(Admin), ContentManager = nameof(ContentManager);
    public static readonly IReadOnlyDictionary<string, string> All = new Dictionary<string, string>
    {
        [SuperAdmin] = "مدير عام", [Admin] = "مدير", [ContentManager] = "مسؤول محتوى"
    };
}

/// <summary>Stored as "perm" role claims and editable from the permissions page.</summary>
public static class Permissions
{
    public const string ClaimType = "perm";
    public const string Reminders = "reminders", Schedules = "schedules", Notifications = "notifications", Content = "content",
        Devices = "devices", Logs = "logs", Settings = "settings";
    /// <summary>Managing administrators is tied to the SuperAdmin role and cannot be granted.</summary>
    public const string Admins = "admins";

    public static readonly IReadOnlyDictionary<string, string> All = new Dictionary<string, string>
    {
        [Reminders] = "إدارة التذكيرات والتصنيفات", [Schedules] = "جدولة التذكيرات وساعات الهدوء",
        [Notifications] = "إرسال الإشعارات", [Content] = "إدارة المحتوى والصور", [Devices] = "عرض الأجهزة المسجلة",
        [Logs] = "سجل الإرسال وسجل العمليات", [Settings] = "إعدادات النظام"
    };
}
