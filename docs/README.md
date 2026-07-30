# Alamein Laundry — Admin Dashboard

A static (no build step) admin dashboard for the Alamein Laundry Firebase
project (`wacher`). Four tabs:

- **Orders** — live orders placed from the Flutter app: filter/search,
  update status, view/delete an order's full detail (including any photo
  the customer attached to each item).
- **Catalog** — full control of what customers see in the app: add/edit/
  delete clothing items, their wash/iron prices, and a photo for each,
  or toggle one inactive without deleting it.
- **Notifications** — a shortcut and instructions for sending a real push
  notification (title, message, optional link) to every device with the
  app installed, via Firebase's own Messaging composer — see
  [Push notifications](#push-notifications-firebase-cloud-messaging) below.
- **Settings** — the delivery fee, pickup time slots, and the app popup
  (see below). Like the catalog, there's no built-in default: until you
  save something here, the app has no delivery fee set (defaults to 0)
  and no pickup times to offer (checkout is blocked with a "no pickup
  time slots available" message until you add at least one).

Gated behind email/password sign-in, restricted to an email allowlist
stored in Firestore. (The Flutter *customer* app uses a separate sign-in
method — Google Sign-In — since that's a different audience; see step 1.)

## One-time setup (in the Firebase Console)

1. **Enable both sign-in providers** — Authentication → Sign-in method:
   - enable **Email/Password** — this is what the admin dashboard uses.
   - enable **Google** — this is what the Flutter *customer* app uses;
     customers must sign in with Google before they can place an order.
2. **Create an admin login** — Authentication → Users → **Add user** →
   enter the admin's email and a password. This is the account you'll use
   to sign into the dashboard (separate from step 4, which grants that
   account *access* once it exists).
3. **Register the Android app's SHA-1/SHA-256 fingerprint** — Project
   Settings → your Android app → Add fingerprint. Without this, Google
   Sign-In on Android fails with a `DEVELOPER_ERROR`. Every machine/CI
   environment that builds the app has its own debug keystore and needs
   its own fingerprint added (a real Play Store release would use one
   stable release-keystore fingerprint instead). See the APK build notes
   for the fingerprint of the currently-shipped `dist/` build.
4. **Enable Storage** — Storage → Get started (default bucket is fine).
   Needed for catalog photos and customer-uploaded item photos.
5. **Deploy the Firestore security rules** — Firestore Database → Rules →
   paste the contents of [`firestore.rules`](./firestore.rules) → Publish.
   These rules:
   - only let a **signed-in customer** create an order, and only under
     their own `userId` (the Flutter app requires Google Sign-In),
   - only let signed-in **admins** read, update, or delete orders,
   - let any signed-in customer **read** the catalog (`catalog_items`)
     and app settings (`settings/app`), but only admins can write either,
   - let a signed-in user read/write *their own* `users/{uid}` profile
     doc, and let admins read any of them,
   - let a signed-in user read *their own* `admins/{email}` doc (so the
     dashboard can check "am I an admin?"), but nobody can write to the
     `admins` collection from a client.
6. **Deploy the Storage security rules** — Storage → Rules → paste the
   contents of [`storage.rules`](./storage.rules) → Publish. These let
   any signed-in customer view catalog photos, only admins upload/replace
   them, and a customer can only upload an order-item photo into their
   own folder (visible to them and to admins).
7. **Add that email as an admin** — Firestore Database → Data → start a
   collection named `admins` → create a document whose **document ID is
   the email you used in step 2, lowercase** (e.g. `you@example.com`) →
   any field, e.g. `{ role: "admin" }` → Save. Repeat for each admin you
   want to grant access to. Without this doc, the login succeeds but the
   dashboard shows "Access denied" — step 2 creates the *account*, this
   step grants it *access*.
8. Open the dashboard, sign in with that email/password, and:
   - go to the **Catalog** tab → **+ Add Item** to add real clothing
     items (name, prices, photo) — the app has no built-in items;
   - go to the **Settings** tab, set a delivery fee, and add at least
     one pickup time slot — the app can't complete checkout without
     these being set.

If you sign in before step 7, you'll land on an "Access denied" screen —
that's expected. Add the admin doc, then sign in again.

## Deploying to GitHub Pages

This folder is meant to be served as-is (`docs/` on the default branch):

1. Repo → **Settings → Pages**.
2. Source: **Deploy from a branch**.
3. Branch: your default branch, folder **`/docs`**.
4. Save. GitHub will publish at `https://<user>.github.io/<repo>/`.

No build step, no secrets to inject — `firebase-config.js` already has the
project's public web config (Firebase web API keys are not secret; access
is enforced by the security rules above, not by hiding this file).

## Push notifications (Firebase Cloud Messaging)

Push is 100% Firebase — no third-party service, no extra account, nothing
to paste into any config file. The Flutter app already has Firebase fully
set up (`firebase_options.dart`/`google-services.json`), so
`firebase_messaging` works the moment it's added: on startup the app
requests notification permission and subscribes every device to the
Firebase Cloud Messaging topic `all_users`.

**To send one:** open the Notifications tab and click through to
Firebase's own **Messaging** composer (Firebase Console → Engage →
Messaging → New campaign → Notifications), write a title/message, target
**Topic** → `all_users`, and publish. It arrives on every device within
seconds, in the system notification tray, even if the app is closed —
built into the Firebase project you already have, nothing to install or
deploy.

**Why there's no send-from-dashboard button:** doing that securely
requires a server holding Firebase admin credentials (e.g. a Cloud
Function) to call the Cloud Messaging API on the dashboard's behalf —
those credentials grant broad control over the whole Firebase project and
can't be safely embedded in a public static site like this one, unlike a
scoped push-only key from a dedicated push service. Sending via the
Firebase Console avoids that risk entirely while staying Firebase-only
and requiring zero deploys.

## Data model

`orders/{orderId}` — matches the Flutter app's `LaundryOrder.toJson()`:

```
orders/{orderId}
  id: string
  status: "pending" | "inProgress" | "ready" | "delivered"
  subtotal, deliveryFee, total: number
  isExpress: boolean       (12-hour express delivery vs the 24-hour standard)
  expressFee: number       (surcharge snapshot at order time, only meaningful if isExpress)
  createdAt: ISO 8601 string
  userId: string   (Firebase Auth uid of the customer who placed it)
  userEmail: string
  items: [{ itemId, nameEn, nameAr, quantity, ironRequested, washPrice, ironPrice, photoUrls }]
  pickupDetails: { fullName, phone, address, city, date, timeSlot, notes }
```

`catalog_items/{itemId}` — the clothing catalog, fully managed from the
Catalog tab; the Flutter app reads this collection live:

```
catalog_items/{itemId}
  nameEn, nameAr: string
  washPrice, ironPrice: number
  imageUrl: string | null   (Storage download URL, set by the Catalog tab)
  active: boolean            (inactive items are hidden in the app)
  sortOrder: number
```

`settings/app` — the single doc backing the Settings tab:

```
settings/app
  deliveryFee: number
  expressFee: number    (surcharge charged when a customer opts into 12-hour express delivery)
  timeSlots: string[]   (e.g. ["09:00 - 12:00", "12:00 - 16:00"])
  popupEnabled: boolean      (when true, blocks the entire app behind a full-screen notice)
  popupText: string          (message shown under the logo)
  popupButtonText: string    (optional button label)
  popupButtonLink: string    (optional URL the button opens, must be http(s))
```

The app popup takes effect live (via the same Firestore listener that
powers the delivery fee/time slots) — no app restart or new build needed.
Turning `popupEnabled` on immediately blocks every open instance of the
app behind the notice, regardless of what screen the customer is on;
turning it off immediately restores normal use.

Customer profiles live in `users/{uid}`:
`{ uid, email, fullName, phone, address, city, photoUrl, updatedAt, fcmToken }`.
`address`/`city` are written automatically after each order so the next
order's pickup form is prefilled — customers can still edit them per order.
`fcmToken` is the device's current push token, saved automatically on
sign-in (no rule change needed — it's just another field in a doc the
owner can already write). Nothing reads it yet; it's there for a future
server-side sender that wants to target one specific customer instead of
just the "all_users" topic.

`items[].photoUrls` on an order is a snapshot at order time (Storage path
`order_photos/{userId}/{orderId}/{itemId}_{index}.jpg`, one required photo
per unit of quantity) — it doesn't change even if the customer or catalog
data changes later. `nameEn`/`nameAr`/prices on an order line are snapshots
too, so editing a catalog item's price never rewrites historical orders.

Changing `status` from the dashboard writes straight to Firestore; the
Flutter app doesn't currently read status changes back (it's a
one-way sync: app → Firestore → dashboard). Wiring the app to reflect
status updates live would be a natural next step if useful.
