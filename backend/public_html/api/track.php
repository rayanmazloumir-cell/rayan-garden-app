<?php
// Customer lookup: needs BOTH the reference code and the phone number used. Returns only that booking.
require __DIR__ . '/lib.php';
header('X-Robots-Tag: noindex');
$in = json_decode((string)file_get_contents('php://input', false, null, 0, 2000), true) ?: [];
if (rate_limited('track', 12, 3600)) json_out(['ok' => false, 'error' => 'rate'], 429);
hit('track');
$ref = strtoupper(preg_replace('/[^A-Za-z0-9]/', '', latin_digits((string)($in['ref'] ?? '')))); $phone = preg_replace('/\D/', '', latin_digits((string)($in['phone'] ?? '')));
$q = db()->prepare('SELECT * FROM bookings WHERE ref=?'); $q->execute([$ref]); $b = $q->fetch();
if (!$b || substr($phone, -10) !== substr($b['phone'], -10)) json_out(['ok' => false, 'error' => 'notfound'], 404);
$s = service($b['service'], false); $exp = $b['status'] === 'pending' && $b['deposit'] !== 'paid' && $b['created_at'] < time() - $CFG['hold_hours'] * 3600;
json_out(['ok' => true, 'ref' => $b['ref'], 'service' => ['fa' => $s['title_fa'] ?? $b['service'], 'en' => $s['title_en'] ?? $b['service']], 'date' => $b['date'], 'jdate' => jdate($b['date']),
  'start' => hm((int)$b['start_min']), 'end' => hm((int)$b['end_min']), 'status' => $exp ? 'expired' : $b['status'], 'deposit' => $b['deposit'], 'deposit_amount' => (int)$b['deposit_amount'],
  'booking_type' => $b['booking_type'] ?? 'standard', 'vip_details' => $b['vip_details'] ? (json_decode($b['vip_details'], true) ?: []) : null]);
