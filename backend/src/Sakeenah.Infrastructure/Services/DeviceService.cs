using System.Security.Cryptography;
using System.Text;
using Microsoft.EntityFrameworkCore;
using Sakeenah.Application;
using Sakeenah.Domain;
using Sakeenah.Infrastructure.Data;

namespace Sakeenah.Infrastructure.Services;

public class DeviceService(SakeenahDb db, TimeProvider clock)
{
    private DateTime Now => clock.GetUtcNow().UtcDateTime;

    public async Task<RegisterResult> RegisterAsync(RegisterInput i, CancellationToken ct)
    {
        var secret = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        var d = new DeviceInstallation
        {
            Id = Guid.NewGuid(), SecretHash = Hash(secret), Platform = i.Platform, AppVersion = i.AppVersion, CreatedAtUtc = Now,
            Preference = new() { Language = i.Language, UpdatedAtUtc = Now }
        };
        db.Add(d);
        await db.SaveChangesAsync(ct);
        return new(d.Id.ToString(), secret);
    }

    /// <summary>The secret is 256 random bits, so a plain SHA-256 is enough to store it safely.</summary>
    private static string Hash(string secret) => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(secret)));

    public async Task<bool> AuthenticateAsync(Guid id, string secret, CancellationToken ct)
    {
        var hash = await db.DeviceInstallations.Where(d => d.Id == id).Select(d => d.SecretHash).SingleOrDefaultAsync(ct);
        return hash != null && CryptographicOperations.FixedTimeEquals(Encoding.ASCII.GetBytes(hash), Encoding.ASCII.GetBytes(Hash(secret)));
    }

    public async Task SetTokenAsync(Guid id, string token, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(ct);
        // After a reinstall the same token belongs to the new installation.
        await db.DeviceTokens.Where(t => t.Token == token && t.InstallationId != id).ExecuteDeleteAsync(ct);
        var row = await db.DeviceTokens.FindAsync([id], ct);
        if (row == null) db.Add(row = new() { InstallationId = id });
        (row.Token, row.UpdatedAtUtc) = (token, Now);
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
    }

    public async Task SetPreferencesAsync(Guid id, PreferencesInput i, CancellationToken ct)
    {
        var p = await db.DevicePreferences.SingleAsync(x => x.InstallationId == id, ct);
        (p.Language, p.PushEnabled, p.GeneralReminders, p.UpdatedAtUtc) = (i.Language, i.PushEnabled, i.GeneralReminders, Now);
        await db.SaveChangesAsync(ct);
        // Opting out also forgets the token.
        if (!i.PushEnabled) await db.DeviceTokens.Where(t => t.InstallationId == id).ExecuteDeleteAsync(ct);
    }

    public async Task RecordSyncAsync(Guid id, long version, CancellationToken ct)
    {
        var d = await db.DeviceInstallations.SingleAsync(x => x.Id == id, ct);
        db.Add(new SyncLog { InstallationId = id, FromVersion = d.ContentVersion, ToVersion = version, CreatedAtUtc = Now });
        (d.ContentVersion, d.LastSyncAtUtc) = (version, Now);
        await db.SaveChangesAsync(ct);
    }

    /// <summary>A real delete: preferences, token and logs go with it.</summary>
    public Task DeleteAsync(Guid id, CancellationToken ct) => db.DeviceInstallations.Where(d => d.Id == id).ExecuteDeleteAsync(ct);
}
