# Sakeenah (سكينة)

An Arabic-first daily companion for Muslims: prayer times and adhan, the Quran with tafsir, Qibla, adhkar, tasbeeh, reminders and the Hijri calendar. The app works fully offline and without an account. An optional server lets administrators manage general reminders and announcements.

| Folder | What it holds |
|---|---|
| [mobile/](mobile) | Flutter app for Android, iOS and the browser |
| [backend/](backend) | ASP.NET Core (.NET 10): public API, admin dashboard, SQL Server via EF Core |
| [database/](database) | SQL Server deployment script, and the sources of the bundled app content |
| [design/](design) | Design tokens and the asset inventory |
| [helper/](helper) | The original design kit, untouched |
| [deployment/](deployment) | Publish script, example settings, hosting guides |
| [docs/](docs) | Architecture, API, testing, releasing, known limitations |
| [tools/](tools) | Builds the app's content database from its sources |

## Run it locally

You need Flutter 3.47+, the .NET 10 SDK, and SQL Server or LocalDB.

**App** (offline, no server needed):

```
cd mobile
flutter pub get
flutter run
```

**Server:** set the secrets once. They are stored outside the repository.

```
cd backend/src/Sakeenah.Api
dotnet user-secrets set Jwt:Key "<at least 32 random characters>"
dotnet user-secrets set Dispatch:Key "<at least 32 random characters>"
dotnet run --urls http://localhost:5080
```

In Development the database is created and migrated automatically on LocalDB, and Swagger is at `/swagger`.

**Dashboard:** create the first administrator, then start it. It only works over HTTPS, so run `dotnet dev-certs https --trust` once.

```
cd backend/src/Sakeenah.Admin
$env:ASPNETCORE_ENVIRONMENT = "Development"
$env:Bootstrap__SuperAdminEmail = "you@example.com"
$env:Bootstrap__SuperAdminPassword = "<a strong password>"
dotnet run -- --setup
Remove-Item Env:Bootstrap__*
dotnet run --urls https://localhost:5443
```

**App with the local server** (Android emulator reaches your PC at 10.0.2.2, and needs HTTPS or a debug build):

```
flutter run --dart-define=API_BASE_URL=https://<your-server>
```

## Read next

- [Architecture](docs/architecture/README.md)
- [Deploying to SmarterASP.NET](deployment/documentation/smarterasp.md) and [Firebase setup](deployment/documentation/firebase.md)
- [The free iPhone version through Safari](deployment/documentation/iphone-safari.md)
- [Releasing the app for Android and iOS](docs/deployment/mobile-release.md)
- [API reference](docs/api/README.md)
- [Test report](docs/testing/README.md) and [known limitations](docs/known-limitations.md)
- [Asset inventory and licences](design/asset-manifest/README.md)
