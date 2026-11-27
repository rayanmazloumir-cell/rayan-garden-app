# Rayan Garden Flutter — update 1.2.0+12

This source is the redesigned update of the existing `1.1.0+11` Android app.

## Update compatibility

The existing APK was inspected and its package is `com.rayangarden.rayan_garden`. The new build uses the same application ID and a higher version (`1.2.0+12`). Android will accept it as an update only when it is signed with the same private signing key as the installed `1.1.0+11` APK. The signing certificate fingerprint is not enough to create a new signature; keep the original release keystore safe.

## What changed

- Website-aligned Rayan Garden visual system: forest green, ivory, champagne and muted gold.
- Real logo and service images from the supplied previous APK.
- Persian RTL default and English LTR switch.
- Home, live services, four-step booking, booking tracking and settings.
- API client uses only `https://rayangarden.com/api/`.
- No parallel booking database, admin connection, payment credential or SMS credential.
- National Payamak remains a backend responsibility. After booking, the app shows the tracking code even if SMS delivery is unavailable.

## Build

Run `flutter pub get`, `flutter analyze`, `flutter test`, then `flutter build apk --release`. The included GitHub Actions workflow regenerates Android scaffolding when it is absent and uses `com.rayangarden` as the organization. Configure the original release signing key before distributing an update APK.

No real booking or SMS request is performed by the build process.
