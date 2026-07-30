# Alamein Laundry — Android APK

`alamein-laundry-release.apk` is a signed (debug-key), release-mode build of
the Alamein Laundry app, built from the `lib/` source in this repo.

Install on a device with:

```bash
adb install dist/alamein-laundry-release.apk
```

or copy the file to an Android device and open it (enable "install unknown
apps" for the source you use).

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

This is a convenience build for trying the app quickly. For a
production release, rebuild with your own signing key:

```bash
flutter build apk --release
```

## Push notifications work out of the box

This build receives push notifications via Firebase Cloud Messaging — no
extra setup needed, since it already uses this project's Firebase config.
Send one from the Firebase Console (Engage → Messaging), targeting topic
`all_users`. See "Push notifications (Firebase Cloud Messaging)" in
`docs/README.md`.
