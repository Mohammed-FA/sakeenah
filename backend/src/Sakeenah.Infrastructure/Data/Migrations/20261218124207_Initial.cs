using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace Sakeenah.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class Initial : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "ApplicationSettings",
                columns: table => new
                {
                    Key = table.Column<string>(type: "nvarchar(60)", maxLength: 60, nullable: false),
                    Value = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: false),
                    DescriptionAr = table.Column<string>(type: "nvarchar(300)", maxLength: 300, nullable: false),
                    UpdatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ApplicationSettings", x => x.Key);
                });

            migrationBuilder.CreateTable(
                name: "AspNetRoles",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Name = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    NormalizedName = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    ConcurrencyStamp = table.Column<string>(type: "nvarchar(max)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_AspNetRoles", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "AspNetUsers",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    DisplayName = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    LastLoginAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true),
                    UserName = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    NormalizedUserName = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    Email = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    NormalizedEmail = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    EmailConfirmed = table.Column<bool>(type: "bit", nullable: false),
                    PasswordHash = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    SecurityStamp = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    ConcurrencyStamp = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    PhoneNumber = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    PhoneNumberConfirmed = table.Column<bool>(type: "bit", nullable: false),
                    TwoFactorEnabled = table.Column<bool>(type: "bit", nullable: false),
                    LockoutEnd = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    LockoutEnabled = table.Column<bool>(type: "bit", nullable: false),
                    AccessFailedCount = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_AspNetUsers", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "AuditLogs",
                columns: table => new
                {
                    Id = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    UserName = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    Action = table.Column<string>(type: "nvarchar(40)", maxLength: 40, nullable: false),
                    EntityType = table.Column<string>(type: "nvarchar(60)", maxLength: 60, nullable: false),
                    EntityId = table.Column<string>(type: "nvarchar(60)", maxLength: 60, nullable: true),
                    Details = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: true),
                    IpAddress = table.Column<string>(type: "nvarchar(45)", maxLength: 45, nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_AuditLogs", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "ContentItems",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Key = table.Column<string>(type: "nvarchar(60)", maxLength: 60, nullable: false),
                    TitleAr = table.Column<string>(type: "nvarchar(150)", maxLength: 150, nullable: false),
                    BodyAr = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    BodyEn = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    UpdatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: true),
                    Version = table.Column<long>(type: "bigint", nullable: false),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    DeletedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ContentItems", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "ContentVersions",
                columns: table => new
                {
                    Id = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    CreatedBy = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ContentVersions", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "DeviceInstallations",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    SecretHash = table.Column<string>(type: "nvarchar(64)", maxLength: 64, nullable: false),
                    Platform = table.Column<string>(type: "nvarchar(10)", maxLength: 10, nullable: false),
                    AppVersion = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    LastSyncAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true),
                    ContentVersion = table.Column<long>(type: "bigint", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_DeviceInstallations", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "MediaAssets",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    FileName = table.Column<string>(type: "nvarchar(150)", maxLength: 150, nullable: false),
                    ContentType = table.Column<string>(type: "nvarchar(40)", maxLength: 40, nullable: false),
                    SizeBytes = table.Column<int>(type: "int", nullable: false),
                    AltAr = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    UpdatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_MediaAssets", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "ReminderCampaigns",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Name = table.Column<string>(type: "nvarchar(120)", maxLength: 120, nullable: false),
                    StartAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true),
                    EndAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    UpdatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: true),
                    Version = table.Column<long>(type: "bigint", nullable: false),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    DeletedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ReminderCampaigns", x => x.Id);
                    table.CheckConstraint("CK_ReminderCampaigns_Dates", "[EndAtUtc] IS NULL OR [StartAtUtc] IS NULL OR [EndAtUtc] > [StartAtUtc]");
                });

            migrationBuilder.CreateTable(
                name: "ReminderCategories",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Key = table.Column<string>(type: "nvarchar(40)", maxLength: 40, nullable: false),
                    NameAr = table.Column<string>(type: "nvarchar(80)", maxLength: 80, nullable: false),
                    NameEn = table.Column<string>(type: "nvarchar(80)", maxLength: 80, nullable: true),
                    IconKey = table.Column<string>(type: "nvarchar(30)", maxLength: 30, nullable: false),
                    SortOrder = table.Column<int>(type: "int", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    UpdatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: true),
                    Version = table.Column<long>(type: "bigint", nullable: false),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    DeletedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ReminderCategories", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "ReminderSettings",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    DefaultIntervalMinutes = table.Column<int>(type: "int", nullable: false),
                    MaximumDailyNotifications = table.Column<int>(type: "int", nullable: false),
                    SelectionMode = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    QuietHoursStart = table.Column<TimeOnly>(type: "time", nullable: true),
                    QuietHoursEnd = table.Column<TimeOnly>(type: "time", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    UpdatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: true),
                    Version = table.Column<long>(type: "bigint", nullable: false),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    DeletedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ReminderSettings", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "AspNetRoleClaims",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    RoleId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    ClaimType = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    ClaimValue = table.Column<string>(type: "nvarchar(max)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_AspNetRoleClaims", x => x.Id);
                    table.ForeignKey(
                        name: "FK_AspNetRoleClaims_AspNetRoles_RoleId",
                        column: x => x.RoleId,
                        principalTable: "AspNetRoles",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "AspNetUserClaims",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    ClaimType = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    ClaimValue = table.Column<string>(type: "nvarchar(max)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_AspNetUserClaims", x => x.Id);
                    table.ForeignKey(
                        name: "FK_AspNetUserClaims_AspNetUsers_UserId",
                        column: x => x.UserId,
                        principalTable: "AspNetUsers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "AspNetUserLogins",
                columns: table => new
                {
                    LoginProvider = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    ProviderKey = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    ProviderDisplayName = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_AspNetUserLogins", x => new { x.LoginProvider, x.ProviderKey });
                    table.ForeignKey(
                        name: "FK_AspNetUserLogins_AspNetUsers_UserId",
                        column: x => x.UserId,
                        principalTable: "AspNetUsers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "AspNetUserRoles",
                columns: table => new
                {
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    RoleId = table.Column<Guid>(type: "uniqueidentifier", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_AspNetUserRoles", x => new { x.UserId, x.RoleId });
                    table.ForeignKey(
                        name: "FK_AspNetUserRoles_AspNetRoles_RoleId",
                        column: x => x.RoleId,
                        principalTable: "AspNetRoles",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_AspNetUserRoles_AspNetUsers_UserId",
                        column: x => x.UserId,
                        principalTable: "AspNetUsers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "AspNetUserTokens",
                columns: table => new
                {
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    LoginProvider = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    Name = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    Value = table.Column<string>(type: "nvarchar(max)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_AspNetUserTokens", x => new { x.UserId, x.LoginProvider, x.Name });
                    table.ForeignKey(
                        name: "FK_AspNetUserTokens_AspNetUsers_UserId",
                        column: x => x.UserId,
                        principalTable: "AspNetUsers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "DevicePreferences",
                columns: table => new
                {
                    InstallationId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Language = table.Column<string>(type: "nvarchar(5)", maxLength: 5, nullable: false),
                    PushEnabled = table.Column<bool>(type: "bit", nullable: false),
                    GeneralReminders = table.Column<bool>(type: "bit", nullable: false),
                    UpdatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_DevicePreferences", x => x.InstallationId);
                    table.ForeignKey(
                        name: "FK_DevicePreferences_DeviceInstallations_InstallationId",
                        column: x => x.InstallationId,
                        principalTable: "DeviceInstallations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "DeviceTokens",
                columns: table => new
                {
                    InstallationId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Token = table.Column<string>(type: "nvarchar(512)", maxLength: 512, nullable: false),
                    UpdatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_DeviceTokens", x => x.InstallationId);
                    table.ForeignKey(
                        name: "FK_DeviceTokens_DeviceInstallations_InstallationId",
                        column: x => x.InstallationId,
                        principalTable: "DeviceInstallations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "SyncLogs",
                columns: table => new
                {
                    Id = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    InstallationId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    FromVersion = table.Column<long>(type: "bigint", nullable: false),
                    ToVersion = table.Column<long>(type: "bigint", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_SyncLogs", x => x.Id);
                    table.ForeignKey(
                        name: "FK_SyncLogs_DeviceInstallations_InstallationId",
                        column: x => x.InstallationId,
                        principalTable: "DeviceInstallations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "MediaData",
                columns: table => new
                {
                    MediaAssetId = table.Column<int>(type: "int", nullable: false),
                    Bytes = table.Column<byte[]>(type: "varbinary(max)", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_MediaData", x => x.MediaAssetId);
                    table.ForeignKey(
                        name: "FK_MediaData_MediaAssets_MediaAssetId",
                        column: x => x.MediaAssetId,
                        principalTable: "MediaAssets",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "NotificationQueue",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    IdempotencyKey = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false),
                    TitleAr = table.Column<string>(type: "nvarchar(120)", maxLength: 120, nullable: false),
                    BodyAr = table.Column<string>(type: "nvarchar(500)", maxLength: 500, nullable: false),
                    TitleEn = table.Column<string>(type: "nvarchar(120)", maxLength: 120, nullable: true),
                    BodyEn = table.Column<string>(type: "nvarchar(500)", maxLength: 500, nullable: true),
                    Route = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false),
                    ImageId = table.Column<int>(type: "int", nullable: true),
                    ScheduledAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    NextAttemptAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    Status = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    Attempts = table.Column<int>(type: "int", nullable: false),
                    LockedUntilUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true),
                    LockId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    LastError = table.Column<string>(type: "nvarchar(500)", maxLength: 500, nullable: true),
                    CreatedBy = table.Column<string>(type: "nvarchar(256)", maxLength: 256, nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_NotificationQueue", x => x.Id);
                    table.ForeignKey(
                        name: "FK_NotificationQueue_MediaAssets_ImageId",
                        column: x => x.ImageId,
                        principalTable: "MediaAssets",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.SetNull);
                });

            migrationBuilder.CreateTable(
                name: "ReminderSchedules",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    CampaignId = table.Column<int>(type: "int", nullable: false),
                    ScheduleType = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    IntervalMinutes = table.Column<int>(type: "int", nullable: true),
                    StartTime = table.Column<TimeOnly>(type: "time", nullable: false),
                    EndTime = table.Column<TimeOnly>(type: "time", nullable: false),
                    SpecificMinutes = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    QuietHoursStart = table.Column<TimeOnly>(type: "time", nullable: true),
                    QuietHoursEnd = table.Column<TimeOnly>(type: "time", nullable: true),
                    MaximumDailyNotifications = table.Column<int>(type: "int", nullable: true),
                    DaysOfWeek = table.Column<int>(type: "int", nullable: false),
                    SelectionMode = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    UpdatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: true),
                    Version = table.Column<long>(type: "bigint", nullable: false),
                    IsEnabled = table.Column<bool>(type: "bit", nullable: false),
                    DeletedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ReminderSchedules", x => x.Id);
                    table.CheckConstraint("CK_ReminderSchedules_Days", "[DaysOfWeek] BETWEEN 1 AND 127");
                    table.CheckConstraint("CK_ReminderSchedules_Interval", "[IntervalMinutes] IS NULL OR [IntervalMinutes] BETWEEN 15 AND 1440");
                    table.ForeignKey(
                        name: "FK_ReminderSchedules_ReminderCampaigns_CampaignId",
                        column: x => x.CampaignId,
                        principalTable: "ReminderCampaigns",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "ReminderCampaignCategories",
                columns: table => new
                {
                    CampaignsId = table.Column<int>(type: "int", nullable: false),
                    CategoriesId = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ReminderCampaignCategories", x => new { x.CampaignsId, x.CategoriesId });
                    table.ForeignKey(
                        name: "FK_ReminderCampaignCategories_ReminderCampaigns_CampaignsId",
                        column: x => x.CampaignsId,
                        principalTable: "ReminderCampaigns",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_ReminderCampaignCategories_ReminderCategories_CategoriesId",
                        column: x => x.CategoriesId,
                        principalTable: "ReminderCategories",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "ReminderMessages",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    CategoryId = table.Column<int>(type: "int", nullable: false),
                    TitleAr = table.Column<string>(type: "nvarchar(120)", maxLength: 120, nullable: false),
                    BodyAr = table.Column<string>(type: "nvarchar(500)", maxLength: 500, nullable: false),
                    TitleEn = table.Column<string>(type: "nvarchar(120)", maxLength: 120, nullable: true),
                    BodyEn = table.Column<string>(type: "nvarchar(500)", maxLength: 500, nullable: true),
                    IconKey = table.Column<string>(type: "nvarchar(30)", maxLength: 30, nullable: false),
                    SoundKey = table.Column<string>(type: "nvarchar(30)", maxLength: 30, nullable: false),
                    Priority = table.Column<int>(type: "int", nullable: false),
                    SortOrder = table.Column<int>(type: "int", nullable: false),
                    PublishedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true),
                    StartAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true),
                    ExpireAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    UpdatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: true),
                    Version = table.Column<long>(type: "bigint", nullable: false),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    DeletedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ReminderMessages", x => x.Id);
                    table.CheckConstraint("CK_ReminderMessages_Dates", "[ExpireAtUtc] IS NULL OR [StartAtUtc] IS NULL OR [ExpireAtUtc] > [StartAtUtc]");
                    table.ForeignKey(
                        name: "FK_ReminderMessages_ReminderCategories_CategoryId",
                        column: x => x.CategoryId,
                        principalTable: "ReminderCategories",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "NotificationDeliveryLogs",
                columns: table => new
                {
                    Id = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    QueueItemId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    InstallationId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Status = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    ProviderMessageId = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: true),
                    ErrorCode = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: true),
                    UpdatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_NotificationDeliveryLogs", x => x.Id);
                    table.ForeignKey(
                        name: "FK_NotificationDeliveryLogs_DeviceInstallations_InstallationId",
                        column: x => x.InstallationId,
                        principalTable: "DeviceInstallations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_NotificationDeliveryLogs_NotificationQueue_QueueItemId",
                        column: x => x.QueueItemId,
                        principalTable: "NotificationQueue",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "NotificationHistory",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    QueueItemId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    SentAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    Targeted = table.Column<int>(type: "int", nullable: false),
                    Accepted = table.Column<int>(type: "int", nullable: false),
                    Rejected = table.Column<int>(type: "int", nullable: false),
                    CreatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    UpdatedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: false),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: true),
                    Version = table.Column<long>(type: "bigint", nullable: false),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    DeletedAtUtc = table.Column<DateTime>(type: "datetime2(3)", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_NotificationHistory", x => x.Id);
                    table.ForeignKey(
                        name: "FK_NotificationHistory_NotificationQueue_QueueItemId",
                        column: x => x.QueueItemId,
                        principalTable: "NotificationQueue",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.InsertData(
                table: "ApplicationSettings",
                columns: new[] { "Key", "DescriptionAr", "UpdatedAtUtc", "Value" },
                values: new object[,]
                {
                    { "LatestAppVersion", "أحدث إصدار منشور في المتاجر", new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), "1.0.0" },
                    { "MinimumAppVersion", "أقل إصدار مدعوم من التطبيق", new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), "1.0.0" },
                    { "PublicApiBaseUrl", "عنوان الـ API العام https://… ويلزم لإرفاق الصور بالإشعارات", new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), "" },
                    { "SupportEmail", "بريد الدعم الذي يظهر للمستخدمين (اختياري)", new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), "" }
                });

            migrationBuilder.InsertData(
                table: "AspNetRoles",
                columns: new[] { "Id", "ConcurrencyStamp", "Name", "NormalizedName" },
                values: new object[,]
                {
                    { new Guid("5a4ee4a0-0000-4000-8000-000000000001"), "seed-1", "SuperAdmin", "SUPERADMIN" },
                    { new Guid("5a4ee4a0-0000-4000-8000-000000000002"), "seed-2", "Admin", "ADMIN" },
                    { new Guid("5a4ee4a0-0000-4000-8000-000000000003"), "seed-3", "ContentManager", "CONTENTMANAGER" }
                });

            migrationBuilder.InsertData(
                table: "ContentVersions",
                columns: new[] { "Id", "CreatedAtUtc", "CreatedBy" },
                values: new object[] { 1L, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), "seed" });

            migrationBuilder.InsertData(
                table: "ReminderCampaigns",
                columns: new[] { "Id", "CreatedAtUtc", "DeletedAtUtc", "EndAtUtc", "IsActive", "Name", "StartAtUtc", "UpdatedAtUtc", "Version" },
                values: new object[] { 1, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, null, true, "التذكيرات اليومية", null, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L });

            migrationBuilder.InsertData(
                table: "ReminderCategories",
                columns: new[] { "Id", "CreatedAtUtc", "DeletedAtUtc", "IconKey", "IsActive", "Key", "NameAr", "NameEn", "SortOrder", "UpdatedAtUtc", "Version" },
                values: new object[,]
                {
                    { 1, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "tasbih", true, "dhikr", "ذكر الله", "Remembrance", 1, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 2, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "repeat", true, "istighfar", "الاستغفار", "Seeking forgiveness", 2, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 3, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "star", true, "salawat", "الصلاة على النبي", "Blessings on the Prophet", 3, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 4, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "quran", true, "quran", "القرآن الكريم", "Quran", 4, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 5, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "moon", true, "dua", "الدعاء", "Supplication", 5, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 6, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "mosque", true, "prayer", "الصلاة", "Prayer", 6, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 7, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "sunrise", true, "daily_adhkar", "الأذكار اليومية", "Daily adhkar", 7, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 8, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "bell", true, "general", "تذكيرات عامة", "General", 8, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L }
                });

            migrationBuilder.InsertData(
                table: "ReminderSettings",
                columns: new[] { "Id", "CreatedAtUtc", "DefaultIntervalMinutes", "DeletedAtUtc", "IsActive", "MaximumDailyNotifications", "QuietHoursEnd", "QuietHoursStart", "SelectionMode", "UpdatedAtUtc", "Version" },
                values: new object[] { 1, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 180, null, true, 8, new TimeOnly(8, 0, 0), new TimeOnly(22, 0, 0), "Random", new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L });

            migrationBuilder.InsertData(
                table: "AspNetRoleClaims",
                columns: new[] { "Id", "ClaimType", "ClaimValue", "RoleId" },
                values: new object[,]
                {
                    { 1, "perm", "reminders", new Guid("5a4ee4a0-0000-4000-8000-000000000002") },
                    { 2, "perm", "schedules", new Guid("5a4ee4a0-0000-4000-8000-000000000002") },
                    { 3, "perm", "notifications", new Guid("5a4ee4a0-0000-4000-8000-000000000002") },
                    { 4, "perm", "content", new Guid("5a4ee4a0-0000-4000-8000-000000000002") },
                    { 5, "perm", "devices", new Guid("5a4ee4a0-0000-4000-8000-000000000002") },
                    { 6, "perm", "logs", new Guid("5a4ee4a0-0000-4000-8000-000000000002") },
                    { 7, "perm", "settings", new Guid("5a4ee4a0-0000-4000-8000-000000000002") },
                    { 8, "perm", "reminders", new Guid("5a4ee4a0-0000-4000-8000-000000000003") },
                    { 9, "perm", "content", new Guid("5a4ee4a0-0000-4000-8000-000000000003") }
                });

            migrationBuilder.InsertData(
                table: "ReminderMessages",
                columns: new[] { "Id", "BodyAr", "BodyEn", "CategoryId", "CreatedAtUtc", "DeletedAtUtc", "ExpireAtUtc", "IconKey", "IsActive", "Priority", "PublishedAtUtc", "SortOrder", "SoundKey", "StartAtUtc", "TitleAr", "TitleEn", "UpdatedAtUtc", "Version" },
                values: new object[,]
                {
                    { 1, "سبحان الله وبحمده، سبحان الله العظيم.", "Glory and praise be to Allah; glory be to Allah, the Most Great.", 1, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, null, "tasbih", true, 0, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1, "default", null, "سكينة | ذكر الله", "Sakeenah | Remembrance", new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 2, "صلِّ على النبي ﷺ.", "Send blessings upon the Prophet ﷺ.", 3, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, null, "star", true, 0, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 2, "default", null, "سكينة | الصلاة على النبي", "Sakeenah | Salawat", new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 3, "لا تنسَ قراءة وردك اليومي من القرآن.", "Remember your daily portion of the Quran.", 4, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, null, "quran", true, 0, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 3, "default", null, "سكينة | القرآن الكريم", "Sakeenah | Quran", new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 4, "أستغفر الله العظيم وأتوب إليه.", "I seek forgiveness from Allah the Almighty and repent to Him.", 2, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, null, "repeat", true, 0, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 4, "default", null, "سكينة | الاستغفار", "Sakeenah | Istighfar", new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 5, "لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير.", "There is no god but Allah alone, without partner. His is the dominion and the praise, and He has power over all things.", 1, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, null, "tasbih", true, 0, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 5, "default", null, "سكينة | ذكر الله", "Sakeenah | Remembrance", new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 6, "لا حول ولا قوة إلا بالله.", "There is no might nor power except with Allah.", 1, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, null, "tasbih", true, 0, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 6, "default", null, "سكينة | ذكر الله", "Sakeenah | Remembrance", new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 7, "اجعل لك نصيباً من قيام الليل.", "Keep a share of the night for prayer.", 6, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, null, "mosque", true, 0, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 7, "default", null, "سكينة | قيام الليل", "Sakeenah | Night prayer", new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L },
                    { 8, "خصّص لحظة الآن للدعاء لنفسك ولوالديك وللمسلمين.", "Take a moment to pray for yourself, your parents and all Muslims.", 5, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, null, "moon", true, 0, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 8, "default", null, "سكينة | الدعاء", "Sakeenah | Supplication", new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L }
                });

            migrationBuilder.InsertData(
                table: "ReminderSchedules",
                columns: new[] { "Id", "CampaignId", "CreatedAtUtc", "DaysOfWeek", "DeletedAtUtc", "EndTime", "IntervalMinutes", "IsEnabled", "MaximumDailyNotifications", "QuietHoursEnd", "QuietHoursStart", "ScheduleType", "SelectionMode", "SpecificMinutes", "StartTime", "UpdatedAtUtc", "Version" },
                values: new object[] { 1, 1, new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 127, null, new TimeOnly(22, 0, 0), null, true, null, null, null, "Interval", null, "[]", new TimeOnly(8, 0, 0), new DateTime(2026, 12, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1L });

            migrationBuilder.CreateIndex(
                name: "IX_AspNetRoleClaims_RoleId",
                table: "AspNetRoleClaims",
                column: "RoleId");

            migrationBuilder.CreateIndex(
                name: "RoleNameIndex",
                table: "AspNetRoles",
                column: "NormalizedName",
                unique: true,
                filter: "[NormalizedName] IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_AspNetUserClaims_UserId",
                table: "AspNetUserClaims",
                column: "UserId");

            migrationBuilder.CreateIndex(
                name: "IX_AspNetUserLogins_UserId",
                table: "AspNetUserLogins",
                column: "UserId");

            migrationBuilder.CreateIndex(
                name: "IX_AspNetUserRoles_RoleId",
                table: "AspNetUserRoles",
                column: "RoleId");

            migrationBuilder.CreateIndex(
                name: "EmailIndex",
                table: "AspNetUsers",
                column: "NormalizedEmail");

            migrationBuilder.CreateIndex(
                name: "UserNameIndex",
                table: "AspNetUsers",
                column: "NormalizedUserName",
                unique: true,
                filter: "[NormalizedUserName] IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_AuditLogs_CreatedAtUtc",
                table: "AuditLogs",
                column: "CreatedAtUtc");

            migrationBuilder.CreateIndex(
                name: "IX_ContentItems_Key",
                table: "ContentItems",
                column: "Key",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_ContentItems_Version",
                table: "ContentItems",
                column: "Version");

            migrationBuilder.CreateIndex(
                name: "IX_DeviceInstallations_LastSyncAtUtc",
                table: "DeviceInstallations",
                column: "LastSyncAtUtc");

            migrationBuilder.CreateIndex(
                name: "IX_DeviceTokens_Token",
                table: "DeviceTokens",
                column: "Token",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_NotificationDeliveryLogs_InstallationId",
                table: "NotificationDeliveryLogs",
                column: "InstallationId");

            migrationBuilder.CreateIndex(
                name: "IX_NotificationDeliveryLogs_QueueItemId_InstallationId",
                table: "NotificationDeliveryLogs",
                columns: new[] { "QueueItemId", "InstallationId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_NotificationHistory_QueueItemId",
                table: "NotificationHistory",
                column: "QueueItemId",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_NotificationHistory_SentAtUtc",
                table: "NotificationHistory",
                column: "SentAtUtc");

            migrationBuilder.CreateIndex(
                name: "IX_NotificationHistory_Version",
                table: "NotificationHistory",
                column: "Version");

            migrationBuilder.CreateIndex(
                name: "IX_NotificationQueue_IdempotencyKey",
                table: "NotificationQueue",
                column: "IdempotencyKey",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_NotificationQueue_ImageId",
                table: "NotificationQueue",
                column: "ImageId");

            migrationBuilder.CreateIndex(
                name: "IX_NotificationQueue_Status_NextAttemptAtUtc",
                table: "NotificationQueue",
                columns: new[] { "Status", "NextAttemptAtUtc" });

            migrationBuilder.CreateIndex(
                name: "IX_ReminderCampaignCategories_CategoriesId",
                table: "ReminderCampaignCategories",
                column: "CategoriesId");

            migrationBuilder.CreateIndex(
                name: "IX_ReminderCampaigns_Version",
                table: "ReminderCampaigns",
                column: "Version");

            migrationBuilder.CreateIndex(
                name: "IX_ReminderCategories_Key",
                table: "ReminderCategories",
                column: "Key",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_ReminderCategories_Version",
                table: "ReminderCategories",
                column: "Version");

            migrationBuilder.CreateIndex(
                name: "IX_ReminderMessages_CategoryId_SortOrder",
                table: "ReminderMessages",
                columns: new[] { "CategoryId", "SortOrder" });

            migrationBuilder.CreateIndex(
                name: "IX_ReminderMessages_Version",
                table: "ReminderMessages",
                column: "Version");

            migrationBuilder.CreateIndex(
                name: "IX_ReminderSchedules_CampaignId",
                table: "ReminderSchedules",
                column: "CampaignId");

            migrationBuilder.CreateIndex(
                name: "IX_ReminderSchedules_Version",
                table: "ReminderSchedules",
                column: "Version");

            migrationBuilder.CreateIndex(
                name: "IX_ReminderSettings_Version",
                table: "ReminderSettings",
                column: "Version");

            migrationBuilder.CreateIndex(
                name: "IX_SyncLogs_CreatedAtUtc",
                table: "SyncLogs",
                column: "CreatedAtUtc");

            migrationBuilder.CreateIndex(
                name: "IX_SyncLogs_InstallationId",
                table: "SyncLogs",
                column: "InstallationId");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "ApplicationSettings");

            migrationBuilder.DropTable(
                name: "AspNetRoleClaims");

            migrationBuilder.DropTable(
                name: "AspNetUserClaims");

            migrationBuilder.DropTable(
                name: "AspNetUserLogins");

            migrationBuilder.DropTable(
                name: "AspNetUserRoles");

            migrationBuilder.DropTable(
                name: "AspNetUserTokens");

            migrationBuilder.DropTable(
                name: "AuditLogs");

            migrationBuilder.DropTable(
                name: "ContentItems");

            migrationBuilder.DropTable(
                name: "ContentVersions");

            migrationBuilder.DropTable(
                name: "DevicePreferences");

            migrationBuilder.DropTable(
                name: "DeviceTokens");

            migrationBuilder.DropTable(
                name: "MediaData");

            migrationBuilder.DropTable(
                name: "NotificationDeliveryLogs");

            migrationBuilder.DropTable(
                name: "NotificationHistory");

            migrationBuilder.DropTable(
                name: "ReminderCampaignCategories");

            migrationBuilder.DropTable(
                name: "ReminderMessages");

            migrationBuilder.DropTable(
                name: "ReminderSchedules");

            migrationBuilder.DropTable(
                name: "ReminderSettings");

            migrationBuilder.DropTable(
                name: "SyncLogs");

            migrationBuilder.DropTable(
                name: "AspNetRoles");

            migrationBuilder.DropTable(
                name: "AspNetUsers");

            migrationBuilder.DropTable(
                name: "NotificationQueue");

            migrationBuilder.DropTable(
                name: "ReminderCategories");

            migrationBuilder.DropTable(
                name: "ReminderCampaigns");

            migrationBuilder.DropTable(
                name: "DeviceInstallations");

            migrationBuilder.DropTable(
                name: "MediaAssets");
        }
    }
}
