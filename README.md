# Alamein Laundry (مغسلة العلمين)

A Flutter app for a laundry pickup, wash, iron & delivery service. Bilingual
(English / Arabic with full RTL support).

## Features

- Select clothing items (shirts, pants, dresses, thobes, jackets, bedsheets,
  towels, suits, blankets, etc.) with per-item quantity and an optional
  ironing add-on.
- Schedule a pickup: name, phone, address, city, date, time slot, and notes.
- Order summary with subtotal, delivery fee, and total before confirming.
- Order history persisted on-device (`shared_preferences`).
- Full English and Arabic localization (`flutter gen-l10n`), with automatic
  RTL layout mirroring in Arabic.

## Getting started

```bash
flutter pub get
flutter run
```

## Project structure

- `lib/models` — data models (cloth items, cart lines, orders, pickup details)
- `lib/providers` — app state (`provider` package): cart, orders, locale
- `lib/screens` — app screens (home, item selection, pickup form, summary,
  confirmation, order history, settings)
- `lib/l10n` — ARB translation files and generated localizations
- `lib/theme` — Material 3 theme
- `assets/fonts` — Cairo font (Latin + Arabic glyph support)
