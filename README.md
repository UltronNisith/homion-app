# Homion — Darjeeling & Kalimpong Homestays (Flutter App)

**App / company name: Homion** — chosen by Saha 2026-12-24. Version 0.2.0+1.
Live at https://ultronnisith.github.io/homion-app/ (repo UltronNisith/homion-app).

A real Flutter app (one codebase for **Web, Android and iOS**) for a small
leased homestay in Darjeeling (pilot first) and Kalimpong, West Bengal, India:
2–3 rooms per place, one small group at a time, **maximum 4–6 guests**.

> **COMING SOON — not yet bookable.** Both homes are still being set up.
> The app says so everywhere. No fake bookings, no fake prices as final.
> Homestay name, rates, check-in/out times, advance % and cancellation
> slabs are placeholders — set them in **Settings** with real local figures.

## What is inside

- **Guest app** — attractive hill-stay home for Darjeeling and Kalimpong,
  rooms, what's included, house rules, how to book, and a register-interest
  enquiry (saved locally on the device, with copy/share). The landing page
  is guest-only: sample rooms, locations, photo gallery, home food, local
  points and a seasonal guide. Stays, Finance, Documents and Settings are
  NOT on the landing page — they open only after staff login, per role
  (Owner: all; Manager: Stays + Documents + Operations; Helper: Operations
  only). The header and footer are the same shared widgets on every screen.
- **Finance (cost generation)** — guest stay-quote calculator (rooms ×
  nights × rate + meals + extras, advance, balance, amount in words),
  owner setup-budget estimator by share (rooms 40%, kitchen 20%,
  safety/water/power 15%, linen & listing 10%, contingency 15%),
  monthly fixed/variable budget, break-even room-nights calculator and a
  rent-ceiling guardrail. The roadmap's illustrative figure (~21
  room-nights/month) is labelled illustrative, with editable inputs.
- **Document Studio** — all 10 forms as fillable in-app screens that
  generate a plain-text summary to copy, share or print: booking form,
  booking confirmation receipt, payment receipt, check-in registration &
  house rules, staff offer letter (with monthly salary breakup: basic,
  HRA, food/travel/mobile/hill allowances, gross, PF/ESI/advance
  deductions, net), staff policy & code of conduct, staff joining form &
  document checklist, guest feedback form, cancellation/refund request,
  complaint & incident log. House details (name, phone, times, advance %)
  are set once in **Settings** and used on every document.
- **Hidden admin / manager area** — NOT in the guest navigation and with
  no guest link. Open it only from **Settings → Staff login**, with a PIN.
  Roles: **Owner / Admin** (full access), **Manager** (resident host —
  operations + guests, no finance settings), **Helper** (daily checklists
  only). Inside: Operations (bookings, room status, check-in/out, daily
  host checklist, maintenance, complaints), Employee management (staff
  list, salary check, joining documents, attendance & leave) and Guest
  management (guest register, feedback, cancellations/refunds).

## ⚠ Legal gate — read before any lease

West Bengal homestay registration (2022 Homestay Tourism Policy) is
**owner-resident based**: the owner or the owner's family must live in the
house, with proof of ownership, for 1–6 rooms. A lessee-only route is not
clearly stated, so **do NOT sign a lease before written clarity from the
District Magistrate's office (Darjeeling / Kalimpong)**. Recommended
default: **owner-partner** — the owner registers and lives on site, and
the homestay is run under a written management / revenue-share agreement.
This is planning guidance, not legal advice. The app shows this warning
on the home and settings screens.

## Storage & auth

**Local-only.** Enquiries, bookings, staff, guests, feedback and generated
documents are stored on the device with SharedPreferences — no backend,
no real payments, no real auth server.

**Demo admin PIN: `1234`.** It is clearly labelled demo in the app.
Replace it with real authentication before production use.

## How to run

Flutter 3.50.0, Dart 3.14. See `.github/workflows/flutter.yml` for CI.

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome        # web
flutter run -d android       # Android device/emulator
flutter run -d ios           # iOS (macOS + Xcode)
```

Release builds:

```bash
flutter build web --release
flutter build apk --release
flutter build appbundle --release
flutter build ios --release   # unsigned in CI; signing needs an Apple Developer account
```

## Project layout

```
lib/
  main.dart        App shell, guest home, stays, finance, settings
  calculators.dart Pure calculators (quote, break-even, rent ceiling,
                   salary, setup budget, amount in words) — unit tested
  store.dart       Local-only storage (SharedPreferences)
  docs.dart        Document Studio — the 10 forms
  admin.dart       Hidden admin login + operations / employees / guests
test/
  calculators_test.dart
  widget_test.dart
```

## Source of truth

The content follows the *Darjeeling & Kalimpong Homestay Roadmap* v0.2 and
the 10 separate Word forms (booking form, offer letter, feedback form and
the rest). Rates and figures in the app are the roadmap's illustrative
examples, not promises — re-check live listings and local quotes before
fixing rates.

## Still needed from the owner

Homestay name, phone, address, check-in/out times, advance %, cancellation
slabs, real rates and photos — plus an Apple Developer account for signed
iOS / TestFlight.

**App icons:** the launcher icon PNGs / `.ico` and the Gradle wrapper jar
are binary files and were not pushed through the connector. Android uses a
vector-drawable icon (`ic_launcher_foreground.xml`) for now, and the iOS /
macOS icon sets are empty placeholders. Add real icon PNGs via the GitHub
web UI (Android `mipmap-*` folders, iOS `AppIcon.appiconset`, web
`favicon.png`) before a store release.
