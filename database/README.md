# Database

The server uses **SQL Server**. The app has its own small SQLite files on the phone for offline use; the two are unrelated.

| Path | What it is |
|---|---|
| `migrations/sakeenah-database.sql` | The whole schema with starting data, generated from the EF Core migrations. Safe to run repeatedly |
| `scripts/` | Helper scripts for administrators |
| `seed/sources/` | Sources of the app's bundled content: Quran text and tafsir (Tanzil), adhkar, names, cities. Used by `tools/build_content.py` |

The server's starting data (categories, reminders, default schedule, roles) is in `backend/src/Sakeenah.Infrastructure/Data/Seed.cs` and reaches the script through the migrations. No user account is included.

## Changing the schema

```
cd backend
dotnet tool restore
dotnet ef migrations add <Name> -p src/Sakeenah.Infrastructure -s src/Sakeenah.Api -o Data/Migrations
```

Then run `deployment/smarterasp/publish.ps1`, which writes the script again. Review it before running it in production, and take a backup first.
