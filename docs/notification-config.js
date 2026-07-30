// Config for sending push notifications directly from this dashboard's
// Notifications tab, via the Cloud Function in functions/index.js.
//
// sharedSecret is visible to anyone who views this file's source (this is
// a public static site with no backend to hide it behind) — same trade-off
// as any client-side credential here. It's scoped narrowly though: even if
// someone extracts it, all they can do is send push notifications to your
// "all_users" topic, nothing else (it can't read or change any app data).
// Rotate it any time by changing both this value and the function's
// SEND_SECRET environment variable in Google Cloud Console.
//
// Get functionUrl after deploying functions/index.js (see "Push
// notifications" in docs/README.md) — it's shown on the function's page
// in Google Cloud Console right after deploying.
export const notificationConfig = {
  functionUrl: "REPLACE_WITH_YOUR_CLOUD_FUNCTION_URL",
  sharedSecret: "REPLACE_WITH_YOUR_SEND_SECRET",
};
