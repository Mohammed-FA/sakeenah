using System.ComponentModel.DataAnnotations;
using System.Text.RegularExpressions;
using Sakeenah.Domain;

namespace Sakeenah.Application;

/// <summary>Who is acting, for audit records. Implemented per host.</summary>
public interface ICurrentUser
{
    string? Name { get; }
    string? IpAddress { get; }
}

public record PushMessage(Guid Id, string Title, string Body, string Route, string? ImageUrl);
public record PushResult(bool Accepted, string? MessageId = null, string? Error = null, bool TokenInvalid = false, bool Retryable = false);

public interface IPushSender
{
    bool IsConfigured { get; }
    int BatchSize { get; }
    /// <summary>Returns one result per token, in order.</summary>
    Task<IReadOnlyList<PushResult>> SendAsync(PushMessage message, IReadOnlyList<string> tokens, CancellationToken ct);
}

/// <summary>Breaks a business rule. The message is Arabic and safe to show.</summary>
public class RuleException(string message, string field = "") : Exception(message)
{
    public string Field { get; } = field;
}

public class NotFoundException() : Exception("العنصر غير موجود.");

public class PagedQuery
{
    [Range(1, 100_000)] public int Page { get; set; } = 1;
    [Range(1, 100)] public int PageSize { get; set; } = 20;
}

public record Paged<T>(IReadOnlyList<T> Items, int Page, int PageSize, int Total)
{
    public int Pages => (Total + PageSize - 1) / PageSize;
}

public class ReminderQuery : PagedQuery
{
    [StringLength(100)] public string? Search { get; set; }
    public int? CategoryId { get; set; }
    /// <summary>active, inactive, draft or expired.</summary>
    [RegularExpression("active|inactive|draft|expired")] public string? State { get; set; }
}

public class ReminderInput : IValidatableObject
{
    [Display(Name = "التصنيف"), Range(1, int.MaxValue, ErrorMessage = "اختر التصنيف.")] public int CategoryId { get; set; }
    [Display(Name = "العنوان"), Required(ErrorMessage = "اكتب العنوان."), StringLength(120)] public string TitleAr { get; set; } = "";
    [Display(Name = "نص التذكير"), Required(ErrorMessage = "اكتب نص التذكير."), StringLength(500)] public string BodyAr { get; set; } = "";
    [Display(Name = "العنوان بالإنجليزية"), StringLength(120)] public string? TitleEn { get; set; }
    [Display(Name = "النص بالإنجليزية"), StringLength(500)] public string? BodyEn { get; set; }
    [Display(Name = "الأيقونة")] public string IconKey { get; set; } = "bell";
    [Display(Name = "الصوت")] public string SoundKey { get; set; } = "default";
    [Display(Name = "الأولوية"), Range(0, 10)] public int Priority { get; set; }
    [Display(Name = "الترتيب"), Range(0, 100_000)] public int SortOrder { get; set; }
    [Display(Name = "مفعّل")] public bool IsActive { get; set; } = true;
    [Display(Name = "منشور")] public bool IsPublished { get; set; } = true;
    public DateTimeOffset? StartAtUtc { get; set; }
    public DateTimeOffset? ExpireAtUtc { get; set; }
    /// <summary>Send back the value that was read to be warned about a concurrent edit.</summary>
    public byte[]? RowVersion { get; set; }

    public IEnumerable<ValidationResult> Validate(ValidationContext _)
    {
        if (!Catalog.Icons.ContainsKey(IconKey)) yield return new("الأيقونة غير معروفة.", [nameof(IconKey)]);
        if (!Catalog.Sounds.ContainsKey(SoundKey)) yield return new("الصوت غير معروف.", [nameof(SoundKey)]);
        if (ExpireAtUtc <= StartAtUtc) yield return new("يجب أن يكون تاريخ الانتهاء بعد تاريخ البداية.", [nameof(ExpireAtUtc)]);
    }
}

public record ReminderDto(int Id, int CategoryId, string Category, string TitleAr, string BodyAr, string? TitleEn, string? BodyEn,
    string IconKey, string SoundKey, int Priority, int SortOrder, bool IsActive, DateTime? PublishedAtUtc, DateTime? StartAtUtc,
    DateTime? ExpireAtUtc, DateTime CreatedAtUtc, DateTime UpdatedAtUtc, long Version, byte[]? RowVersion);

public class ScheduleInput : IValidatableObject
{
    public const int MinInterval = 15;

    [Display(Name = "اسم الحملة"), Required(ErrorMessage = "اكتب اسم الحملة."), StringLength(120)] public string Name { get; set; } = "";
    [Display(Name = "التصنيفات")] public List<int> CategoryIds { get; set; } = [];
    public DateTimeOffset? StartAtUtc { get; set; }
    public DateTimeOffset? EndAtUtc { get; set; }
    [Display(Name = "نوع الجدولة"), EnumDataType(typeof(ScheduleType))] public ScheduleType ScheduleType { get; set; }
    [Display(Name = "التكرار بالدقائق"), Range(MinInterval, 1440, ErrorMessage = "التكرار بين 15 و1440 دقيقة.")] public int? IntervalMinutes { get; set; }
    [Display(Name = "من")] public TimeOnly StartTime { get; set; } = new(8, 0);
    [Display(Name = "إلى")] public TimeOnly EndTime { get; set; } = new(22, 0);
    /// <summary>"HH:mm" values, for SpecificTimes.</summary>
    [Display(Name = "أوقات محددة")] public List<TimeOnly> SpecificTimes { get; set; } = [];
    [Display(Name = "بداية الهدوء")] public TimeOnly? QuietHoursStart { get; set; }
    [Display(Name = "نهاية الهدوء")] public TimeOnly? QuietHoursEnd { get; set; }
    [Display(Name = "الحد اليومي"), Range(1, 48, ErrorMessage = "الحد اليومي بين 1 و48.")] public int? MaximumDailyNotifications { get; set; }
    /// <summary>Bit 0 is Monday, bit 6 is Sunday.</summary>
    [Display(Name = "أيام الأسبوع"), Range(1, 127, ErrorMessage = "اختر يوماً واحداً على الأقل.")] public int DaysOfWeek { get; set; } = 127;
    [Display(Name = "طريقة الاختيار")] public SelectionMode? SelectionMode { get; set; }
    [Display(Name = "مفعّل")] public bool IsEnabled { get; set; } = true;
    public byte[]? RowVersion { get; set; }

    public IEnumerable<ValidationResult> Validate(ValidationContext _)
    {
        if (EndAtUtc <= StartAtUtc) yield return new("يجب أن تكون نهاية الحملة بعد بدايتها.", [nameof(EndAtUtc)]);
        if (ScheduleType == ScheduleType.Interval && EndTime <= StartTime) yield return new("يجب أن تكون نهاية الفترة بعد بدايتها.", [nameof(EndTime)]);
        if (ScheduleType == ScheduleType.SpecificTimes && SpecificTimes.Count is 0 or > 48) yield return new("أضف من وقت واحد إلى 48 وقتاً.", [nameof(SpecificTimes)]);
        if (QuietHoursStart == null != (QuietHoursEnd == null)) yield return new("حدد بداية الهدوء ونهايته معاً.", [nameof(QuietHoursEnd)]);
    }
}

public record ScheduleDto(int Id, int CampaignId, string Name, IReadOnlyList<int> CategoryIds, IReadOnlyList<string> Categories,
    DateTime? StartAtUtc, DateTime? EndAtUtc, ScheduleType ScheduleType, int? IntervalMinutes, TimeOnly StartTime, TimeOnly EndTime,
    IReadOnlyList<TimeOnly> SpecificTimes, TimeOnly? QuietHoursStart, TimeOnly? QuietHoursEnd, int? MaximumDailyNotifications,
    int DaysOfWeek, SelectionMode? SelectionMode, bool IsEnabled, DateTime UpdatedAtUtc, byte[]? RowVersion);

public partial class NotificationInput : IValidatableObject
{
    [Display(Name = "العنوان"), Required(ErrorMessage = "اكتب العنوان."), StringLength(120)] public string TitleAr { get; set; } = "";
    [Display(Name = "النص"), Required(ErrorMessage = "اكتب نص الإشعار."), StringLength(500)] public string BodyAr { get; set; } = "";
    [Display(Name = "العنوان بالإنجليزية"), StringLength(120)] public string? TitleEn { get; set; }
    [Display(Name = "النص بالإنجليزية"), StringLength(500)] public string? BodyEn { get; set; }
    [Display(Name = "الصفحة التي يفتحها"), StringLength(100)] public string Route { get; set; } = "/inbox";
    [Display(Name = "الصورة")] public int? ImageId { get; set; }

    [GeneratedRegex("^/[a-z0-9/_-]+$")] private static partial Regex RoutePattern();

    public virtual IEnumerable<ValidationResult> Validate(ValidationContext _)
    {
        if (!RoutePattern().IsMatch(Route)) yield return new("المسار غير صالح.", [nameof(Route)]);
    }
}

public class ScheduledNotificationInput : NotificationInput
{
    [Required] public DateTimeOffset? ScheduledAtUtc { get; set; }
}

public record NotificationDto(Guid Id, string TitleAr, string BodyAr, string Route, QueueStatus Status, DateTime ScheduledAtUtc, int Attempts,
    string? LastError, string? CreatedBy, DateTime? SentAtUtc, int Targeted, int Accepted, int Rejected);

public record Statistics(int RegisteredInstallations, int ActiveInstallations7Days, int ActiveInstallations30Days, int PushReachable,
    int ActiveReminders, int PublishedReminders, int ScheduledCampaigns, int PendingNotifications, int FailedNotifications,
    long SubmissionsAccepted, long SubmissionsRejected, DateTime? LastSyncAtUtc, long ContentVersion,
    IReadOnlyDictionary<string, int> ByPlatform, IReadOnlyDictionary<DateOnly, int> SyncsByDay);

public class RegisterInput
{
    [Required, RegularExpression("android|ios")] public string Platform { get; set; } = "";
    [Required, StringLength(20)] public string AppVersion { get; set; } = "";
    [Required, RegularExpression("ar|en")] public string Language { get; set; } = "ar";
}

public record RegisterResult(string InstallationId, string Secret);

public class TokenInput
{
    [Required, StringLength(512, MinimumLength = 20)] public string Token { get; set; } = "";
}

public class PreferencesInput
{
    [Required, RegularExpression("ar|en")] public string Language { get; set; } = "ar";
    public bool PushEnabled { get; set; }
    public bool GeneralReminders { get; set; }
}

public class DeviceSyncInput
{
    [Range(0, long.MaxValue)] public long ContentVersion { get; set; }
}
