# Deploying to SmarterASP.NET

The result is two sites on one SQL Server database: `api.YOUR-DOMAIN` for the app and `admin.YOUR-DOMAIN` for administrators.

Check with your plan first: it needs .NET 10, two sites (or subdomains), one SQL Server database, and SSL for both names. If .NET 10 is missing, add `-SelfContained` in step 1.

## 1. Build the package

On your computer, with the .NET 10 SDK:

```
powershell -ExecutionPolicy Bypass -File deployment\smarterasp\publish.ps1
```

`artifacts\` then holds `sakeenah-api.zip`, `sakeenah-admin.zip` and `sakeenah-database.sql`.

## 2. Create the database

1. In the control panel create a SQL Server database. Note the server, database, user and password.
2. Open it with SQL Server Management Studio (or the panel's web tool) and run `sakeenah-database.sql`.

The script creates the tables and the starting categories, reminders and settings. It skips what already exists, so the same step applies every later update. Take a backup before an update.

## 3. Settings

Make two files from the examples in `deployment/configuration/`, each named `appsettings.Production.json`:

| Setting | Value |
|---|---|
| `ConnectionStrings:Sakeenah` | From step 2 |
| `Jwt:Key`, `Dispatch:Key` (api) | Two different random values of 64 characters, for example from a password manager or `openssl rand -hex 32` |
| `AllowedHosts` | The site's own name |
| `Dashboard:TimeZone` (admin) | The zone administrators type times in |
| `Firebase:CredentialsPath` | See [firebase.md](firebase.md). Leave it empty to run without push |

These files hold secrets. They are in `.gitignore`; keep them off shared drives and chats.

## 4. Upload

1. Unpack each zip into its site's root with the file manager or FTP.
2. Put each `appsettings.Production.json` next to `web.config`.
3. Let the site's process write to `App_Data`. Logs and the sign-in keys live there, so **never delete `App_Data` when updating**.

## 5. HTTPS

Turn on the free SSL certificate for both names in the panel and wait until both open with `https://`. Both sites redirect HTTP and send HSTS; the dashboard refuses to set its cookies without HTTPS. Check `https://api.YOUR-DOMAIN/health`: it must answer `Healthy`.

## 6. The first administrator

There is no default account. Choose one way:

- **From your computer** (the server must accept remote SQL connections):

  ```
  $env:ConnectionStrings__Sakeenah = "<the production connection string>"
  $env:Bootstrap__SuperAdminEmail = "you@example.com"
  $env:Bootstrap__SuperAdminPassword = "<a strong password>"
  dotnet artifacts\admin\Sakeenah.Admin.dll --setup
  ```

- **On the server:** fill in the two `Bootstrap` values in the admin site's `appsettings.Production.json`, restart the site, open it once, then **empty them again**. They are ignored as soon as a SuperAdmin exists.

A password needs 12 characters with upper and lower case, a digit and a symbol. Sign in, then turn on two-step verification under your e-mail address.

## 7. The scheduler

Scheduled and retried announcements need something that calls the API every minute or so:

```
POST https://api.YOUR-DOMAIN/api/v1/dispatch/run
X-Dispatch-Key: <Dispatch:Key>
```

Use the hosting panel's scheduled tasks only if they can send a POST with a header; we could not confirm this for SmarterASP.NET. Otherwise use an external cron service, or Windows Task Scheduler on a computer that stays on:

```
powershell -Command "Invoke-RestMethod -Method Post -Uri https://api.YOUR-DOMAIN/api/v1/dispatch/run -Headers @{'X-Dispatch-Key'='<key>'}"
```

"Send now" does not need the scheduler. Reminders on phones do not either.

## 8. Final settings

In the dashboard under إعدادات النظام set `PublicApiBaseUrl` to `https://api.YOUR-DOMAIN`, so images in announcements work. Build the app with the same address: [mobile-release.md](../../docs/deployment/mobile-release.md).

## Troubleshooting

| What you see | What to do |
|---|---|
| 500.30 or 500.31 | Start-up failed. Set `stdoutLogEnabled="true"` in `web.config`, reload, read `App_Data\logs\stdout*`, switch it off. 500.31 means .NET 10 is missing: publish with `-SelfContained` |
| "Jwt:Key must be a secret…" | The api site's `appsettings.Production.json` is missing or its key is too short |
| 400 "Invalid Hostname" | `AllowedHosts` does not match the address |
| `/health` gives 503 | The database does not answer: check the connection string, and that the script ran |
| Sign-in returns to the sign-in page | The site is open over HTTP, or the proxy does not pass HTTPS on |
| Everybody is signed out after a restart | `App_Data\keys` is not writable or was deleted |
| Endless redirects | SSL ends at a proxy in front of IIS: set the environment variable `ASPNETCORE_FORWARDEDHEADERS_ENABLED=true` |
| Announcements stay "في الانتظار" | The scheduler is not calling, or its key is wrong (401) |
| Announcement failed: Firebase غير مهيأة | See [firebase.md](firebase.md). Load errors are in `App_Data\logs` |
