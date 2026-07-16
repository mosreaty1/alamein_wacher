# Alamein Laundry — Admin Dashboard

A static (no build step) admin dashboard for the Alamein Laundry Firebase
project (`makwa-90662`). Shows live orders placed from the Flutter app,
lets you filter/search them, update order status, and view/delete an
order's full detail. Gated behind Google Sign-In, restricted to an
email allowlist stored in Firestore.

## One-time setup (in the Firebase Console)

1. **Enable Google Sign-In** — Authentication → Sign-in method → enable
   "Google". This is required for both the dashboard *and* the Flutter
   app, which now requires customers to sign in with Google before they
   can place an order.
2. **Register the Android app's SHA-1/SHA-256 fingerprint** — Project
   Settings → your Android app → Add fingerprint. Without this, Google
   Sign-In on Android fails with a `DEVELOPER_ERROR`. Every machine/CI
   environment that builds the app has its own debug keystore and needs
   its own fingerprint added (a real Play Store release would use one
   stable release-keystore fingerprint instead). See the APK build notes
   for the fingerprint of the currently-shipped `dist/` build.
3. **Deploy the Firestore security rules** — Firestore Database → Rules →
   paste the contents of [`firestore.rules`](./firestore.rules) → Publish.
   These rules:
   - only let a **signed-in customer** create an order, and only under
     their own `userId` (the Flutter app now requires Google Sign-In),
   - only let signed-in **admins** read, update, or delete orders,
   - let a signed-in user read/write *their own* `users/{uid}` profile
     doc, and let admins read any of them,
   - let a signed-in user read *their own* `admins/{email}` doc (so the
     dashboard can check "am I an admin?"), but nobody can write to the
     `admins` collection from a client.
4. **Add yourself as an admin** — Firestore Database → Data → start a
   collection named `admins` → create a document whose **document ID is
   your Google account's email, lowercase** (e.g. `you@gmail.com`) → any
   field, e.g. `{ role: "admin" }` → Save. Repeat for each admin you want
   to grant access to. (This is separate from being a *customer* — an
   admin doesn't need a `users/{uid}` doc, and a customer doesn't need an
   `admins/{email}` doc.)
5. Open the dashboard and sign in with that Google account.

If you sign in before step 4, you'll land on an "Access denied" screen —
that's expected. Add the admin doc, then sign in again.

## Deploying to GitHub Pages

This folder is meant to be served as-is (`docs/` on the default branch):

1. Repo → **Settings → Pages**.
2. Source: **Deploy from a branch**.
3. Branch: your default branch, folder **`/docs`**.
4. Save. GitHub will publish at `https://<user>.github.io/<repo>/`.

No build step, no secrets to inject — `firebase-config.js` already has the
project's public web config (Firebase web API keys are not secret; access
is enforced by the security rules above, not by hiding this file). Also
add this Pages URL as an **authorized domain** for Google Sign-In:
Authentication → Settings → Authorized domains.

## Data model

Reads/writes the `orders` collection, matching the Flutter app's
`LaundryOrder.toJson()` shape:

```
orders/{orderId}
  id: string
  status: "pending" | "inProgress" | "ready" | "delivered"
  subtotal, deliveryFee, total: number
  createdAt: ISO 8601 string
  userId: string   (Firebase Auth uid of the customer who placed it)
  userEmail: string
  items: [{ type, quantity, ironRequested, washPrice, ironPrice }]
  pickupDetails: { fullName, phone, address, city, date, timeSlot, notes }
```

Customer profiles collected at sign-up live separately in
`users/{uid}`: `{ uid, email, fullName, phone, photoUrl, updatedAt }`.

Changing `status` from the dashboard writes straight to Firestore; the
Flutter app doesn't currently read status changes back (it's a
one-way sync: app → Firestore → dashboard). Wiring the app to reflect
status updates live would be a natural next step if useful.
