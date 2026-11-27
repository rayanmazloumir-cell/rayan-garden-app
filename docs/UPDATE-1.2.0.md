# Rayan Garden app update — 1.2.0+12

## Compatibility lock

- Existing APK inspected: `1.1.0+11`
- Android application ID: `com.rayangarden.rayan_garden`
- New source version: `1.2.0+12`
- The new APK must be signed with the same private signing key as `1.1.0+11` to install as an update. The certificate fingerprint alone cannot sign a new APK.

## Scope implemented in source

- Website-aligned forest/ivory/champagne/gold design tokens.
- Real logo and service photography recovered from the supplied `1.1.0+11` APK.
- Persian RTL default and English LTR switch.
- Home, services, booking, tracking and settings navigation.
- Shared API client for `services.php`, `availability.php`, `book.php` and `track.php`.
- No local booking database, no admin access and no National Payamak credentials in the app.
- Booking submission is single-shot with the submit button disabled while the request is in progress.
- The tracking code is always shown after a successful booking; SMS remains a backend responsibility.

## Not proven in this sandbox

- Flutter/Android toolchain is not installed locally.
- Production API responses and real SMS delivery were not changed or tested.
- The private signing keystore for `1.1.0+11` is not present in the workspace.
