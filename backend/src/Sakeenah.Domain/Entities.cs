namespace Sakeenah.Domain;

public abstract class Entity
{
    public int Id { get; set; }
    public DateTime CreatedAtUtc { get; set; }
    public DateTime UpdatedAtUtc { get; set; }
    /// <summary>SQL Server rowversion: detects two administrators editing the same row.</summary>
    public byte[]? RowVersion { get; set; }
}

/// <summary>Content the app synchronises. Every change gets the next global content version.</summary>
public abstract class SyncedEntity : Entity
{
    public long Version { get; set; }
    public bool IsActive { get; set; } = true;
    /// <summary>Soft delete, so devices that were offline still learn about the deletion.</summary>
    public DateTime? DeletedAtUtc { get; set; }
}

/// <summary>One row per published change set; the newest Id is the current content version.</summary>
public class ContentVersion
{
    public long Id { get; set; }
    public DateTime CreatedAtUtc { get; set; }
    public string? CreatedBy { get; set; }
}

public class ReminderCategory : SyncedEntity
{
    public string Key { get; set; } = "";
    public string NameAr { get; set; } = "";
    public string? NameEn { get; set; }
    public string IconKey { get; set; } = "bell";
    public int SortOrder { get; set; }
    public List<ReminderMessage> Messages { get; set; } = [];
    public List<ReminderCampaign> Campaigns { get; set; } = [];
}

public class ReminderMessage : SyncedEntity
{
    public int CategoryId { get; set; }
    public ReminderCategory? Category { get; set; }
    public string TitleAr { get; set; } = "";
    public string BodyAr { get; set; } = "";
    public string? TitleEn { get; set; }
    public string? BodyEn { get; set; }
    public string IconKey { get; set; } = "bell";
    public string SoundKey { get; set; } = "default";
    public int Priority { get; set; }
    public int SortOrder { get; set; }
    /// <summary>Null while the message is a draft.</summary>
    public DateTime? PublishedAtUtc { get; set; }
    public DateTime? StartAtUtc { get; set; }
    public DateTime? ExpireAtUtc { get; set; }

    public bool IsVisibleToApp(DateTime nowUtc) =>
        IsActive && DeletedAtUtc == null && PublishedAtUtc != null && !(ExpireAtUtc <= nowUtc);
}

/// <summary>A period during which the messages of some categories are delivered.</summary>
public class ReminderCampaign : SyncedEntity
{
    public string Name { get; set; } = "";
    public DateTime? StartAtUtc { get; set; }
    public DateTime? EndAtUtc { get; set; }
    /// <summary>Empty means every category.</summary>
    public List<ReminderCategory> Categories { get; set; } = [];
    public List<ReminderSchedule> Schedules { get; set; } = [];
}

public enum ScheduleType { Interval, Daily, SpecificTimes }
public enum SelectionMode { Random, Sequential }

/// <summary>Times are local to each device. Null values inherit <see cref="ReminderSettings"/>.</summary>
public class ReminderSchedule : SyncedEntity
{
    public int CampaignId { get; set; }
    public ReminderCampaign? Campaign { get; set; }
    public ScheduleType ScheduleType { get; set; }
    public int? IntervalMinutes { get; set; }
    public TimeOnly StartTime { get; set; } = new(8, 0);
    public TimeOnly EndTime { get; set; } = new(22, 0);
    /// <summary>Minutes after midnight, used by <see cref="ScheduleType.SpecificTimes"/>.</summary>
    public List<int> SpecificMinutes { get; set; } = [];
    public TimeOnly? QuietHoursStart { get; set; }
    public TimeOnly? QuietHoursEnd { get; set; }
    public int? MaximumDailyNotifications { get; set; }
    /// <summary>Bit 0 is Monday, bit 6 is Sunday.</summary>
    public int DaysOfWeek { get; set; } = 127;
    public SelectionMode? SelectionMode { get; set; }
}

/// <summary>Single row (Id = 1) with the defaults that schedules inherit.</summary>
public class ReminderSettings : SyncedEntity
{
    public int DefaultIntervalMinutes { get; set; } = 180;
    public int MaximumDailyNotifications { get; set; } = 8;
    public SelectionMode SelectionMode { get; set; }
    public TimeOnly? QuietHoursStart { get; set; }
    public TimeOnly? QuietHoursEnd { get; set; }
}

public class ContentItem : SyncedEntity
{
    public string Key { get; set; } = "";
    public string TitleAr { get; set; } = "";
    public string BodyAr { get; set; } = "";
    public string? BodyEn { get; set; }
}

public class MediaAsset : Entity
{
    public string FileName { get; set; } = "";
    public string ContentType { get; set; } = "";
    public int SizeBytes { get; set; }
    public string AltAr { get; set; } = "";
    public MediaData? Data { get; set; }
}

/// <summary>Kept apart so listing images never loads their bytes.</summary>
// shortcut: images live in SQL so both sites can read them, move to object storage when they outgrow the hosting quota
public class MediaData
{
    public int MediaAssetId { get; set; }
    public byte[] Bytes { get; set; } = [];
}

public class ApplicationSetting
{
    public string Key { get; set; } = "";
    public string Value { get; set; } = "";
    public string DescriptionAr { get; set; } = "";
    public DateTime UpdatedAtUtc { get; set; }
}

/// <summary>An anonymous copy of the app. Holds nothing that identifies a person.</summary>
public class DeviceInstallation
{
    public Guid Id { get; set; }
    public string SecretHash { get; set; } = "";
    public string Platform { get; set; } = "";
    public string AppVersion { get; set; } = "";
    public DateTime CreatedAtUtc { get; set; }
    public DateTime? LastSyncAtUtc { get; set; }
    public long ContentVersion { get; set; }
    public DeviceToken? Token { get; set; }
    public DevicePreference? Preference { get; set; }
}

public class DeviceToken
{
    public Guid InstallationId { get; set; }
    public string Token { get; set; } = "";
    public DateTime UpdatedAtUtc { get; set; }
}

public class DevicePreference
{
    public Guid InstallationId { get; set; }
    public string Language { get; set; } = "ar";
    public bool PushEnabled { get; set; }
    public bool GeneralReminders { get; set; } = true;
    public DateTime UpdatedAtUtc { get; set; }
}

public enum QueueStatus { Pending, Sending, Submitted, Failed, Cancelled }

/// <summary>An announcement waiting for, or finished with, submission to the push provider.</summary>
public class NotificationQueueItem
{
    public Guid Id { get; set; }
    /// <summary>The same key can never queue two sends.</summary>
    public string IdempotencyKey { get; set; } = "";
    public string TitleAr { get; set; } = "";
    public string BodyAr { get; set; } = "";
    public string? TitleEn { get; set; }
    public string? BodyEn { get; set; }
    public string Route { get; set; } = "/inbox";
    public int? ImageId { get; set; }
    public MediaAsset? Image { get; set; }
    public DateTime ScheduledAtUtc { get; set; }
    public DateTime NextAttemptAtUtc { get; set; }
    public QueueStatus Status { get; set; }
    public int Attempts { get; set; }
    /// <summary>A dispatcher that crashed loses its claim after this moment.</summary>
    public DateTime? LockedUntilUtc { get; set; }
    public Guid? LockId { get; set; }
    public string? LastError { get; set; }
    public string? CreatedBy { get; set; }
    public DateTime CreatedAtUtc { get; set; }
    public NotificationHistory? History { get; set; }
}

/// <summary>What happened to a queued announcement. Counts are provider submissions, never deliveries.</summary>
public class NotificationHistory : SyncedEntity
{
    public Guid QueueItemId { get; set; }
    public NotificationQueueItem? QueueItem { get; set; }
    public DateTime SentAtUtc { get; set; }
    public int Targeted { get; set; }
    public int Accepted { get; set; }
    public int Rejected { get; set; }
}

public enum SubmissionStatus { Started, Accepted, Rejected, Retry }

public class NotificationDeliveryLog
{
    public long Id { get; set; }
    public Guid QueueItemId { get; set; }
    public Guid InstallationId { get; set; }
    public SubmissionStatus Status { get; set; }
    public string? ProviderMessageId { get; set; }
    public string? ErrorCode { get; set; }
    public DateTime UpdatedAtUtc { get; set; }
}

public class SyncLog
{
    public long Id { get; set; }
    public Guid InstallationId { get; set; }
    public long FromVersion { get; set; }
    public long ToVersion { get; set; }
    public DateTime CreatedAtUtc { get; set; }
}

public class AuditLog
{
    public long Id { get; set; }
    public string? UserName { get; set; }
    public string Action { get; set; } = "";
    public string EntityType { get; set; } = "";
    public string? EntityId { get; set; }
    public string? Details { get; set; }
    public string? IpAddress { get; set; }
    public DateTime CreatedAtUtc { get; set; }
}
