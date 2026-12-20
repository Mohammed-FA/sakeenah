using System.ComponentModel.DataAnnotations;
using Sakeenah.Application;

namespace Sakeenah.Admin;

public class LoginForm
{
    [Display(Name = "البريد الإلكتروني"), Required, StringLength(256)] public string Email { get; set; } = "";
    [Display(Name = "كلمة المرور"), Required, StringLength(200), DataType(DataType.Password)] public string Password { get; set; } = "";
    public string? ReturnUrl { get; set; }
}

public class CodeForm
{
    [Display(Name = "رمز التحقق أو رمز الاسترداد"), Required, StringLength(20)] public string Code { get; set; } = "";
    public string? ReturnUrl { get; set; }
}

public class PasswordForm
{
    [Display(Name = "كلمة المرور الحالية"), Required, StringLength(200), DataType(DataType.Password)] public string Current { get; set; } = "";
    [Display(Name = "كلمة المرور الجديدة"), Required, StringLength(200, MinimumLength = 12), DataType(DataType.Password)] public string New { get; set; } = "";
    [Display(Name = "تأكيد كلمة المرور الجديدة"), Required, Compare(nameof(New)), DataType(DataType.Password)] public string Confirm { get; set; } = "";
}

public class ReminderForm : ReminderInput
{
    [Display(Name = "يبدأ في"), DataType(DataType.DateTime)] public DateTime? StartLocal { get; set; }
    [Display(Name = "ينتهي في"), DataType(DataType.DateTime)] public DateTime? ExpireLocal { get; set; }
}

public class ScheduleForm : ScheduleInput
{
    [Display(Name = "بداية الحملة")] public DateTime? StartLocal { get; set; }
    [Display(Name = "نهاية الحملة")] public DateTime? EndLocal { get; set; }
    [Display(Name = "الأوقات (مثال: 06:30، 13:00)"), StringLength(400)] public string? TimesText { get; set; }
    /// <summary>Bit numbers of the chosen days.</summary>
    public List<int> Days { get; set; } = [0, 1, 2, 3, 4, 5, 6];
}

public class NotificationForm : NotificationInput
{
    [Display(Name = "موعد الإرسال")] public DateTime? ScheduledLocal { get; set; }
    [Required, StringLength(100)] public string Key { get; set; } = "";
}

public class CategoryForm
{
    public int Id { get; set; }
    [Display(Name = "المفتاح"), Required, RegularExpression("[a-z][a-z0-9_]{1,39}", ErrorMessage = "حروف إنجليزية صغيرة وأرقام وشرطة سفلية فقط.")] public string Key { get; set; } = "";
    [Display(Name = "الاسم"), Required, StringLength(80)] public string NameAr { get; set; } = "";
    [Display(Name = "الاسم بالإنجليزية"), StringLength(80)] public string? NameEn { get; set; }
    [Display(Name = "الأيقونة")] public string IconKey { get; set; } = "bell";
    [Display(Name = "الترتيب"), Range(0, 1000)] public int SortOrder { get; set; }
    [Display(Name = "مفعّل")] public bool IsActive { get; set; } = true;
    public byte[]? RowVersion { get; set; }
}

public class ContentForm
{
    public int Id { get; set; }
    [Display(Name = "المفتاح"), Required, RegularExpression("[a-z][a-z0-9_-]{1,59}", ErrorMessage = "حروف إنجليزية صغيرة وأرقام وشرطة فقط.")] public string Key { get; set; } = "";
    [Display(Name = "العنوان"), Required, StringLength(150)] public string TitleAr { get; set; } = "";
    [Display(Name = "النص"), Required, StringLength(20000)] public string BodyAr { get; set; } = "";
    [Display(Name = "النص بالإنجليزية"), StringLength(20000)] public string? BodyEn { get; set; }
    [Display(Name = "منشور")] public bool IsActive { get; set; } = true;
    public byte[]? RowVersion { get; set; }
}

public class RecurrenceForm
{
    [Display(Name = "التكرار الافتراضي بالدقائق"), Range(ScheduleInput.MinInterval, 1440)] public int DefaultIntervalMinutes { get; set; }
    [Display(Name = "الحد الأقصى في اليوم"), Range(1, 48)] public int MaximumDailyNotifications { get; set; }
    [Display(Name = "طريقة الاختيار")] public Domain.SelectionMode SelectionMode { get; set; }
}

public class QuietForm : IValidatableObject
{
    [Display(Name = "من")] public TimeOnly? QuietHoursStart { get; set; }
    [Display(Name = "إلى")] public TimeOnly? QuietHoursEnd { get; set; }
    public IEnumerable<ValidationResult> Validate(ValidationContext _)
    {
        if (QuietHoursStart == null != (QuietHoursEnd == null)) yield return new("حدد البداية والنهاية معاً، أو اتركهما فارغتين لإيقاف ساعات الهدوء.", [nameof(QuietHoursEnd)]);
    }
}

public class AdminForm
{
    public Guid Id { get; set; }
    [Display(Name = "الاسم"), Required, StringLength(100)] public string DisplayName { get; set; } = "";
    [Display(Name = "البريد الإلكتروني"), Required, EmailAddress, StringLength(256)] public string Email { get; set; } = "";
    [Display(Name = "الدور"), Required] public string Role { get; set; } = "";
    [Display(Name = "الحساب مفعّل")] public bool IsActive { get; set; } = true;
    /// <summary>Required for a new account; resets the password of an existing one.</summary>
    [Display(Name = "كلمة المرور"), StringLength(200, MinimumLength = 12), DataType(DataType.Password)] public string? Password { get; set; }
}

public record AdminRow(Guid Id, string Name, string Email, string Role, bool IsActive, bool TwoFactor, DateTime? LastLoginAtUtc);
public record PageInfo(int Page, int Pages, int Total);
