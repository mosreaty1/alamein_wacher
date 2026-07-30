# Alamein Laundry — Android builds

`alamein-laundry-release.apk` is a signed (debug-key), release-mode build of
the Alamein Laundry app, built from the `lib/` source in this repo. Install
it on a device with:

```bash
adb install dist/alamein-laundry-release.apk
```

or copy the file to an Android device and open it (enable "install unknown
apps" for the source you use).

`alamein-laundry-release.aab` is the **Google Play submission** build —
same source, but signed with a dedicated release keystore instead of the
debug key (Play Console rejects debug-signed bundles, and reusing a debug
key across builds would make future updates impossible). Upload this file
directly to Play Console → your app → Release → Production (or a testing
track first). See "Release keystore (for Google Play)" below before you
rebuild it yourself.

## Google Sign-In requires one Firebase Console step

The app now requires signing in with Google before you can place an
order. This APK is signed with a debug keystore whose fingerprint must be
registered in the Firebase project, or sign-in fails with a
`DEVELOPER_ERROR`:

1. Firebase Console → Project settings → your Android app
   (`com.alameinwasher.alamein_washer`) → **Add fingerprint**.
2. Add both:
   - SHA-1: `02:A1:39:3D:BD:EB:44:E7:4A:C7:48:63:72:1D:C1:F5:80:CD:2F:12`
   - SHA-256: `05:E0:3E:A4:6D:EC:18:61:56:22:FD:20:08:5A:77:D1:BA:CE:6F:08:A0:FB:ED:94:30:3D:DB:E9:AB:24:89:51`
3. Also make sure Authentication → Sign-in method → **Google** is enabled.

This fingerprint is specific to this exact APK build. If you rebuild the
app yourself (Android Studio, a CI runner, etc.), that build uses a
different auto-generated debug keystore and needs its *own* fingerprint
added the same way — run `./gradlew signingReport` in `android/` (or
`keytool -list -v -keystore ~/.android/debug.keystore -storepass android`)
to get it. For a real Play Store release, generate one stable release
keystore and register its fingerprint instead.

The APK above is a convenience build for trying the app quickly, still
signed with a debug key. The `.aab` is signed with a real release keystore
— see below.

## Release keystore (for Google Play)

`alamein-laundry-release.aab` is signed with a dedicated release keystore
(`android/app/upload-keystore.jks`, alias `alamein-upload`). That file and
its passwords (`android/key.properties`) were generated for this build and
delivered to you separately — **they are not in this repo** (both are
gitignored on purpose: `android/.gitignore` excludes `key.properties`,
`*.jks`, and `*.keystore`). Back that file and its passwords up somewhere
safe outside this repo. If you lose it, you can never publish an update to
this app under the same Play Store listing again — Google Play permanently
ties an app's updates to its original signing key (or to Play App Signing,
if you enrolled the app in it, which lets Google re-issue upload keys if
one is ever lost — worth doing at first upload).

This release keystore's fingerprint also needs registering in Firebase
Console for Google Sign-In to work in a Play Store install, in addition to
the debug fingerprint below:
   - SHA-1: `7E:67:B6:33:C6:E1:84:96:E9:2E:95:E0:A5:95:6A:45:1B:A5:C8:02`
   - SHA-256: `E1:8B:AE:2A:72:38:DD:EC:6F:C8:58:9F:E8:A3:6B:0C:2E:F5:E1:01:4F:AA:A3:85:72:E2:E4:BD:F9:BA:C0:D6`

(If you enroll in Play App Signing, Google re-signs the app with its own
key before distributing it — register *that* fingerprint too, found in
Play Console → your app → Setup → App integrity, once you've uploaded at
least one release.)

To rebuild either file yourself once `key.properties` is in place:

```bash
flutter build apk --release        # sideloadable APK
flutter build appbundle --release  # Play Store submission
```

Without `android/key.properties` present, the release build type falls
back to the debug keystore automatically (so `flutter run --release` keeps
working out of the box on a fresh checkout).

## Push notifications work out of the box

This build receives push notifications via Firebase Cloud Messaging — no
extra setup needed, since it already uses this project's Firebase config.
Send one from the Firebase Console (Engage → Messaging), targeting topic
`all_users`. See "Push notifications (Firebase Cloud Messaging)" in
`docs/README.md`.
