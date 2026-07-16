# Alamein Laundry — Android APK

`alamein-laundry-release.apk` is a signed (debug-key), release-mode build of
the Alamein Laundry app, built from the `lib/` source in this repo.

Install on a device with:

```bash
adb install dist/alamein-laundry-release.apk
```

or copy the file to an Android device and open it (enable "install unknown
apps" for the source you use).

This is a convenience build for trying the app quickly. For a
production release, rebuild with your own signing key:

```bash
flutter build apk --release
```
