# Test report

Last run: 18 December 2026, Windows 11, Flutter 3.47.9, .NET 10, SQL Server LocalDB.

## Results

| Check | Result |
|---|---|
| App: unit and content tests (`core_test.dart`) | 27 of 27 passed |
| App: page tests (`app_test.dart`) | 10 of 10 passed |
| App against the running server (`api_contract_test.dart`) | passed |
| App: `flutter analyze` | no errors or warnings, 2 style hints |
| Android APK, debug (arm64) | built |
| Android APK, release (arm64) | built, 31.7 MB, adhan sounds included |
| Browser version in Edge at iPhone size, server switched off | opens, 12 pages, no network request, saved data kept, location followed, tabs swiped, Quran pages saved |
| Browser version: compass with simulated iPhone values | correct direction |
| Browser version: calendar file | 446 alerts created, times match the app; not yet added on an iPhone |
| Server: API, schedules, dispatch, dashboard (`Sakeenah.Tests`) | 38 of 38 passed |
| Deployment script on an empty SQL Server database, run twice | passed |
| Published packages in Production mode on that database | health, first administrator, sign-in, dispatch key: passed |
| Dashboard in Edge at 1280 px, 10 pages | no console errors, no sideways overflow |
| Dashboard in Edge at 390 px, the same pages | no sideways overflow |

## What the tests cover

- **App, logic:** prayer times, Qibla, magnetic declination, Hijri dates, the notification plan, the bundled Quran and adhkar, synchronisation.
- **App, pages:** 46 routes, each on four layouts: a small phone with large text, light Arabic, dark English, and a tablet with no location. Also onboarding without any permission, tasbeeh, swiping between tabs, saving and removing Quran pages, a location that follows the user, and links coming from notifications.
- **Server:** incremental sync, simultaneous edits, sign-in, lockout, two-step verification, permissions, deleting a device, and whether the migrations match the model. For announcements: overlapping runs, repeated requests, retries, a crash mid-send, and missing Firebase credentials.

The server tests use a real SQL Server database, which they create themselves. Only Firebase is replaced by a stand-in.

## Not performed

- **Any run on a phone or emulator.** The APKs were built but not installed. `integration_test/app_flow_test.dart` is written and has not been run.
- **Anything on an iPhone:** the Safari version there, and compiling the native iOS app.
- **A real push message,** and deployment to SmarterASP.NET.
- **Load tests** and a manual screen-reader pass.

Work through the device checklist in [mobile-release.md](../deployment/mobile-release.md) before publishing.

## Run them

```
cd mobile
flutter analyze
flutter test test/core_test.dart test/app_test.dart
flutter test integration_test                    # needs a phone or emulator
flutter test test/api_contract_test.dart --dart-define=API_BASE_URL=http://localhost:5080   # needs the API running

cd ../backend
dotnet test                                      # needs LocalDB
```

On a computer with 8 GB of memory, do not run the Android build and the server build at the same time. Add `-m:1` to `dotnet build` if it stops with MSB4166.
