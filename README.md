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
1. Put the contents of this folder at the root of the repository (release branch `release/v1.3.0`). The workflow is `.github/workflows/main.yml`.
2. Actions -> "Build Rayan Garden Android APK" -> Run workflow.
   Option `side_by_side` (default off): builds a test APK with package `com.rayangarden.rayan_garden.test` and label "Rayan Garden Test", which installs NEXT TO an already installed Rayan Garden without touching it. The real package is built when the option is off (and on every push).
3. Download the artifact `Rayan-Garden-Android-APK-v1.3.0` (`Rayan-Garden-Android-APK-v1.3.0-test` for the side-by-side build). Logs (`Rayan-Garden-Build-Logs`) are uploaded even if a step fails.

The workflow regenerates the `android/` folder for the CI Flutter version (it is not stored here on purpose),
adds the INTERNET permission, sets the launcher icon from the website emblem, then runs
`flutter analyze --no-fatal-infos --no-fatal-warnings` and `flutter test`; the APK is built only if both succeed.
applicationId: `com.rayangarden.rayan_garden`, version `1.3.0+13`.

## Tests (no internet, fake API)
`test/logic_test.dart` (Jalali dates, digits, phone) and `test/app_flow_test.dart`
(open app, language, hero buttons, service -> booking, retry, VIP open/back/start, slots, submit lock,
tracking code, tracking, errors).

## Layout
`lib/core` theme, controller, Jalali; `lib/data` API client + site content; `lib/screens` pages; `lib/widgets` shared widgets;
`assets/img` the website's own photos and emblem.
