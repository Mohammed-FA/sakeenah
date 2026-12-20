# API reference

Base path `/api/v1`. JSON in camelCase, times in UTC ending in `Z`, errors as `application/problem+json`. The exact schemas are in Swagger: `/swagger` in Development, or with `Swagger:Enabled=true`.

## Public

| Method and path | Purpose |
|---|---|
| GET `/app/config` | Content version, minimum and latest app version, support address |
| GET `/reminders?page=&pageSize=&category=` | Published reminders, at most 100 a page |
| GET `/reminders/categories` | Active categories |
| GET `/reminders/schedule` | Active delivery rules |
| GET `/content/version` | Current version |
| GET `/content/sync?since=&lang=` | Changes since a version. Send `If-None-Match: "<version>"` to get 304 when nothing changed |
| GET `/media/{id}` | An uploaded image |
| GET `/health` (no prefix) | 200 when the database answers, otherwise 503 |

In a rule, minutes count from the device's local midnight, `daysOfWeek` is a bit mask with Monday as bit 0, an empty `categories` list means all, and `specificMinutes` replaces the interval when it is not empty.

## Installations

`POST /devices/register` with `{platform, appVersion, language}` returns `{installationId, secret}`. The secret is shown once. Send both with every other call as `X-Installation-Id` and `X-Installation-Secret`.

| Method and path | Body |
|---|---|
| PUT `/devices/token` | `{token}` |
| PUT `/devices/preferences` | `{language, pushEnabled, generalReminders}`. Switching push off deletes the token |
| POST `/devices/sync` | `{contentVersion}` |
| DELETE `/devices/registration` | Deletes the record, its token and its logs |

401 means the installation is unknown: register again.

## Administration

`POST /admin/auth/login` with `{email, password, twoFactorCode?}` returns `{accessToken, expiresAtUtc}`. Send it as `Authorization: Bearer …`.

| Method and path | Permission |
|---|---|
| GET, POST `/admin/reminders`; PUT, DELETE `/admin/reminders/{id}` | reminders |
| GET, POST `/admin/schedules`; PUT `/admin/schedules/{id}` | schedules |
| POST `/admin/notifications/send`, `/admin/notifications/schedule` | notifications |
| GET `/admin/notifications/history` | logs |
| GET `/admin/dashboard/statistics` | any administrator |

- Both notification calls need an `Idempotency-Key` header. Repeating a key returns the first result and sends nothing.
- Send back the `rowVersion` you read when updating. If someone else saved meanwhile you get 409.
- `accepted` and `rejected` count what the push provider answered. They do not mean delivered or read.

## Dispatch

`POST /dispatch/run` with `X-Dispatch-Key`. It sends what is due, stops after `Dispatch:BudgetSeconds`, and continues at the next call. Overlapping calls are safe.

## Limits

Per address and minute: 300 requests, 30 registrations, 10 sign-ins. Above that the answer is 429 with `Retry-After`.
