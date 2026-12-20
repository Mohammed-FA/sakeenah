# The free iPhone version (Safari)

The same app, built as a web page that installs from Safari. It needs no Mac, no App Store and no Apple Developer account.

## 1. Build

```
powershell -ExecutionPolicy Bypass -File deployment\web\publish.ps1
```

The result is the folder `artifacts\web`. Add `-BaseHref /name/` if the site will live in a sub-folder, as on GitHub Pages. Add `-Config config\production.json` so the app reads the duas from the server (the API allows reads from any origin).

## 2. Put it online

It needs an `https://` address: without one Safari refuses location, compass and offline use. Upload the **contents** of `artifacts\web` to any static host, for example a free Netlify or Cloudflare Pages site, or a site of your SmarterASP.NET plan (`web.config` is included).

**Automatic:** `.github/workflows/web.yml` builds and publishes it on GitHub Pages at every push to `main` that touches `mobile/`. Once: in the repository settings open Pages and set Source to **GitHub Actions** (free only for a public repository). The address is `https://<owner>.github.io/sakeenah/`. Installed copies update by themselves the next time they are opened online.

## 3. Install on the iPhone

1. Open the address in **Safari** while online, and wait about a minute: the app stores about 24 MB on the phone.
2. Tap Share, then **Add to Home Screen**.
3. Open it once from the new icon while online. Safari may keep a separate copy for the icon, so this is the copy that must be complete.
4. Set your location, then try it in flight mode.

## What differs from the Android app

| Feature | In Safari |
|---|---|
| Prayer times, Quran, tafsir, adhkar, tasbeeh, Hijri calendar, reminders list | Same, offline |
| Location that follows you | Same, if Safari is set to allow location for the site. Otherwise tap "استخدام موقعي الحالي" |
| Qibla compass | Same, after tapping "تشغيل البوصلة" each time the app is opened |
| Recitations | Online only, no downloads |
| **Alerts while the app is closed** | Through the iPhone calendar, see below. The adhan itself cannot play |
| Announcements from the dashboard | Not included |

## Alerts at prayer times

A web page cannot alert while closed, but the iPhone calendar can, offline. In the app open **الإعدادات > تنبيهات الصلاة > أضف المواقيت إلى التقويم**, choose Save to Files, open `sakeenah.ics` in the Files app and add all events, ideally to a new calendar named سكينة.

The file covers 90 days, with an alert at each prayer and, if switched on, one 10 minutes before. Its last event is a reminder to renew. Delete the old calendar before adding a new file, also after moving to another city: calendar entries do not follow the phone's location.

## Dua reminders

The server publishes the duas as a calendar feed: `webcal://<api host>/api/v1/calendar/duas.ics?every=60` (every 30 to 1440 minutes, 08:00 to 22:00, 14 days ahead). In the app open **الإعدادات > تفضيلات الإشعارات**, choose a frequency and tap **اشترك بتقويم الأدعية**. The iPhone keeps the subscription up to date by itself, so duas added in the dashboard arrive without doing anything, though it decides when to refresh (hours to a day).

iOS mutes alerts of subscribed calendars by default: open Settings > Calendar > Accounts > Subscribed Calendars > أدعية سكينة and turn off **Remove Alerts**. The feed holds no personal data; times carry no time zone, so each phone reads them in its own local time.

## Updating

Build and upload again. A phone fetches the new version the next time it is opened online and uses it from the opening after that. Bookmarks and settings stay. They are lost if the user removes the icon or clears Safari's data for the site.
