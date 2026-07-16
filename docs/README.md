# Alamein Laundry — Admin Dashboard

A static (no build step) admin dashboard for the Alamein Laundry Firebase
project (`makwa-90662`). Shows live orders placed from the Flutter app,
lets you filter/search them, update order status, and view/delete an
order's full detail. Gated behind Google Sign-In, restricted to an
email allowlist stored in Firestore.

## One-time setup (in the Firebase Console)

1. **Enable Google Sign-In** — Authentication → Sign-in method → enable
   "Google".
2. **Deploy the Firestore security rules** — Firestore Database → Rules →
   paste the contents of [`firestore.rules`](./firestore.rules) → Publish.
   These rules:
   - let the Flutter app create orders without signing in (customers
     aren't authenticated),
   - only let signed-in **admins** read, update, or delete orders,
   - let a signed-in user read *their own* `admins/{email}` doc (so the
     dashboard can check "am I an admin?"), but nobody can write to the
     `admins` collection from a client.
3. **Add yourself as an admin** — Firestore Database → Data → start a
   collection named `admins` → create a document whose **document ID is
   your Google account's email, lowercase** (e.g. `you@gmail.com`) → any
   field, e.g. `{ role: "admin" }` → Save. Repeat for each admin you want
   to grant access to.
4. Open the dashboard and sign in with that Google account.

If you sign in before step 3, you'll land on an "Access denied" screen —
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

## Data model

Reads/writes the `orders` collection, matching the Flutter app's
`LaundryOrder.toJson()` shape:

```
orders/{orderId}
  id: string
  status: "pending" | "inProgress" | "ready" | "delivered"
  subtotal, deliveryFee, total: number
  createdAt: ISO 8601 string
  items: [{ type, quantity, ironRequested, washPrice, ironPrice }]
  pickupDetails: { fullName, phone, address, city, date, timeSlot, notes }
```

Changing `status` from the dashboard writes straight to Firestore; the
Flutter app doesn't currently read status changes back (it's a
one-way sync: app → Firestore → dashboard). Wiring the app to reflect
status updates live would be a natural next step if useful.

## Known limitation / hardening note

The `orders` collection allows unauthenticated `create` so the customer
app (which has no login) can place orders. That means anyone with the
Firebase web API key could technically write junk documents into
`orders`. For an MVP this is an accepted tradeoff; if it becomes a
problem, the standard fixes are Firebase App Check (blocks non-app
traffic) or switching the customer app to Firebase Anonymous Auth and
scoping `create` to authenticated (even anonymous) requests.
