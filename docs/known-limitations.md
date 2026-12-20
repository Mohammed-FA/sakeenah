# Known limitations

## Not verified

- **iOS has never been compiled or run.** There was no Mac. The Swift code, sounds, icons and settings are written but untested.
- **Nothing has run on a physical phone.** Adhan at prayer time, survival of a restart, maker-specific battery limits, Do Not Disturb, compass and background recitation need the checklist in [deployment/mobile-release.md](deployment/mobile-release.md).
- **The Safari version was tested in Edge at iPhone size, not on an iPhone.** Offline start, saved data and a simulated compass worked there.
- **No real push message has been sent.** The queue is tested with a stand-in for Firebase; the Firebase adapter itself compiles but needs your project's credentials.
- **Not deployed to SmarterASP.NET.** Its support for .NET 10 comes from its own web page; its scheduler was not confirmed to support what the dispatch call needs.
- **The adhan recordings were not judged by ear.** They are CC0 files from Wikimedia Commons with "adhan" in their title. Listen to both before publishing.

## Set by the platforms

- **iOS never plays a full adhan from a notification.** Sounds are limited to 30 seconds, so a 29-second version is used. The full one plays inside the app.
- **The Safari version cannot play the adhan or alert while closed.** Web pages may not schedule notifications. It exports 90 days of prayer times to the phone calendar instead; adding that file on a real iPhone has not been tried.
- **The lock-screen prayer countdown is Android only.** On iPhone it needs a native Live Activity or widget, which the Safari version cannot have. On Android it is a silent notification renewed for about a week; opening the app renews it.
- **iOS gives apps no way to switch silent mode.** The app shows how to build a Shortcuts automation instead.
- **iOS keeps at most 64 pending notifications.** With many reminders the plan covers only a few days; opening the app renews it, and a last notification reminds the user. Android plans 14 days.
- **Short reminder intervals (2–15 minutes) plan only hours ahead.** About 360 notifications fit in the Android budget, so a 2-minute interval covers roughly 3–9 hours (fewer when many prayer alerts are on) until the app is opened again. General reminders use inexact alarms, so Android may delay or batch them while the screen is off. Each one clears itself when the next is due.
- **Android may delay alerts** until the user allows exact alarms and, on some brands, exempts the app from battery saving.
- **Administrators cannot override** the phone's permissions or a user's own choices.
- "Submitted" means the push provider accepted the message. Neither the server nor the dashboard knows whether it was shown or read.

## Choices to know about

- Prayer times are calculated and can differ by minutes from a local authority. Users can pick the method and correct each prayer.
- The Hijri calendar is Umm al-Qura, with a manual correction for local moon sighting. One design mock-up shows 17 December 2026 as 7 Rajab; Umm al-Qura gives 8 Rajab, which the app follows.
- Bundled Islamic texts come from named sources and were not altered. A qualified person should review the adhkar with their hadith gradings, and the texts administrators add, before release.
- The location follows the user only if it came from the device and permission is already given. It moves after 5 km, and is checked when the app is opened, not in the background.
- The Safari version corrects the compass with a table of the World Magnetic Model 2025, good to about one degree. Replace it after 2030.
- A change in the dashboard reaches a phone at its next sync: when the app is opened, at most every 15 minutes, or at once when an announcement arrives in the open app.
- Uploaded images are stored in SQL Server, up to 1 MB each. Move them to file storage if the hosting quota becomes tight.
- Two-step verification shows the key as text and as a link, not as a QR code.
- Request limits are counted per web process and per address.
- Recitation is streamed from mp3quran.net and stops working if that service changes its addresses. Downloaded surahs keep working.
