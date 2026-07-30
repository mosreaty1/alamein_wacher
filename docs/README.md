# Alamein Laundry — Admin Dashboard

A static (no build step) admin dashboard for the Alamein Laundry Firebase
project (`wacher`). Four tabs:

- **Orders** — live orders placed from the Flutter app: filter/search,
  update status, view/delete an order's full detail (including any photo
  the customer attached to each item).
- **Catalog** — full control of what customers see in the app: add/edit/
  delete clothing items, their wash/iron prices, and a photo for each,
  or toggle one inactive without deleting it.
- **Notifications** — send a real push notification (title, message, and
  an optional link) to every device with the app installed. Requires a
  one-time OneSignal setup — see [Push notifications](#push-notifications-onesignal)
  below; until configured, this tab shows a "not set up" message instead
  of the form.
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

No build step — `firebase-config.js` already has the project's public web
config (Firebase web API keys are not secret; access is enforced by the
security rules above, not by hiding this file). `onesignal-config.js` is
different — see the warning in the next section before filling it in.

## Push notifications (OneSignal)

The Notifications tab sends real push notifications (they show up in the
phone's notification tray even if the app isn't open) via
[OneSignal](https://onesignal.com), a free third-party push service. This
avoids needing a server: the dashboard calls OneSignal's API directly from
the browser. That convenience has a real trade-off — read the warning
below before setting this up.

**One-time setup:**

1. Create a free account at [onesignal.com](https://onesignal.com) and
   create a new app (any name, e.g. "Alamein Laundry").
2. When asked for a platform, choose **Google Android (FCM)** and link it
   to this project's Firebase Cloud Messaging credentials: in the
   [Firebase Console](https://console.firebase.google.com) → Project
   Settings → **Cloud Messaging** tab, copy the **Sender ID**, and (if
   OneSignal asks for it) generate/copy a **Server key** from the same
   page — paste both into OneSignal's setup wizard.
3. In OneSignal → your app → **Settings → Keys & IDs**, copy the
   **OneSignal App ID** and the **REST API Key**.
4. Paste the App ID into `lib/onesignal_config.dart` (`oneSignalAppId`) —
   this is what lets the Flutter app *receive* pushes.
5. Paste both values into `docs/onesignal-config.js` (`appId` and
   `restApiKey`) — this is what lets the dashboard *send* pushes.
6. Rebuild and reinstall the app (a new push subscription needs the app
   to actually run once with the App ID configured) — see the APK build
   notes. The Notifications tab works as soon as you save step 5 and
   reload the dashboard; no rebuild needed on the dashboard side.

**⚠️ Security trade-off:** `docs/onesignal-config.js`'s `restApiKey` is a
real secret, and this is a static site with no backend to hide it behind
— anyone who views this file's source (which anyone can, it's public on
GitHub Pages) can use it to send push notifications to every device with
the app installed, same as you could from the dashboard. Signing in as
admin only hides the *button* in the UI, not the *key* in the JS file. If
that's ever exploited: rotate the REST API Key in OneSignal → Settings →
Keys & IDs, and check OneSignal's delivery history for anything you
didn't send. The only way to fully close this gap is to move sending
behind a real server (e.g. a Cloud Function) instead of calling OneSignal
directly from the browser.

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
`{ uid, email, fullName, phone, address, city, photoUrl, updatedAt }`.
`address`/`city` are written automatically after each order so the next
order's pickup form is prefilled — customers can still edit them per order.

`items[].photoUrls` on an order is a snapshot at order time (Storage path
`order_photos/{userId}/{orderId}/{itemId}_{index}.jpg`, one required photo
per unit of quantity) — it doesn't change even if the customer or catalog
data changes later. `nameEn`/`nameAr`/prices on an order line are snapshots
too, so editing a catalog item's price never rewrites historical orders.

Changing `status` from the dashboard writes straight to Firestore; the
Flutter app doesn't currently read status changes back (it's a
one-way sync: app → Firestore → dashboard). Wiring the app to reflect
status updates live would be a natural next step if useful.
