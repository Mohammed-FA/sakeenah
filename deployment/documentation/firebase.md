# Firebase (announcements by push)

Optional. Without it everything works, and announcements appear only in the app's inbox.

1. At console.firebase.google.com create a project. Analytics is not needed.
2. Add an **Android** app with package `com.sakeenah.sakeenah`, and an **iOS** app with your bundle identifier. You do not need to download their config files.
3. **App side, public values.** From Project settings > General take the Web API key, app id, sender id and project id. Put them in `mobile/config/production.json` (copy `production.example.json`). Android and iOS have different app ids, so keep one file per platform.
4. **iOS:** in the Apple Developer portal create an APNs key (.p8) and upload it under Project settings > Cloud Messaging. Enable push for the app as described in [mobile-release.md](../../docs/deployment/mobile-release.md).
5. **Server side, secret.** Project settings > Service accounts > Generate new private key. Upload the JSON to `App_Data/firebase-service-account.json` on **both** sites (the dashboard sends as well) and set `Firebase:CredentialsPath` to that path. A host with secret storage can hold the whole JSON in `Firebase__CredentialsJson` instead.
6. Restart both sites. إعدادات النظام must show Firebase as مهيأة.

The service account file can send messages to all your users. Never put it in the app, in Git or in a chat. If it leaks, delete the key in the Google Cloud console and create a new one.

Test: install a build with the values from step 3, allow notifications, open the app once, then send an announcement from the dashboard. "سُلّم لمزود الإشعارات" means Google accepted it, not that the phone displayed it.
