using System.Data;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.ChangeTracking;
using Microsoft.EntityFrameworkCore.Storage.ValueConversion;
using Sakeenah.Application;
using Sakeenah.Domain;

namespace Sakeenah.Infrastructure.Data;

public class AdminUser : IdentityUser<Guid>
{
    public string DisplayName { get; set; } = "";
    public bool IsActive { get; set; } = true;
    public DateTime CreatedAtUtc { get; set; }
    public DateTime? LastLoginAtUtc { get; set; }
}

public class SakeenahDb(DbContextOptions<SakeenahDb> options, ICurrentUser user, TimeProvider clock)
    : IdentityDbContext<AdminUser, IdentityRole<Guid>, Guid>(options)
{
    public DbSet<ReminderCategory> ReminderCategories => Set<ReminderCategory>();
    public DbSet<ReminderMessage> ReminderMessages => Set<ReminderMessage>();
    public DbSet<ReminderCampaign> ReminderCampaigns => Set<ReminderCampaign>();
    public DbSet<ReminderSchedule> ReminderSchedules => Set<ReminderSchedule>();
    public DbSet<ReminderSettings> ReminderSettings => Set<ReminderSettings>();
    public DbSet<ContentVersion> ContentVersions => Set<ContentVersion>();
    public DbSet<ContentItem> ContentItems => Set<ContentItem>();
    public DbSet<MediaAsset> MediaAssets => Set<MediaAsset>();
    public DbSet<MediaData> MediaData => Set<MediaData>();
    public DbSet<ApplicationSetting> ApplicationSettings => Set<ApplicationSetting>();
    public DbSet<DeviceInstallation> DeviceInstallations => Set<DeviceInstallation>();
    public DbSet<DeviceToken> DeviceTokens => Set<DeviceToken>();
    public DbSet<DevicePreference> DevicePreferences => Set<DevicePreference>();
    public DbSet<NotificationQueueItem> NotificationQueue => Set<NotificationQueueItem>();
    public DbSet<NotificationHistory> NotificationHistory => Set<NotificationHistory>();
    public DbSet<NotificationDeliveryLog> NotificationDeliveryLogs => Set<NotificationDeliveryLog>();
    public DbSet<SyncLog> SyncLogs => Set<SyncLog>();
    public DbSet<AuditLog> AuditLogs => Set<AuditLog>();

    /// <summary>SQL Server returns Unspecified dates; without this they would reach the app without a "Z".</summary>
    private sealed class UtcConverter() : ValueConverter<DateTime, DateTime>(v => v, v => DateTime.SpecifyKind(v, DateTimeKind.Utc));

    protected override void ConfigureConventions(ModelConfigurationBuilder c)
    {
        c.Properties<DateTime>().HaveConversion<UtcConverter>().HaveColumnType("datetime2(3)");
        c.Properties<Enum>().HaveConversion<string>().HaveMaxLength(20);
    }

    protected override void OnModelCreating(ModelBuilder b)
    {
        base.OnModelCreating(b);

        foreach (var t in b.Model.GetEntityTypes().Where(t => typeof(Entity).IsAssignableFrom(t.ClrType)).ToList())
            b.Entity(t.ClrType).Property(nameof(Entity.RowVersion)).IsRowVersion();
        foreach (var t in b.Model.GetEntityTypes().Where(t => typeof(SyncedEntity).IsAssignableFrom(t.ClrType)).ToList())
            b.Entity(t.ClrType).HasIndex(nameof(SyncedEntity.Version));

        b.Entity<AdminUser>().Property(x => x.DisplayName).HasMaxLength(100);
        b.Entity<ReminderCategory>(e =>
        {
            e.HasIndex(x => x.Key).IsUnique();
            e.Property(x => x.Key).HasMaxLength(40);
            e.Property(x => x.NameAr).HasMaxLength(80);
            e.Property(x => x.NameEn).HasMaxLength(80);
            e.Property(x => x.IconKey).HasMaxLength(30);
            e.HasQueryFilter(x => x.DeletedAtUtc == null);
        });
        b.Entity<ReminderMessage>(e =>
        {
            e.Property(x => x.TitleAr).HasMaxLength(120);
            e.Property(x => x.TitleEn).HasMaxLength(120);
            e.Property(x => x.BodyAr).HasMaxLength(500);
            e.Property(x => x.BodyEn).HasMaxLength(500);
            e.Property(x => x.IconKey).HasMaxLength(30);
            e.Property(x => x.SoundKey).HasMaxLength(30);
            e.HasOne(x => x.Category).WithMany(x => x.Messages).HasForeignKey(x => x.CategoryId).OnDelete(DeleteBehavior.Restrict);
            e.HasIndex(x => new { x.CategoryId, x.SortOrder });
            e.HasQueryFilter(x => x.DeletedAtUtc == null);
            e.ToTable(t => t.HasCheckConstraint("CK_ReminderMessages_Dates", "[ExpireAtUtc] IS NULL OR [StartAtUtc] IS NULL OR [ExpireAtUtc] > [StartAtUtc]"));
        });
        b.Entity<ReminderCampaign>(e =>
        {
            e.Property(x => x.Name).HasMaxLength(120);
            e.HasMany(x => x.Categories).WithMany(x => x.Campaigns).UsingEntity("ReminderCampaignCategories");
            e.HasQueryFilter(x => x.DeletedAtUtc == null);
            e.ToTable(t => t.HasCheckConstraint("CK_ReminderCampaigns_Dates", "[EndAtUtc] IS NULL OR [StartAtUtc] IS NULL OR [EndAtUtc] > [StartAtUtc]"));
        });
        b.Entity<ReminderSchedule>(e =>
        {
            e.Property(x => x.IsActive).HasColumnName("IsEnabled");
            e.HasOne(x => x.Campaign).WithMany(x => x.Schedules).HasForeignKey(x => x.CampaignId).OnDelete(DeleteBehavior.Cascade);
            e.HasQueryFilter(x => x.DeletedAtUtc == null);
            e.ToTable(t =>
            {
                t.HasCheckConstraint("CK_ReminderSchedules_Interval", "[IntervalMinutes] IS NULL OR [IntervalMinutes] BETWEEN 15 AND 1440");
                t.HasCheckConstraint("CK_ReminderSchedules_Days", "[DaysOfWeek] BETWEEN 1 AND 127");
            });
        });
        b.Entity<ContentItem>(e =>
        {
            e.HasIndex(x => x.Key).IsUnique();
            e.Property(x => x.Key).HasMaxLength(60);
            e.Property(x => x.TitleAr).HasMaxLength(150);
            e.HasQueryFilter(x => x.DeletedAtUtc == null);
        });
        b.Entity<ContentVersion>().Property(x => x.CreatedBy).HasMaxLength(256);
        b.Entity<MediaAsset>(e =>
        {
            e.Property(x => x.FileName).HasMaxLength(150);
            e.Property(x => x.ContentType).HasMaxLength(40);
            e.Property(x => x.AltAr).HasMaxLength(200);
            e.HasOne(x => x.Data).WithOne().HasForeignKey<MediaData>(x => x.MediaAssetId);
        });
        b.Entity<MediaData>().HasKey(x => x.MediaAssetId);
        b.Entity<ApplicationSetting>(e =>
        {
            e.HasKey(x => x.Key);
            e.Property(x => x.Key).HasMaxLength(60);
            e.Property(x => x.Value).HasMaxLength(1000);
            e.Property(x => x.DescriptionAr).HasMaxLength(300);
        });
        b.Entity<DeviceInstallation>(e =>
        {
            e.Property(x => x.Id).ValueGeneratedNever();
            e.Property(x => x.SecretHash).HasMaxLength(64);
            e.Property(x => x.Platform).HasMaxLength(10);
            e.Property(x => x.AppVersion).HasMaxLength(20);
            e.HasIndex(x => x.LastSyncAtUtc);
            e.HasOne(x => x.Token).WithOne().HasForeignKey<DeviceToken>(x => x.InstallationId);
            e.HasOne(x => x.Preference).WithOne().HasForeignKey<DevicePreference>(x => x.InstallationId);
        });
        b.Entity<DeviceToken>(e =>
        {
            e.HasKey(x => x.InstallationId);
            e.Property(x => x.Token).HasMaxLength(512);
            e.HasIndex(x => x.Token).IsUnique();
        });
        b.Entity<DevicePreference>(e =>
        {
            e.HasKey(x => x.InstallationId);
            e.Property(x => x.Language).HasMaxLength(5);
        });
        b.Entity<NotificationQueueItem>(e =>
        {
            e.ToTable("NotificationQueue");
            e.Property(x => x.Id).ValueGeneratedNever();
            e.Property(x => x.IdempotencyKey).HasMaxLength(100);
            e.HasIndex(x => x.IdempotencyKey).IsUnique();
            e.HasIndex(x => new { x.Status, x.NextAttemptAtUtc });
            e.Property(x => x.TitleAr).HasMaxLength(120);
            e.Property(x => x.TitleEn).HasMaxLength(120);
            e.Property(x => x.BodyAr).HasMaxLength(500);
            e.Property(x => x.BodyEn).HasMaxLength(500);
            e.Property(x => x.Route).HasMaxLength(100);
            e.Property(x => x.LastError).HasMaxLength(500);
            e.Property(x => x.CreatedBy).HasMaxLength(256);
            e.HasOne(x => x.Image).WithMany().HasForeignKey(x => x.ImageId).OnDelete(DeleteBehavior.SetNull);
        });
        b.Entity<NotificationHistory>(e =>
        {
            e.ToTable("NotificationHistory");
            e.HasOne(x => x.QueueItem).WithOne(x => x.History).HasForeignKey<NotificationHistory>(x => x.QueueItemId).OnDelete(DeleteBehavior.Restrict);
            e.HasIndex(x => x.SentAtUtc);
        });
        b.Entity<NotificationDeliveryLog>(e =>
        {
            // One row per device and announcement: this is what makes a second dispatch harmless.
            e.HasIndex(x => new { x.QueueItemId, x.InstallationId }).IsUnique();
            e.Property(x => x.ProviderMessageId).HasMaxLength(200);
            e.Property(x => x.ErrorCode).HasMaxLength(200);
            e.HasOne<NotificationQueueItem>().WithMany().HasForeignKey(x => x.QueueItemId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<DeviceInstallation>().WithMany().HasForeignKey(x => x.InstallationId).OnDelete(DeleteBehavior.Cascade);
        });
        b.Entity<SyncLog>(e =>
        {
            e.HasIndex(x => x.CreatedAtUtc);
            e.HasOne<DeviceInstallation>().WithMany().HasForeignKey(x => x.InstallationId).OnDelete(DeleteBehavior.Cascade);
        });
        b.Entity<AuditLog>(e =>
        {
            e.HasIndex(x => x.CreatedAtUtc);
            e.Property(x => x.UserName).HasMaxLength(256);
            e.Property(x => x.Action).HasMaxLength(40);
            e.Property(x => x.EntityType).HasMaxLength(60);
            e.Property(x => x.EntityId).HasMaxLength(60);
            e.Property(x => x.Details).HasMaxLength(1000);
            e.Property(x => x.IpAddress).HasMaxLength(45);
        });

        Seed.Apply(b);
    }

    public AuditLog Audit(string action, string entityType, string? entityId = null, string? details = null, string? userName = null) =>
        AuditLogs.Add(new()
        {
            Action = action, EntityType = entityType, EntityId = entityId, Details = details is { Length: > 1000 } ? details[..1000] : details,
            UserName = userName ?? user.Name, IpAddress = user.IpAddress, CreatedAtUtc = clock.GetUtcNow().UtcDateTime
        }).Entity;

    // Synchronous saves would skip versioning and auditing.
    public override int SaveChanges(bool acceptAllChangesOnSuccess) => throw new NotSupportedException("Use SaveChangesAsync.");

    /// <summary>
    /// Stamps dates, turns deletes of synchronised content into soft deletes, audits administrator changes, and gives
    /// every changed row the next global content version.
    /// </summary>
    public override async Task<int> SaveChangesAsync(bool acceptAllChangesOnSuccess, CancellationToken ct = default)
    {
        var now = clock.GetUtcNow().UtcDateTime;
        ChangeTracker.DetectChanges();
        // A change of a campaign's categories only touches the join table, so mark the campaign itself.
        foreach (var c in ChangeTracker.Entries<ReminderCampaign>().Where(e => e.State == EntityState.Unchanged && e.Collection(x => x.Categories).IsModified).ToList())
            c.State = EntityState.Modified;

        var changed = ChangeTracker.Entries<Entity>().Where(e => e.State is EntityState.Added or EntityState.Modified or EntityState.Deleted).ToList();
        var added = new List<(EntityEntry<Entity> Entry, AuditLog Log)>();
        foreach (var e in changed)
        {
            var action = e.State.ToString();
            if (e.State == EntityState.Deleted && e.Entity is SyncedEntity soft)
            {
                e.State = EntityState.Modified;
                soft.DeletedAtUtc = now;
            }
            if (e.State == EntityState.Added && e.Entity.CreatedAtUtc == default) e.Entity.CreatedAtUtc = now;
            if (e.State != EntityState.Deleted) e.Entity.UpdatedAtUtc = now;
            if (user.Name == null || e.Entity is NotificationHistory) continue;
            var fields = action == nameof(EntityState.Modified)
                ? string.Join(", ", e.Properties.Where(p => p.IsModified && !Equals(p.OriginalValue, p.CurrentValue) && p.Metadata.Name != nameof(Entity.UpdatedAtUtc)).Select(p => p.Metadata.Name))
                : null;
            var log = Audit(action, e.Metadata.ClrType.Name, e.Entity.Id > 0 ? e.Entity.Id.ToString() : null, fields);
            if (action == nameof(EntityState.Added)) added.Add((e, log));
        }

        var synced = changed.Select(e => e.Entity).OfType<SyncedEntity>().ToList();
        if (synced.Count == 0 && added.Count == 0) return await base.SaveChangesAsync(acceptAllChangesOnSuccess, ct);

        await using var tx = Database.CurrentTransaction == null ? await Database.BeginTransactionAsync(ct) : null;
        if (synced.Count > 0)
        {
            // Writers take turns: otherwise version 6 could become visible before version 5 and a device would miss 5 for good.
            await Database.ExecuteSqlRawAsync(
                "DECLARE @r int; EXEC @r = sp_getapplock @Resource = 'sakeenah-content', @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 15000; IF @r < 0 THROW 51000, 'content lock timeout', 1;", ct);
            var version = await NextVersionAsync(now, ct);
            foreach (var s in synced) s.Version = version;
        }
        var n = await base.SaveChangesAsync(acceptAllChangesOnSuccess, ct);
        if (added.Count > 0)
        {
            foreach (var (entry, log) in added) log.EntityId = entry.Entity.Id.ToString();
            await base.SaveChangesAsync(acceptAllChangesOnSuccess, ct);
        }
        if (tx != null) await tx.CommitAsync(ct);
        return n;
    }

    private async Task<long> NextVersionAsync(DateTime now, CancellationToken ct) =>
        (await Database.SqlQuery<long>($"INSERT INTO ContentVersions (CreatedAtUtc, CreatedBy) OUTPUT INSERTED.Id AS Value VALUES ({now}, {user.Name})").ToListAsync(ct)).Single();

    public async Task<long> CurrentVersionAsync(CancellationToken ct = default) =>
        await ContentVersions.MaxAsync(v => (long?)v.Id, ct) ?? 0;
}
