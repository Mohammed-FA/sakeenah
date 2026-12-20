# Releasing the app

Copy `mobile/config/production.example.json` to `production.json` and fill in the API address, plus the Firebase values if you use push. Leave `API_BASE_URL` empty for a purely offline app. The commands below run in `mobile/`.

Raise `version:` in `pubspec.yaml` for every release, and `appVersion` in `lib/core/sync/sync_service.dart` with it.

## Android

1. Create the signing key once, and keep it and its passwords in two safe places. Losing it can mean losing the ability to update the app.

   ```
   keytool -genkey -v -keystore sakeenah.jks -keyalg RSA -keysize 2048 -validity 10000 -alias sakeenah
   ```

2. Create `mobile/android/key.properties` (ignored by Git):

   ```
   storeFile=C:/path/to/sakeenah.jks
   storePassword=...
   keyAlias=sakeenah
   keyPassword=...
   ```

3. Build:

   ```
   flutter build appbundle --release --dart-define-from-file=config/production.json
   flutter build apk --release --split-per-abi --dart-define-from-file=config/production.json
   ```

   The bundle for Google Play is `build/app/outputs/bundle/release/app-release.aab`; the APKs for direct installation are in `build/app/outputs/flutter-apk/`. Without `key.properties` the build is signed with the debug key, which Google Play refuses.

4. Google Play asks about these permissions:
   - **Exact alarms** (`SCHEDULE_EXACT_ALARM`): alerts at prayer times. Recent Android versions start with it switched off; the app shows the user where to allow it, and until then alerts may come some minutes late.
   - **Do Not Disturb access**: optional, only for the automatic silent mode.
   - **Location**: only while using the app, processed on the phone.
   - **Data safety form**: a random installation id, app version, language and push token are sent to your server. No location and no personal data.

## iOS

This needs a Mac with Xcode and an Apple Developer account. The iOS project has never been compiled, because no Mac was available: plan time for a first build and a test on a real iPhone.

1. `flutter pub get`, then `cd ios && pod install`, then open `ios/Runner.xcworkspace`.
2. Runner > Signing & Capabilities: choose your team and set a unique bundle identifier.
3. For push, add the capability **Push Notifications** and select `Runner/Runner.entitlements` as the entitlements file. It exists but is deliberately not linked, because linking it without the capability breaks signing.
4. Check that Background Modes includes **Audio**, used for Quran recitation.
5. Build and upload:

   ```
   flutter build ipa --release --dart-define-from-file=config/production-ios.json
   ```

   Upload `build/ios/ipa/*.ipa` with Transporter, or archive in Xcode (Product > Archive > Distribute App).
6. In App Store Connect fill in the privacy answers as above, and test through TestFlight first. Point the reviewer to: no sign-in needed, location optional.

## Check on real phones before publishing

- The adhan sounds with the screen locked, and after a restart of the phone.
- Alerts still arrive after a night without opening the app. Some Android makers (Xiaomi, Huawei, Samsung and others) stop background work until the user allows it in the battery settings.
- Silent mode starts and ends at prayer time, and the phone's earlier setting returns (Android).
- The compass agrees with a known Qibla direction, away from metal.
- Recitation continues with the screen off and stops for a call.
- First start in flight mode.
