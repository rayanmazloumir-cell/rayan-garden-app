# Rayan Garden Backend Fix3 source

This directory contains the non-secret API source reviewed for Fix3. It is not a production deployment and does not include `rg-private/config.php`, the SQLite database, logs, or credentials.

The API adds repeatable SQLite migrations for `booking_type`, `vip_details`, and `idempotency_key`. `book.php` accepts `booking_type`, `vip_details`, and `idempotency_key`; replaying the same key and identical payload returns the original booking, while a different payload is rejected. `track.php` returns the structured type/details to the authenticated requester.

National Payamak pattern sending is disabled until server configuration enables it. The default documented pattern endpoint is the SOAP-compatible `SendByBaseNumber2` URL and the booking pattern ID is `599698`; the URL remains configurable because provider/account activation must be verified by the owner. Pattern credentials belong only in the server-side config or environment.

Before any production migration or SMS test, back up the SQLite database, review the deployment diff, verify the provider account and approved pattern, and obtain owner approval.
