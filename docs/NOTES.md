# Notes

## API used (public, unchanged)
GET services.php, GET availability.php?date=YYYY-MM-DD&service=ID, POST book.php, POST track.php.
Error mapping: 409/taken, 429/rate, 404/notfound, 400/bad, anything else = server; no connection = network.
Requests send a browser-style User-Agent because some hosting firewalls answer 403 to the default Dart agent.
If the installed app still gets 403, the hosting firewall (e.g. ModSecurity) must allow the app's requests.

## Not built (no back-end for it)
Customer login / OTP, "my bookings" history, online payment inside the app (only opens `pay_url` if the server returns one),
push notifications, SMS (sent by the server only).

## Needs real-device testing
Everything: the project could not be compiled or run where it was written.

## Build decisions (r2)
- `android/` is NOT stored in the repository (this project could not run `flutter create` where it was written); the workflow generates it
  for the pinned Flutter 3.35.x, then validates applicationId, label, INTERNET permission and version, and verifies the finished APK
  (package, versionName 1.3.0, versionCode 13) with aapt2, prints the SHA-256 and the signing certificate.
- No step uses `continue-on-error`; a failed launcher-icon step now fails the build.
- Signing: Flutter's release build is signed with a temporary debug key. Updating over a previously installed Rayan Garden app is NOT verified
  (certificates not compared). For future updates a permanent keystore must be created and stored as GitHub secrets.
- Home service cards are built from the API list (fallback: six website services). Booking selects a service only if the API really returns that id.
