# Rayan Garden - Flutter app (v1.3.0+13)

Customer app for https://rayangarden.com (photography garden & cafe, Amol, Mazandaran).
Persian (RTL) and English (LTR). Android first; the same code builds for iOS later.

## What it does
- **Home**: brand header with the official emblem, hero, info strip, garden story, services, gallery (tap to zoom), cafe, "booking in three steps", VIP card, address & contact.
- **Services**: loaded from `services.php`; each card starts a booking with that service already chosen.
- **Booking** (4 steps): service -> Jalali calendar + free times from `availability.php` -> name/phone/notes -> review & send (`book.php`).
  One tap = one request (button locks while sending, no automatic retry). The tracking code is shown after success.
- **Track**: tracking code + phone (`track.php`).
- **VIP**: explains the idea and starts a normal booking whose notes start with "VIP". There is no VIP back-end, so no membership/discount is claimed.
- **About**: language switch, address, hours, call / WhatsApp / Instagram / e-mail / map.

The app never computes free times itself, never talks to the SMS provider, the database or the admin panel,
and contains no passwords or API keys. Only the public API is used: `https://rayangarden.com/api`.

## Build the APK with GitHub Actions
1. Put the contents of this folder at the root of the repository (branch `release/v1.3.0`). Workflow: `.github/workflows/main.yml`.
2. Actions -> "Build Rayan Garden Android APK" -> Run workflow. Two inputs, both off by default:
   - `side_by_side`: test build, package `com.rayangarden.rayan_garden.test`, label "Rayan Garden Test"; installs NEXT TO an installed Rayan Garden. Signed with a temporary debug key on purpose.
   - `require_release_key`: fail the build unless the four signing Secrets exist (never falls back to the debug key). Do not turn it on until the owner has created the permanent key.
3. Download the artifact `Rayan-Garden-Android-APK-v1.3.0` from the run. The folder `dist/` holds `Rayan-Garden-<ver>+<code>-<variant>-<signing>.apk` plus a `.sha256` file. `<signing>` is one of `release-signed`, `test-debug-signed`, `DEBUG-SIGNED-NOT-FOR-RELEASE`. Logs (`Rayan-Garden-Build-Logs`) are uploaded even if a step fails.

The workflow regenerates `android/` (not stored here on purpose), adds INTERNET, sets the launcher icon, runs the signing-helper unit tests, `flutter analyze` and `flutter test`, configures signing from Secrets (if present), builds, then verifies package, versionName, versionCode and signing certificate with aapt2/apksigner.
Official applicationId: `com.rayangarden.rayan_garden` (fixed forever). Version `1.3.0+13`; versionCode must stay above the last released one (12).

Signing, versioning, data preservation and the update-over-previous scenario: see `docs/UPDATES-AND-SIGNING.md`.
**Status: update-without-uninstall is NOT ready** (no permanent key yet; the installed 1.2.0 certificate is unverified).

## Tests (no internet, fake API)
`test/logic_test.dart` (Jalali dates, digits, phone) and `test/app_flow_test.dart`
(open app, language, hero buttons, service -> booking, retry, VIP open/back/start, slots, submit lock,
tracking code, tracking, errors).

## Layout
`lib/core` theme, controller, Jalali; `lib/data` API client + site content; `lib/screens` pages; `lib/widgets` shared widgets;
`assets/img` the website's own photos and emblem.
