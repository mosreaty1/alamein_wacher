// OneSignal config for sending push notifications from this dashboard.
//
// UNLIKE firebase-config.js, restApiKey here IS a real secret — anyone who
// can view this file's source (which is everyone, since GitHub Pages is
// public) can use it to send push notifications to every device that has
// this app installed. Being logged into this dashboard as an admin does
// NOT hide this file; static sites can't hide client-side secrets.
//
// Mitigations available if this becomes a concern:
//   - Rotate the REST API Key any time in onesignal.com → Settings → Keys & IDs.
//   - Keep an eye on your OneSignal delivery history for anything you didn't send.
//   - For real secrecy, sending would need to move behind a server (e.g. a
//     Cloud Function) instead of calling OneSignal directly from the browser.
//
// Get both values from onesignal.com → your app → Settings → Keys & IDs,
// after creating a free OneSignal account/app and linking it to this
// project's Firebase Cloud Messaging credentials. See docs/README.md.
export const oneSignalConfig = {
  appId: "REPLACE_WITH_YOUR_ONESIGNAL_APP_ID",
  restApiKey: "REPLACE_WITH_YOUR_ONESIGNAL_REST_API_KEY",
};
