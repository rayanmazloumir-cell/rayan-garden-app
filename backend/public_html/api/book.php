<?php
require __DIR__ . '/lib.php';
header('X-Robots-Tag: noindex');
if ($_SERVER['REQUEST_METHOD'] !== 'POST') json_out(['ok' => false, 'error' => 'method'], 405);
$in = json_decode((string)file_get_contents('php://input', false, null, 0, 20000), true);
if (!is_array($in)) json_out(['ok' => false, 'error' => 'bad'], 400);
if (!empty($in['website']) || (int)($in['elapsed'] ?? 0) < 2500) json_out(['ok' => false, 'error' => 'bad', 'message' => 'Rejected'], 400);   // honeypot + too-fast
if (rate_limited('book', 5, 3600)) json_out(['ok' => false, 'error' => 'rate'], 429);
$svc = service((string)($in['service'] ?? '')); $date = (string)($in['date'] ?? ''); $time = (string)($in['time'] ?? '');
$name = trim(mb_substr((string)($in['name'] ?? ''), 0, 80)); $notes = trim(mb_substr((string)($in['notes'] ?? ''), 0, 500));
$phone = preg_replace('/\s|-/', '', latin_digits((string)($in['phone'] ?? ''))); $lang = ($in['lang'] ?? 'fa') === 'en' ? 'en' : 'fa';
$bookingType = ($in['booking_type'] ?? 'standard') === 'vip' ? 'vip' : 'standard';
$vipDetails = $bookingType === 'vip' && is_array($in['vip_details'] ?? null) ? $in['vip_details'] : null;
$vipJson = $vipDetails === null ? null : json_encode($vipDetails, JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR);
$idem = trim((string)($in['idempotency_key'] ?? ''));
if ($idem !== '' && !preg_match('/^[A-Za-z0-9._:-]{16,128}$/', $idem)) json_out(['ok' => false, 'error' => 'bad'], 400);
if (!$svc || !date_ok($date) || !preg_match('/^\d{2}:\d{2}$/', $time)) json_out(['ok' => false, 'error' => 'bad'], 400);
$existing = null;
if ($idem !== '') {
  $q = db()->prepare('SELECT * FROM bookings WHERE idempotency_key=?'); $q->execute([$idem]); $existing = $q->fetch() ?: null;
  if ($existing) {
    $same = $existing['service'] === $svc['id'] && $existing['date'] === $date && (int)$existing['start_min'] === to_min($time) && $existing['name'] === $name && $existing['phone'] === $phone && ($existing['booking_type'] ?? 'standard') === $bookingType && ($existing['vip_details'] ?? null) === $vipJson;
    if (!$same) json_out(['ok' => false, 'error' => 'idempotency_conflict'], 409);
    audit('customer', 'booking_replayed', $existing['ref']);
    json_out(['ok' => true, 'ref' => $existing['ref'], 'status' => $existing['status'], 'pay_url' => null, 'deposit' => (int)$existing['deposit_amount'], 'replayed' => true]);
  }
}
if (mb_strlen($name) < 2 || !preg_match('/^09\d{9}$/', $phone)) json_out(['ok' => false, 'error' => 'bad'], 400);
$s = to_min($time);
if (!in_array($s, day_starts(), true) || $s < min_start($date)) json_out(['ok' => false, 'error' => 'taken'], 409);
$e = $s + (int)$svc['dur']; $db = db(); hit('book'); $ref = '';
try {
  $db->exec('BEGIN IMMEDIATE');           // one writer at a time: the check and the insert cannot interleave
  if (!is_free($db, $date, $s, $e)) { $db->exec('ROLLBACK'); json_out(['ok' => false, 'error' => 'taken'], 409); }
  if (!empty($CFG['otp_required']) && !otp_consume_token($db, $phone, strtolower(trim((string)($in['otp_token'] ?? ''))))) {   // optional phone verification (off by default)
    $db->exec('ROLLBACK'); json_out(['ok' => false, 'error' => empty($in['otp_token']) ? 'otp_required' : 'otp_invalid', 'message' => 'ابتدا شمارهٔ موبایل را با کد پیامکی تأیید کنید.'], 403); }
  $ref = strtoupper(substr(bin2hex(random_bytes(4)), 0, 6));
  $db->prepare('INSERT INTO bookings(ref,service,date,start_min,end_min,name,phone,notes,booking_type,vip_details,idempotency_key,deposit_amount,lang,ip,created_at) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)')
     ->execute([$ref, $svc['id'], $date, $s, $e, $name, $phone, $notes, $bookingType, $vipJson, $idem !== '' ? $idem : null, (int)$svc['deposit'], $lang, client_ip(), time()]);
  $db->exec('COMMIT');
} catch (Throwable $ex) { try { $db->exec('ROLLBACK'); } catch (Throwable $x) {} rg_log('ERROR', 'book: ' . $ex->getMessage()); json_out(['ok' => false, 'error' => 'server'], 500); }
$q = $db->prepare('SELECT * FROM bookings WHERE ref=?'); $q->execute([$ref]); $b = $q->fetch();
audit('customer', 'booking_created', $ref);
try { notify_booking($b, 'created'); } catch (Throwable $x) { rg_log('ERROR', 'notify: ' . $x->getMessage()); }
$pay = (zp_enabled() && (int)$b['deposit_amount'] > 0) ? rtrim($CFG['site_url'], '/') . '/api/pay.php?ref=' . $ref . '&p=' . substr(hash_hmac('sha256', $ref . $b['phone'], (string)setting('app_secret')), 0, 16) : null;
json_out(['ok' => true, 'ref' => $ref, 'status' => 'pending', 'pay_url' => $pay, 'deposit' => (int)$b['deposit_amount']]);
