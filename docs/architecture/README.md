# Architecture

## Principles

1. **The phone is the source of truth for the user.** Location, reading history, personal reminders and adhkar progress never leave it. Nothing in the UI waits for the network.
2. **The server only publishes.** It offers general reminders, delivery rules, texts and announcements, and knows installations only by a random identifier.
3. **Recurring reminders are scheduled on the phone, not pushed.** That works offline, follows the phone's time zone, and cannot produce one local and one remote copy of the same reminder. Push is used for announcements only.

## Mobile

| Path | Role |
|---|---|
| `lib/app` | App shell, router, theme, shared widgets |
| `lib/features` | One folder per area: home, quran, qibla, prayer, reminders, adhkar, calendar, settings, onboarding |
| `lib/core/prayer` | Prayer times (adhan_dart), Qibla bearing, Hijri date |
| `lib/core/notify` | `planner.dart` is a pure function from settings to a list of notifications; `alerts.dart` hands that list to the system |
| `lib/core/db` | `content_db` (read-only bundled SQLite), `user_db` (drift) |
| `lib/core/sync` | Content sync, installation registration, push |

State is Riverpod, navigation is go_router. Android has two small native parts: `SilentMode.kt` (Do Not Disturb windows) and the compass channel, which iOS implements in `AppDelegate.swift`.

Interface text sits next to its widget as `context.tr('عربي', 'English')`. There are only two languages, so a pair that cannot drift apart was preferred over ARB files. Move to ARB if a third language is added.

### Notifications

The planner produces the same ids for the same input, so rescheduling replaces and never duplicates. It covers 14 days. iOS allows 64 pending notifications, so there the window is 60 items and usually lasts a few days; a final "open the app" notification closes the window. The plan is rebuilt at launch, on resume, after every settings change, and after a sync that changed something. Personal reminders repeat natively and do not depend on the window.

## Backend

```
Domain          entities, catalogue of icons, sounds, routes, roles, permissions
Application     inputs with validation, outputs, sync contract, IPushSender, ICurrentUser
Infrastructure  DbContext, migrations, seed, services, FCM, Identity
Api             public, installation and administration endpoints (JWT)
Admin           Razor dashboard (cookies)
```

Api and Admin are separate sites that share one SQL Server database and the same services. Services are concrete classes; interfaces exist only where there really are two implementations.

### Content versions

Every save that touches synchronised content takes the next number from `ContentVersions` inside a transaction that holds an application lock. Writers therefore commit in number order, and a device that has seen version N can never miss a smaller number that appears later. Deletes are soft, so offline devices learn about them. `SakeenahDb.SaveChangesAsync` does this centrally, and also writes the audit log.

`GET /content/sync?since=N` returns changed reminders, removed ids, and the complete (small) lists of schedules, categories and texts. `since=0`, or a number the server never issued, returns a full copy.

### Announcements

```
dashboard/API -> NotificationQueue -> POST /dispatch/run (external scheduler) -> FCM
                                  \-> NotificationHistory -> next sync -> app inbox
```

- Queueing needs an idempotency key with a unique index.
- A run claims a row with one atomic update and a five-minute lease. If it dies, another run takes over.
- Each device has one `NotificationDeliveryLogs` row per announcement, written before the provider is called. After a crash the outcome is unknown and the device is skipped: a missed announcement is still in the inbox, a duplicate would annoy.
- Temporary failures retry with growing pauses, five attempts in total. Tokens FCM reports as dead are deleted.
- No timer lives in the web process, because shared hosting stops idle sites.

### Security

- Dashboard: Identity cookies (`__Host-`, Secure, HttpOnly, SameSite=Strict), CSRF tokens on every POST, a content security policy, lockout after five failures, optional authenticator codes.
- API: 30-minute JWT. Each request checks that the account is still active and its security stamp unchanged.
- Permissions are role claims, edited on the permissions page. SuperAdmin always has all of them, and only SuperAdmin manages accounts.
- Every endpoint requires sign-in unless marked otherwise.
- Installations authenticate with a random secret, stored as a hash. Push tokens never appear in any response or page.
- Retention: sync and delivery logs 90 days, audit log and unused installations one year. The dispatch run cleans up.
