SET QUOTED_IDENTIFIER ON;
GO
IF OBJECT_ID(N'[__EFMigrationsHistory]') IS NULL
BEGIN
    CREATE TABLE [__EFMigrationsHistory] (
        [MigrationId] nvarchar(150) NOT NULL,
        [ProductVersion] nvarchar(32) NOT NULL,
        CONSTRAINT [PK___EFMigrationsHistory] PRIMARY KEY ([MigrationId])
    );
END;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [ApplicationSettings] (
        [Key] nvarchar(60) NOT NULL,
        [Value] nvarchar(1000) NOT NULL,
        [DescriptionAr] nvarchar(300) NOT NULL,
        [UpdatedAtUtc] datetime2(3) NOT NULL,
        CONSTRAINT [PK_ApplicationSettings] PRIMARY KEY ([Key])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [AspNetRoles] (
        [Id] uniqueidentifier NOT NULL,
        [Name] nvarchar(256) NULL,
        [NormalizedName] nvarchar(256) NULL,
        [ConcurrencyStamp] nvarchar(max) NULL,
        CONSTRAINT [PK_AspNetRoles] PRIMARY KEY ([Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [AspNetUsers] (
        [Id] uniqueidentifier NOT NULL,
        [DisplayName] nvarchar(100) NOT NULL,
        [IsActive] bit NOT NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        [LastLoginAtUtc] datetime2(3) NULL,
        [UserName] nvarchar(256) NULL,
        [NormalizedUserName] nvarchar(256) NULL,
        [Email] nvarchar(256) NULL,
        [NormalizedEmail] nvarchar(256) NULL,
        [EmailConfirmed] bit NOT NULL,
        [PasswordHash] nvarchar(max) NULL,
        [SecurityStamp] nvarchar(max) NULL,
        [ConcurrencyStamp] nvarchar(max) NULL,
        [PhoneNumber] nvarchar(max) NULL,
        [PhoneNumberConfirmed] bit NOT NULL,
        [TwoFactorEnabled] bit NOT NULL,
        [LockoutEnd] datetimeoffset NULL,
        [LockoutEnabled] bit NOT NULL,
        [AccessFailedCount] int NOT NULL,
        CONSTRAINT [PK_AspNetUsers] PRIMARY KEY ([Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [AuditLogs] (
        [Id] bigint NOT NULL IDENTITY,
        [UserName] nvarchar(256) NULL,
        [Action] nvarchar(40) NOT NULL,
        [EntityType] nvarchar(60) NOT NULL,
        [EntityId] nvarchar(60) NULL,
        [Details] nvarchar(1000) NULL,
        [IpAddress] nvarchar(45) NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        CONSTRAINT [PK_AuditLogs] PRIMARY KEY ([Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [ContentItems] (
        [Id] int NOT NULL IDENTITY,
        [Key] nvarchar(60) NOT NULL,
        [TitleAr] nvarchar(150) NOT NULL,
        [BodyAr] nvarchar(max) NOT NULL,
        [BodyEn] nvarchar(max) NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        [UpdatedAtUtc] datetime2(3) NOT NULL,
        [RowVersion] rowversion NULL,
        [Version] bigint NOT NULL,
        [IsActive] bit NOT NULL,
        [DeletedAtUtc] datetime2(3) NULL,
        CONSTRAINT [PK_ContentItems] PRIMARY KEY ([Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [ContentVersions] (
        [Id] bigint NOT NULL IDENTITY,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        [CreatedBy] nvarchar(256) NULL,
        CONSTRAINT [PK_ContentVersions] PRIMARY KEY ([Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [DeviceInstallations] (
        [Id] uniqueidentifier NOT NULL,
        [SecretHash] nvarchar(64) NOT NULL,
        [Platform] nvarchar(10) NOT NULL,
        [AppVersion] nvarchar(20) NOT NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        [LastSyncAtUtc] datetime2(3) NULL,
        [ContentVersion] bigint NOT NULL,
        CONSTRAINT [PK_DeviceInstallations] PRIMARY KEY ([Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [MediaAssets] (
        [Id] int NOT NULL IDENTITY,
        [FileName] nvarchar(150) NOT NULL,
        [ContentType] nvarchar(40) NOT NULL,
        [SizeBytes] int NOT NULL,
        [AltAr] nvarchar(200) NOT NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        [UpdatedAtUtc] datetime2(3) NOT NULL,
        [RowVersion] rowversion NULL,
        CONSTRAINT [PK_MediaAssets] PRIMARY KEY ([Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [ReminderCampaigns] (
        [Id] int NOT NULL IDENTITY,
        [Name] nvarchar(120) NOT NULL,
        [StartAtUtc] datetime2(3) NULL,
        [EndAtUtc] datetime2(3) NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        [UpdatedAtUtc] datetime2(3) NOT NULL,
        [RowVersion] rowversion NULL,
        [Version] bigint NOT NULL,
        [IsActive] bit NOT NULL,
        [DeletedAtUtc] datetime2(3) NULL,
        CONSTRAINT [PK_ReminderCampaigns] PRIMARY KEY ([Id]),
        CONSTRAINT [CK_ReminderCampaigns_Dates] CHECK ([EndAtUtc] IS NULL OR [StartAtUtc] IS NULL OR [EndAtUtc] > [StartAtUtc])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [ReminderCategories] (
        [Id] int NOT NULL IDENTITY,
        [Key] nvarchar(40) NOT NULL,
        [NameAr] nvarchar(80) NOT NULL,
        [NameEn] nvarchar(80) NULL,
        [IconKey] nvarchar(30) NOT NULL,
        [SortOrder] int NOT NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        [UpdatedAtUtc] datetime2(3) NOT NULL,
        [RowVersion] rowversion NULL,
        [Version] bigint NOT NULL,
        [IsActive] bit NOT NULL,
        [DeletedAtUtc] datetime2(3) NULL,
        CONSTRAINT [PK_ReminderCategories] PRIMARY KEY ([Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [ReminderSettings] (
        [Id] int NOT NULL IDENTITY,
        [DefaultIntervalMinutes] int NOT NULL,
        [MaximumDailyNotifications] int NOT NULL,
        [SelectionMode] nvarchar(20) NOT NULL,
        [QuietHoursStart] time NULL,
        [QuietHoursEnd] time NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        [UpdatedAtUtc] datetime2(3) NOT NULL,
        [RowVersion] rowversion NULL,
        [Version] bigint NOT NULL,
        [IsActive] bit NOT NULL,
        [DeletedAtUtc] datetime2(3) NULL,
        CONSTRAINT [PK_ReminderSettings] PRIMARY KEY ([Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [AspNetRoleClaims] (
        [Id] int NOT NULL IDENTITY,
        [RoleId] uniqueidentifier NOT NULL,
        [ClaimType] nvarchar(max) NULL,
        [ClaimValue] nvarchar(max) NULL,
        CONSTRAINT [PK_AspNetRoleClaims] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_AspNetRoleClaims_AspNetRoles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [AspNetRoles] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [AspNetUserClaims] (
        [Id] int NOT NULL IDENTITY,
        [UserId] uniqueidentifier NOT NULL,
        [ClaimType] nvarchar(max) NULL,
        [ClaimValue] nvarchar(max) NULL,
        CONSTRAINT [PK_AspNetUserClaims] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_AspNetUserClaims_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [AspNetUserLogins] (
        [LoginProvider] nvarchar(450) NOT NULL,
        [ProviderKey] nvarchar(450) NOT NULL,
        [ProviderDisplayName] nvarchar(max) NULL,
        [UserId] uniqueidentifier NOT NULL,
        CONSTRAINT [PK_AspNetUserLogins] PRIMARY KEY ([LoginProvider], [ProviderKey]),
        CONSTRAINT [FK_AspNetUserLogins_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [AspNetUserRoles] (
        [UserId] uniqueidentifier NOT NULL,
        [RoleId] uniqueidentifier NOT NULL,
        CONSTRAINT [PK_AspNetUserRoles] PRIMARY KEY ([UserId], [RoleId]),
        CONSTRAINT [FK_AspNetUserRoles_AspNetRoles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [AspNetRoles] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_AspNetUserRoles_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [AspNetUserTokens] (
        [UserId] uniqueidentifier NOT NULL,
        [LoginProvider] nvarchar(450) NOT NULL,
        [Name] nvarchar(450) NOT NULL,
        [Value] nvarchar(max) NULL,
        CONSTRAINT [PK_AspNetUserTokens] PRIMARY KEY ([UserId], [LoginProvider], [Name]),
        CONSTRAINT [FK_AspNetUserTokens_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [DevicePreferences] (
        [InstallationId] uniqueidentifier NOT NULL,
        [Language] nvarchar(5) NOT NULL,
        [PushEnabled] bit NOT NULL,
        [GeneralReminders] bit NOT NULL,
        [UpdatedAtUtc] datetime2(3) NOT NULL,
        CONSTRAINT [PK_DevicePreferences] PRIMARY KEY ([InstallationId]),
        CONSTRAINT [FK_DevicePreferences_DeviceInstallations_InstallationId] FOREIGN KEY ([InstallationId]) REFERENCES [DeviceInstallations] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [DeviceTokens] (
        [InstallationId] uniqueidentifier NOT NULL,
        [Token] nvarchar(512) NOT NULL,
        [UpdatedAtUtc] datetime2(3) NOT NULL,
        CONSTRAINT [PK_DeviceTokens] PRIMARY KEY ([InstallationId]),
        CONSTRAINT [FK_DeviceTokens_DeviceInstallations_InstallationId] FOREIGN KEY ([InstallationId]) REFERENCES [DeviceInstallations] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [SyncLogs] (
        [Id] bigint NOT NULL IDENTITY,
        [InstallationId] uniqueidentifier NOT NULL,
        [FromVersion] bigint NOT NULL,
        [ToVersion] bigint NOT NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        CONSTRAINT [PK_SyncLogs] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_SyncLogs_DeviceInstallations_InstallationId] FOREIGN KEY ([InstallationId]) REFERENCES [DeviceInstallations] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [MediaData] (
        [MediaAssetId] int NOT NULL,
        [Bytes] varbinary(max) NOT NULL,
        CONSTRAINT [PK_MediaData] PRIMARY KEY ([MediaAssetId]),
        CONSTRAINT [FK_MediaData_MediaAssets_MediaAssetId] FOREIGN KEY ([MediaAssetId]) REFERENCES [MediaAssets] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [NotificationQueue] (
        [Id] uniqueidentifier NOT NULL,
        [IdempotencyKey] nvarchar(100) NOT NULL,
        [TitleAr] nvarchar(120) NOT NULL,
        [BodyAr] nvarchar(500) NOT NULL,
        [TitleEn] nvarchar(120) NULL,
        [BodyEn] nvarchar(500) NULL,
        [Route] nvarchar(100) NOT NULL,
        [ImageId] int NULL,
        [ScheduledAtUtc] datetime2(3) NOT NULL,
        [NextAttemptAtUtc] datetime2(3) NOT NULL,
        [Status] nvarchar(20) NOT NULL,
        [Attempts] int NOT NULL,
        [LockedUntilUtc] datetime2(3) NULL,
        [LockId] uniqueidentifier NULL,
        [LastError] nvarchar(500) NULL,
        [CreatedBy] nvarchar(256) NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        CONSTRAINT [PK_NotificationQueue] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_NotificationQueue_MediaAssets_ImageId] FOREIGN KEY ([ImageId]) REFERENCES [MediaAssets] ([Id]) ON DELETE SET NULL
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [ReminderSchedules] (
        [Id] int NOT NULL IDENTITY,
        [CampaignId] int NOT NULL,
        [ScheduleType] nvarchar(20) NOT NULL,
        [IntervalMinutes] int NULL,
        [StartTime] time NOT NULL,
        [EndTime] time NOT NULL,
        [SpecificMinutes] nvarchar(max) NOT NULL,
        [QuietHoursStart] time NULL,
        [QuietHoursEnd] time NULL,
        [MaximumDailyNotifications] int NULL,
        [DaysOfWeek] int NOT NULL,
        [SelectionMode] nvarchar(20) NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        [UpdatedAtUtc] datetime2(3) NOT NULL,
        [RowVersion] rowversion NULL,
        [Version] bigint NOT NULL,
        [IsEnabled] bit NOT NULL,
        [DeletedAtUtc] datetime2(3) NULL,
        CONSTRAINT [PK_ReminderSchedules] PRIMARY KEY ([Id]),
        CONSTRAINT [CK_ReminderSchedules_Days] CHECK ([DaysOfWeek] BETWEEN 1 AND 127),
        CONSTRAINT [CK_ReminderSchedules_Interval] CHECK ([IntervalMinutes] IS NULL OR [IntervalMinutes] BETWEEN 15 AND 1440),
        CONSTRAINT [FK_ReminderSchedules_ReminderCampaigns_CampaignId] FOREIGN KEY ([CampaignId]) REFERENCES [ReminderCampaigns] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [ReminderCampaignCategories] (
        [CampaignsId] int NOT NULL,
        [CategoriesId] int NOT NULL,
        CONSTRAINT [PK_ReminderCampaignCategories] PRIMARY KEY ([CampaignsId], [CategoriesId]),
        CONSTRAINT [FK_ReminderCampaignCategories_ReminderCampaigns_CampaignsId] FOREIGN KEY ([CampaignsId]) REFERENCES [ReminderCampaigns] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_ReminderCampaignCategories_ReminderCategories_CategoriesId] FOREIGN KEY ([CategoriesId]) REFERENCES [ReminderCategories] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [ReminderMessages] (
        [Id] int NOT NULL IDENTITY,
        [CategoryId] int NOT NULL,
        [TitleAr] nvarchar(120) NOT NULL,
        [BodyAr] nvarchar(500) NOT NULL,
        [TitleEn] nvarchar(120) NULL,
        [BodyEn] nvarchar(500) NULL,
        [IconKey] nvarchar(30) NOT NULL,
        [SoundKey] nvarchar(30) NOT NULL,
        [Priority] int NOT NULL,
        [SortOrder] int NOT NULL,
        [PublishedAtUtc] datetime2(3) NULL,
        [StartAtUtc] datetime2(3) NULL,
        [ExpireAtUtc] datetime2(3) NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        [UpdatedAtUtc] datetime2(3) NOT NULL,
        [RowVersion] rowversion NULL,
        [Version] bigint NOT NULL,
        [IsActive] bit NOT NULL,
        [DeletedAtUtc] datetime2(3) NULL,
        CONSTRAINT [PK_ReminderMessages] PRIMARY KEY ([Id]),
        CONSTRAINT [CK_ReminderMessages_Dates] CHECK ([ExpireAtUtc] IS NULL OR [StartAtUtc] IS NULL OR [ExpireAtUtc] > [StartAtUtc]),
        CONSTRAINT [FK_ReminderMessages_ReminderCategories_CategoryId] FOREIGN KEY ([CategoryId]) REFERENCES [ReminderCategories] ([Id]) ON DELETE NO ACTION
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [NotificationDeliveryLogs] (
        [Id] bigint NOT NULL IDENTITY,
        [QueueItemId] uniqueidentifier NOT NULL,
        [InstallationId] uniqueidentifier NOT NULL,
        [Status] nvarchar(20) NOT NULL,
        [ProviderMessageId] nvarchar(200) NULL,
        [ErrorCode] nvarchar(200) NULL,
        [UpdatedAtUtc] datetime2(3) NOT NULL,
        CONSTRAINT [PK_NotificationDeliveryLogs] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_NotificationDeliveryLogs_DeviceInstallations_InstallationId] FOREIGN KEY ([InstallationId]) REFERENCES [DeviceInstallations] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_NotificationDeliveryLogs_NotificationQueue_QueueItemId] FOREIGN KEY ([QueueItemId]) REFERENCES [NotificationQueue] ([Id]) ON DELETE NO ACTION
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE TABLE [NotificationHistory] (
        [Id] int NOT NULL IDENTITY,
        [QueueItemId] uniqueidentifier NOT NULL,
        [SentAtUtc] datetime2(3) NOT NULL,
        [Targeted] int NOT NULL,
        [Accepted] int NOT NULL,
        [Rejected] int NOT NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL,
        [UpdatedAtUtc] datetime2(3) NOT NULL,
        [RowVersion] rowversion NULL,
        [Version] bigint NOT NULL,
        [IsActive] bit NOT NULL,
        [DeletedAtUtc] datetime2(3) NULL,
        CONSTRAINT [PK_NotificationHistory] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_NotificationHistory_NotificationQueue_QueueItemId] FOREIGN KEY ([QueueItemId]) REFERENCES [NotificationQueue] ([Id]) ON DELETE NO ACTION
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Key', N'DescriptionAr', N'UpdatedAtUtc', N'Value') AND [object_id] = OBJECT_ID(N'[ApplicationSettings]'))
        SET IDENTITY_INSERT [ApplicationSettings] ON;
    EXEC(N'INSERT INTO [ApplicationSettings] ([Key], [DescriptionAr], [UpdatedAtUtc], [Value])
    VALUES (N''LatestAppVersion'', N''أحدث إصدار منشور في المتاجر'', ''2026-12-01T00:00:00.000Z'', N''1.0.0''),
    (N''MinimumAppVersion'', N''أقل إصدار مدعوم من التطبيق'', ''2026-12-01T00:00:00.000Z'', N''1.0.0''),
    (N''PublicApiBaseUrl'', N''عنوان الـ API العام https://… ويلزم لإرفاق الصور بالإشعارات'', ''2026-12-01T00:00:00.000Z'', N''''),
    (N''SupportEmail'', N''بريد الدعم الذي يظهر للمستخدمين (اختياري)'', ''2026-12-01T00:00:00.000Z'', N'''')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Key', N'DescriptionAr', N'UpdatedAtUtc', N'Value') AND [object_id] = OBJECT_ID(N'[ApplicationSettings]'))
        SET IDENTITY_INSERT [ApplicationSettings] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'ConcurrencyStamp', N'Name', N'NormalizedName') AND [object_id] = OBJECT_ID(N'[AspNetRoles]'))
        SET IDENTITY_INSERT [AspNetRoles] ON;
    EXEC(N'INSERT INTO [AspNetRoles] ([Id], [ConcurrencyStamp], [Name], [NormalizedName])
    VALUES (''5a4ee4a0-0000-4000-8000-000000000001'', N''seed-1'', N''SuperAdmin'', N''SUPERADMIN''),
    (''5a4ee4a0-0000-4000-8000-000000000002'', N''seed-2'', N''Admin'', N''ADMIN''),
    (''5a4ee4a0-0000-4000-8000-000000000003'', N''seed-3'', N''ContentManager'', N''CONTENTMANAGER'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'ConcurrencyStamp', N'Name', N'NormalizedName') AND [object_id] = OBJECT_ID(N'[AspNetRoles]'))
        SET IDENTITY_INSERT [AspNetRoles] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'CreatedAtUtc', N'CreatedBy') AND [object_id] = OBJECT_ID(N'[ContentVersions]'))
        SET IDENTITY_INSERT [ContentVersions] ON;
    EXEC(N'INSERT INTO [ContentVersions] ([Id], [CreatedAtUtc], [CreatedBy])
    VALUES (CAST(1 AS bigint), ''2026-12-01T00:00:00.000Z'', N''seed'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'CreatedAtUtc', N'CreatedBy') AND [object_id] = OBJECT_ID(N'[ContentVersions]'))
        SET IDENTITY_INSERT [ContentVersions] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'CreatedAtUtc', N'DeletedAtUtc', N'EndAtUtc', N'IsActive', N'Name', N'StartAtUtc', N'UpdatedAtUtc', N'Version') AND [object_id] = OBJECT_ID(N'[ReminderCampaigns]'))
        SET IDENTITY_INSERT [ReminderCampaigns] ON;
    EXEC(N'INSERT INTO [ReminderCampaigns] ([Id], [CreatedAtUtc], [DeletedAtUtc], [EndAtUtc], [IsActive], [Name], [StartAtUtc], [UpdatedAtUtc], [Version])
    VALUES (1, ''2026-12-01T00:00:00.000Z'', NULL, NULL, CAST(1 AS bit), N''التذكيرات اليومية'', NULL, ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint))');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'CreatedAtUtc', N'DeletedAtUtc', N'EndAtUtc', N'IsActive', N'Name', N'StartAtUtc', N'UpdatedAtUtc', N'Version') AND [object_id] = OBJECT_ID(N'[ReminderCampaigns]'))
        SET IDENTITY_INSERT [ReminderCampaigns] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'CreatedAtUtc', N'DeletedAtUtc', N'IconKey', N'IsActive', N'Key', N'NameAr', N'NameEn', N'SortOrder', N'UpdatedAtUtc', N'Version') AND [object_id] = OBJECT_ID(N'[ReminderCategories]'))
        SET IDENTITY_INSERT [ReminderCategories] ON;
    EXEC(N'INSERT INTO [ReminderCategories] ([Id], [CreatedAtUtc], [DeletedAtUtc], [IconKey], [IsActive], [Key], [NameAr], [NameEn], [SortOrder], [UpdatedAtUtc], [Version])
    VALUES (1, ''2026-12-01T00:00:00.000Z'', NULL, N''tasbih'', CAST(1 AS bit), N''dhikr'', N''ذكر الله'', N''Remembrance'', 1, ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (2, ''2026-12-01T00:00:00.000Z'', NULL, N''repeat'', CAST(1 AS bit), N''istighfar'', N''الاستغفار'', N''Seeking forgiveness'', 2, ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (3, ''2026-12-01T00:00:00.000Z'', NULL, N''star'', CAST(1 AS bit), N''salawat'', N''الصلاة على النبي'', N''Blessings on the Prophet'', 3, ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (4, ''2026-12-01T00:00:00.000Z'', NULL, N''quran'', CAST(1 AS bit), N''quran'', N''القرآن الكريم'', N''Quran'', 4, ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (5, ''2026-12-01T00:00:00.000Z'', NULL, N''moon'', CAST(1 AS bit), N''dua'', N''الدعاء'', N''Supplication'', 5, ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (6, ''2026-12-01T00:00:00.000Z'', NULL, N''mosque'', CAST(1 AS bit), N''prayer'', N''الصلاة'', N''Prayer'', 6, ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (7, ''2026-12-01T00:00:00.000Z'', NULL, N''sunrise'', CAST(1 AS bit), N''daily_adhkar'', N''الأذكار اليومية'', N''Daily adhkar'', 7, ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (8, ''2026-12-01T00:00:00.000Z'', NULL, N''bell'', CAST(1 AS bit), N''general'', N''تذكيرات عامة'', N''General'', 8, ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint))');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'CreatedAtUtc', N'DeletedAtUtc', N'IconKey', N'IsActive', N'Key', N'NameAr', N'NameEn', N'SortOrder', N'UpdatedAtUtc', N'Version') AND [object_id] = OBJECT_ID(N'[ReminderCategories]'))
        SET IDENTITY_INSERT [ReminderCategories] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'CreatedAtUtc', N'DefaultIntervalMinutes', N'DeletedAtUtc', N'IsActive', N'MaximumDailyNotifications', N'QuietHoursEnd', N'QuietHoursStart', N'SelectionMode', N'UpdatedAtUtc', N'Version') AND [object_id] = OBJECT_ID(N'[ReminderSettings]'))
        SET IDENTITY_INSERT [ReminderSettings] ON;
    EXEC(N'INSERT INTO [ReminderSettings] ([Id], [CreatedAtUtc], [DefaultIntervalMinutes], [DeletedAtUtc], [IsActive], [MaximumDailyNotifications], [QuietHoursEnd], [QuietHoursStart], [SelectionMode], [UpdatedAtUtc], [Version])
    VALUES (1, ''2026-12-01T00:00:00.000Z'', 180, NULL, CAST(1 AS bit), 8, ''08:00:00'', ''22:00:00'', N''Random'', ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint))');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'CreatedAtUtc', N'DefaultIntervalMinutes', N'DeletedAtUtc', N'IsActive', N'MaximumDailyNotifications', N'QuietHoursEnd', N'QuietHoursStart', N'SelectionMode', N'UpdatedAtUtc', N'Version') AND [object_id] = OBJECT_ID(N'[ReminderSettings]'))
        SET IDENTITY_INSERT [ReminderSettings] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'ClaimType', N'ClaimValue', N'RoleId') AND [object_id] = OBJECT_ID(N'[AspNetRoleClaims]'))
        SET IDENTITY_INSERT [AspNetRoleClaims] ON;
    EXEC(N'INSERT INTO [AspNetRoleClaims] ([Id], [ClaimType], [ClaimValue], [RoleId])
    VALUES (1, N''perm'', N''reminders'', ''5a4ee4a0-0000-4000-8000-000000000002''),
    (2, N''perm'', N''schedules'', ''5a4ee4a0-0000-4000-8000-000000000002''),
    (3, N''perm'', N''notifications'', ''5a4ee4a0-0000-4000-8000-000000000002''),
    (4, N''perm'', N''content'', ''5a4ee4a0-0000-4000-8000-000000000002''),
    (5, N''perm'', N''devices'', ''5a4ee4a0-0000-4000-8000-000000000002''),
    (6, N''perm'', N''logs'', ''5a4ee4a0-0000-4000-8000-000000000002''),
    (7, N''perm'', N''settings'', ''5a4ee4a0-0000-4000-8000-000000000002''),
    (8, N''perm'', N''reminders'', ''5a4ee4a0-0000-4000-8000-000000000003''),
    (9, N''perm'', N''content'', ''5a4ee4a0-0000-4000-8000-000000000003'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'ClaimType', N'ClaimValue', N'RoleId') AND [object_id] = OBJECT_ID(N'[AspNetRoleClaims]'))
        SET IDENTITY_INSERT [AspNetRoleClaims] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'BodyAr', N'BodyEn', N'CategoryId', N'CreatedAtUtc', N'DeletedAtUtc', N'ExpireAtUtc', N'IconKey', N'IsActive', N'Priority', N'PublishedAtUtc', N'SortOrder', N'SoundKey', N'StartAtUtc', N'TitleAr', N'TitleEn', N'UpdatedAtUtc', N'Version') AND [object_id] = OBJECT_ID(N'[ReminderMessages]'))
        SET IDENTITY_INSERT [ReminderMessages] ON;
    EXEC(N'INSERT INTO [ReminderMessages] ([Id], [BodyAr], [BodyEn], [CategoryId], [CreatedAtUtc], [DeletedAtUtc], [ExpireAtUtc], [IconKey], [IsActive], [Priority], [PublishedAtUtc], [SortOrder], [SoundKey], [StartAtUtc], [TitleAr], [TitleEn], [UpdatedAtUtc], [Version])
    VALUES (1, N''سبحان الله وبحمده، سبحان الله العظيم.'', N''Glory and praise be to Allah; glory be to Allah, the Most Great.'', 1, ''2026-12-01T00:00:00.000Z'', NULL, NULL, N''tasbih'', CAST(1 AS bit), 0, ''2026-12-01T00:00:00.000Z'', 1, N''default'', NULL, N''سكينة | ذكر الله'', N''Sakeenah | Remembrance'', ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (2, N''صلِّ على النبي ﷺ.'', N''Send blessings upon the Prophet ﷺ.'', 3, ''2026-12-01T00:00:00.000Z'', NULL, NULL, N''star'', CAST(1 AS bit), 0, ''2026-12-01T00:00:00.000Z'', 2, N''default'', NULL, N''سكينة | الصلاة على النبي'', N''Sakeenah | Salawat'', ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (3, N''لا تنسَ قراءة وردك اليومي من القرآن.'', N''Remember your daily portion of the Quran.'', 4, ''2026-12-01T00:00:00.000Z'', NULL, NULL, N''quran'', CAST(1 AS bit), 0, ''2026-12-01T00:00:00.000Z'', 3, N''default'', NULL, N''سكينة | القرآن الكريم'', N''Sakeenah | Quran'', ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (4, N''أستغفر الله العظيم وأتوب إليه.'', N''I seek forgiveness from Allah the Almighty and repent to Him.'', 2, ''2026-12-01T00:00:00.000Z'', NULL, NULL, N''repeat'', CAST(1 AS bit), 0, ''2026-12-01T00:00:00.000Z'', 4, N''default'', NULL, N''سكينة | الاستغفار'', N''Sakeenah | Istighfar'', ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (5, N''لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير.'', N''There is no god but Allah alone, without partner. His is the dominion and the praise, and He has power over all things.'', 1, ''2026-12-01T00:00:00.000Z'', NULL, NULL, N''tasbih'', CAST(1 AS bit), 0, ''2026-12-01T00:00:00.000Z'', 5, N''default'', NULL, N''سكينة | ذكر الله'', N''Sakeenah | Remembrance'', ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (6, N''لا حول ولا قوة إلا بالله.'', N''There is no might nor power except with Allah.'', 1, ''2026-12-01T00:00:00.000Z'', NULL, NULL, N''tasbih'', CAST(1 AS bit), 0, ''2026-12-01T00:00:00.000Z'', 6, N''default'', NULL, N''سكينة | ذكر الله'', N''Sakeenah | Remembrance'', ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (7, N''اجعل لك نصيباً من قيام الليل.'', N''Keep a share of the night for prayer.'', 6, ''2026-12-01T00:00:00.000Z'', NULL, NULL, N''mosque'', CAST(1 AS bit), 0, ''2026-12-01T00:00:00.000Z'', 7, N''default'', NULL, N''سكينة | قيام الليل'', N''Sakeenah | Night prayer'', ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint)),
    (8, N''خصّص لحظة الآن للدعاء لنفسك ولوالديك وللمسلمين.'', N''Take a moment to pray for yourself, your parents and all Muslims.'', 5, ''2026-12-01T00:00:00.000Z'', NULL, NULL, N''moon'', CAST(1 AS bit), 0, ''2026-12-01T00:00:00.000Z'', 8, N''default'', NULL, N''سكينة | الدعاء'', N''Sakeenah | Supplication'', ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint))');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'BodyAr', N'BodyEn', N'CategoryId', N'CreatedAtUtc', N'DeletedAtUtc', N'ExpireAtUtc', N'IconKey', N'IsActive', N'Priority', N'PublishedAtUtc', N'SortOrder', N'SoundKey', N'StartAtUtc', N'TitleAr', N'TitleEn', N'UpdatedAtUtc', N'Version') AND [object_id] = OBJECT_ID(N'[ReminderMessages]'))
        SET IDENTITY_INSERT [ReminderMessages] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'CampaignId', N'CreatedAtUtc', N'DaysOfWeek', N'DeletedAtUtc', N'EndTime', N'IntervalMinutes', N'IsEnabled', N'MaximumDailyNotifications', N'QuietHoursEnd', N'QuietHoursStart', N'ScheduleType', N'SelectionMode', N'SpecificMinutes', N'StartTime', N'UpdatedAtUtc', N'Version') AND [object_id] = OBJECT_ID(N'[ReminderSchedules]'))
        SET IDENTITY_INSERT [ReminderSchedules] ON;
    EXEC(N'INSERT INTO [ReminderSchedules] ([Id], [CampaignId], [CreatedAtUtc], [DaysOfWeek], [DeletedAtUtc], [EndTime], [IntervalMinutes], [IsEnabled], [MaximumDailyNotifications], [QuietHoursEnd], [QuietHoursStart], [ScheduleType], [SelectionMode], [SpecificMinutes], [StartTime], [UpdatedAtUtc], [Version])
    VALUES (1, 1, ''2026-12-01T00:00:00.000Z'', 127, NULL, ''22:00:00'', NULL, CAST(1 AS bit), NULL, NULL, NULL, N''Interval'', NULL, N''[]'', ''08:00:00'', ''2026-12-01T00:00:00.000Z'', CAST(1 AS bigint))');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'CampaignId', N'CreatedAtUtc', N'DaysOfWeek', N'DeletedAtUtc', N'EndTime', N'IntervalMinutes', N'IsEnabled', N'MaximumDailyNotifications', N'QuietHoursEnd', N'QuietHoursStart', N'ScheduleType', N'SelectionMode', N'SpecificMinutes', N'StartTime', N'UpdatedAtUtc', N'Version') AND [object_id] = OBJECT_ID(N'[ReminderSchedules]'))
        SET IDENTITY_INSERT [ReminderSchedules] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_AspNetRoleClaims_RoleId] ON [AspNetRoleClaims] ([RoleId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [RoleNameIndex] ON [AspNetRoles] ([NormalizedName]) WHERE [NormalizedName] IS NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_AspNetUserClaims_UserId] ON [AspNetUserClaims] ([UserId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_AspNetUserLogins_UserId] ON [AspNetUserLogins] ([UserId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_AspNetUserRoles_RoleId] ON [AspNetUserRoles] ([RoleId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [EmailIndex] ON [AspNetUsers] ([NormalizedEmail]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [UserNameIndex] ON [AspNetUsers] ([NormalizedUserName]) WHERE [NormalizedUserName] IS NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_AuditLogs_CreatedAtUtc] ON [AuditLogs] ([CreatedAtUtc]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE UNIQUE INDEX [IX_ContentItems_Key] ON [ContentItems] ([Key]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_ContentItems_Version] ON [ContentItems] ([Version]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_DeviceInstallations_LastSyncAtUtc] ON [DeviceInstallations] ([LastSyncAtUtc]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE UNIQUE INDEX [IX_DeviceTokens_Token] ON [DeviceTokens] ([Token]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_NotificationDeliveryLogs_InstallationId] ON [NotificationDeliveryLogs] ([InstallationId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE UNIQUE INDEX [IX_NotificationDeliveryLogs_QueueItemId_InstallationId] ON [NotificationDeliveryLogs] ([QueueItemId], [InstallationId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE UNIQUE INDEX [IX_NotificationHistory_QueueItemId] ON [NotificationHistory] ([QueueItemId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_NotificationHistory_SentAtUtc] ON [NotificationHistory] ([SentAtUtc]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_NotificationHistory_Version] ON [NotificationHistory] ([Version]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE UNIQUE INDEX [IX_NotificationQueue_IdempotencyKey] ON [NotificationQueue] ([IdempotencyKey]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_NotificationQueue_ImageId] ON [NotificationQueue] ([ImageId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_NotificationQueue_Status_NextAttemptAtUtc] ON [NotificationQueue] ([Status], [NextAttemptAtUtc]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_ReminderCampaignCategories_CategoriesId] ON [ReminderCampaignCategories] ([CategoriesId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_ReminderCampaigns_Version] ON [ReminderCampaigns] ([Version]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE UNIQUE INDEX [IX_ReminderCategories_Key] ON [ReminderCategories] ([Key]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_ReminderCategories_Version] ON [ReminderCategories] ([Version]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_ReminderMessages_CategoryId_SortOrder] ON [ReminderMessages] ([CategoryId], [SortOrder]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_ReminderMessages_Version] ON [ReminderMessages] ([Version]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_ReminderSchedules_CampaignId] ON [ReminderSchedules] ([CampaignId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_ReminderSchedules_Version] ON [ReminderSchedules] ([Version]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_ReminderSettings_Version] ON [ReminderSettings] ([Version]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_SyncLogs_CreatedAtUtc] ON [SyncLogs] ([CreatedAtUtc]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    CREATE INDEX [IX_SyncLogs_InstallationId] ON [SyncLogs] ([InstallationId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261218124207_Initial'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261218124207_Initial', N'10.0.16');
END;

COMMIT;
GO

