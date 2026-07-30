/// OneSignal App ID — used by the Flutter app to receive push notifications
/// sent from the admin dashboard's Notifications tab.
///
/// This is a public identifier (safe to ship in the app, same as Firebase's
/// web API key) — it is NOT the secret. The secret (REST API Key, used to
/// *send* notifications) lives only in the admin dashboard's config, never
/// in the app.
///
/// Get this value from onesignal.com → your app → Settings → Keys & IDs,
/// after creating a free OneSignal account and an app for this project
/// (linked to this Firebase project's Cloud Messaging credentials under
/// Settings → Platforms → Google Android (FCM)). See docs/README.md.
const String oneSignalAppId = 'REPLACE_WITH_YOUR_ONESIGNAL_APP_ID';
