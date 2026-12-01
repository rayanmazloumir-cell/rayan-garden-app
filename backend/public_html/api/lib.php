<?php
// Shared helpers: config, database, services, slots, overlap, logging.
declare(strict_types=1);
require_once __DIR__ . '/bootstrap.php';
$cfgFile = RG_PRIVATE . '/config.php';
if (!is_file($cfgFile)) { http_response_code(503); header('Content-Type: application/json'); echo '{"ok":false,"error":"not_installed"}'; exit; }
$CFG = require $cfgFile;
date_default_timezone_set($CFG['timezone']);

function rg_log(string $level, string $msg): void {
  $dir = RG_PRIVATE . '/logs'; if (!is_dir($dir)) @mkdir($dir, 0750, true);
  @file_put_contents($dir . '/app.log', date('Y-m-d H:i:s') . " [$level] " . str_replace("\n", ' ', $msg) . "\n", FILE_APPEND | LOCK_EX);
}
set_exception_handler(function (Throwable $e) { rg_log('ERROR', get_class($e) . ': ' . $e->getMessage() . ' @' . basename($e->getFile()) . ':' . $e->getLine()); if (!headers_sent()) { http_response_code(500); header('Content-Type: application/json'); } echo '{"ok":false,"error":"server"}'; exit; });

function db(): PDO {
  global $CFG; static $pdo = null;
  if ($pdo) return $pdo;
  $dir = RG_PRIVATE . '/data'; if (!is_dir($dir)) @mkdir($dir, 0750, true);
  $pdo = new PDO('sqlite:' . $dir . '/rayan.sqlite');
  $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
  $pdo->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
  $pdo->exec('PRAGMA journal_mode=WAL; PRAGMA busy_timeout=8000;');
  $pdo->exec("CREATE TABLE IF NOT EXISTS bookings(
    id INTEGER PRIMARY KEY AUTOINCREMENT, ref TEXT UNIQUE NOT NULL, service TEXT NOT NULL,
    date TEXT NOT NULL, start_min INTEGER NOT NULL, end_min INTEGER NOT NULL,
    name TEXT NOT NULL, phone TEXT NOT NULL, notes TEXT, booking_type TEXT NOT NULL DEFAULT 'standard', vip_details TEXT,
    idempotency_key TEXT UNIQUE, status TEXT NOT NULL DEFAULT 'pending',
    deposit TEXT NOT NULL DEFAULT 'none', deposit_amount INTEGER NOT NULL DEFAULT 0, authority TEXT, gcal_id TEXT,
    lang TEXT, ip TEXT, created_at INTEGER NOT NULL);
    CREATE INDEX IF NOT EXISTS b_date ON bookings(date);
    CREATE TABLE IF NOT EXISTS blocks(id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, start_min INTEGER NOT NULL, end_min INTEGER NOT NULL, note TEXT);
    CREATE INDEX IF NOT EXISTS k_date ON blocks(date);
    CREATE TABLE IF NOT EXISTS services(id TEXT PRIMARY KEY, title_fa TEXT, title_en TEXT, hint_fa TEXT, hint_en TEXT, dur INTEGER NOT NULL, price INTEGER NOT NULL DEFAULT 0, deposit INTEGER NOT NULL DEFAULT 0, active INTEGER NOT NULL DEFAULT 1, sort INTEGER NOT NULL DEFAULT 0);
    CREATE TABLE IF NOT EXISTS settings(k TEXT PRIMARY KEY, v TEXT);
    CREATE TABLE IF NOT EXISTS hits(ip TEXT, kind TEXT, ts INTEGER);
    CREATE INDEX IF NOT EXISTS h_ip ON hits(ip,kind,ts);
    CREATE TABLE IF NOT EXISTS otp(id INTEGER PRIMARY KEY AUTOINCREMENT, phone TEXT NOT NULL, code_hash TEXT NOT NULL, created_at INTEGER NOT NULL, expires_at INTEGER NOT NULL, attempts INTEGER NOT NULL DEFAULT 0, status TEXT NOT NULL DEFAULT 'sent', token_hash TEXT, token_exp INTEGER, ip TEXT);
    CREATE INDEX IF NOT EXISTS o_phone ON otp(phone,created_at);
    CREATE TABLE IF NOT EXISTS audit(id INTEGER PRIMARY KEY AUTOINCREMENT, ts INTEGER, who TEXT, action TEXT, detail TEXT, ip TEXT);");
  // Repeatable migrations for databases created by earlier releases. Existing rows remain intact.
  $cols = []; foreach ($pdo->query('PRAGMA table_info(bookings)') as $col) $cols[$col['name']] = true;
  if (!isset($cols['booking_type'])) $pdo->exec("ALTER TABLE bookings ADD COLUMN booking_type TEXT NOT NULL DEFAULT 'standard'");
  if (!isset($cols['vip_details'])) $pdo->exec('ALTER TABLE bookings ADD COLUMN vip_details TEXT');
  if (!isset($cols['idempotency_key'])) $pdo->exec('ALTER TABLE bookings ADD COLUMN idempotency_key TEXT');
  $pdo->exec('CREATE UNIQUE INDEX IF NOT EXISTS uq_bookings_idempotency ON bookings(idempotency_key) WHERE idempotency_key IS NOT NULL');
  if ((int)$pdo->query('SELECT COUNT(*) FROM services')->fetchColumn() === 0) {
    $ins = $pdo->prepare('INSERT INTO services(id,title_fa,title_en,hint_fa,hint_en,dur,price,deposit,active,sort) VALUES(?,?,?,?,?,?,?,?,1,?)'); $i = 0;
    foreach ($CFG['seed_services'] as $s) $ins->execute([$s['id'], $s['fa'], $s['en'], $s['hint_fa'] ?? '', $s['hint_en'] ?? '', $s['dur'], 0, 0, $i++]);
  }
  if (!($pdo->query("SELECT v FROM settings WHERE k='app_secret'")->fetch())) $pdo->prepare('INSERT INTO settings(k,v) VALUES(?,?)')->execute(['app_secret', bin2hex(random_bytes(24))]);
  return $pdo;
}
function setting(string $k): ?string { $s = db()->prepare('SELECT v FROM settings WHERE k=?'); $s->execute([$k]); $r = $s->fetch(); return $r ? $r['v'] : null; }
function set_setting(string $k, string $v): void { db()->prepare('REPLACE INTO settings(k,v) VALUES(?,?)')->execute([$k, $v]); }
function audit(string $who, string $action, string $detail = ''): void { db()->prepare('INSERT INTO audit(ts,who,action,detail,ip) VALUES(?,?,?,?,?)')->execute([time(), $who, $action, mb_substr($detail, 0, 300), client_ip()]); }
function service(string $id, bool $onlyActive = true): ?array { $q = db()->prepare('SELECT * FROM services WHERE id=?' . ($onlyActive ? ' AND active=1' : '')); $q->execute([$id]); return $q->fetch() ?: null; }

function json_out(array $a, int $code = 200): never { http_response_code($code); header('Content-Type: application/json; charset=utf-8'); header('Cache-Control: no-store'); echo json_encode($a, JSON_UNESCAPED_UNICODE); exit; }
function to_min(string $hm): int { [$h, $m] = array_map('intval', explode(':', $hm)); return $h * 60 + $m; }
function hm(int $m): string { return sprintf('%02d:%02d', intdiv($m, 60), $m % 60); }
function valid_date(string $d): bool { return (bool)preg_match('/^\d{4}-\d{2}-\d{2}$/', $d) && checkdate((int)substr($d,5,2), (int)substr($d,8,2), (int)substr($d,0,4)); }
function client_ip(): string { return substr($_SERVER['REMOTE_ADDR'] ?? '0', 0, 45); }

function day_starts(): array { global $CFG; $o = to_min($CFG['open']); $c = to_min($CFG['close']); $out = []; for ($m = $o; $m <= $c; $m += (int)$CFG['step']) $out[] = $m; return $out; }

/** Is [s,e) free on $date? $exclude = booking id to ignore (reschedule). Call inside a transaction when writing. */
function is_free(PDO $db, string $date, int $s, int $e, int $exclude = 0): bool {
  global $CFG; $buf = (int)$CFG['buffer_min']; $cut = time() - (int)$CFG['hold_hours'] * 3600;
  $q = $db->prepare("SELECT COUNT(*) c FROM bookings WHERE id != CAST(? AS INTEGER) AND date=? AND start_min < CAST(? AS INTEGER) AND end_min + CAST(? AS INTEGER) > CAST(? AS INTEGER)
     AND (status IN ('confirmed','completed') OR (status='pending' AND (deposit='paid' OR created_at >= CAST(? AS INTEGER))))");
  $q->execute([$exclude, $date, $e + $buf, $buf, $s, $cut]);
  if ((int)$q->fetch()['c'] > 0) return false;
  $q = $db->prepare('SELECT COUNT(*) c FROM blocks WHERE date=? AND start_min < CAST(? AS INTEGER) AND end_min > CAST(? AS INTEGER)');
  $q->execute([$date, $e, $s]);
  return (int)$q->fetch()['c'] === 0;
}
function min_start(string $date): int {
  global $CFG; $today = date('Y-m-d');
  if ($date < $today) return 99999;
  if ($date === $today) return ((int)date('G')) * 60 + (int)date('i') + (int)$CFG['lead_min'];
  return 0;
}
function date_ok(string $date): bool { global $CFG; return valid_date($date) && $date >= date('Y-m-d') && $date <= date('Y-m-d', strtotime('+' . $CFG['days_ahead'] . ' days')); }

function rate_limited(string $kind, int $max, int $window): bool {
  $db = db(); $ip = client_ip(); $db->prepare('DELETE FROM hits WHERE ts < ?')->execute([time() - 86400]);
  $q = $db->prepare('SELECT COUNT(*) c FROM hits WHERE ip=? AND kind=? AND ts>?'); $q->execute([$ip, $kind, time() - $window]);
  return (int)$q->fetch()['c'] >= $max;
}
function hit(string $kind): void { db()->prepare('INSERT INTO hits VALUES(?,?,?)')->execute([client_ip(), $kind, time()]); }

// ---- Jalali conversion ----
function g2j(int $gy, int $gm, int $gd): array {
  $g = [0,31,59,90,120,151,181,212,243,273,304,334]; $gy2 = $gm > 2 ? $gy + 1 : $gy;
  $days = 355666 + 365 * $gy + intdiv($gy2 + 3, 4) - intdiv($gy2 + 99, 100) + intdiv($gy2 + 399, 400) + $gd + $g[$gm - 1];
  $jy = -1595 + 33 * intdiv($days, 12053); $days %= 12053; $jy += 4 * intdiv($days, 1461); $days %= 1461;
  if ($days > 365) { $jy += intdiv($days - 1, 365); $days = ($days - 1) % 365; }
  $jm = $days < 186 ? 1 + intdiv($days, 31) : 7 + intdiv($days - 186, 30); $jd = 1 + ($days < 186 ? $days % 31 : ($days - 186) % 30);
  return [$jy, $jm, $jd];
}
function j2g(int $jy, int $jm, int $jd): array {
  $jy += 1595; $days = -355668 + 365 * $jy + intdiv($jy, 33) * 8 + intdiv($jy % 33 + 3, 4) + $jd + ($jm < 7 ? ($jm - 1) * 31 : ($jm - 7) * 30 + 186);
  $gy = 400 * intdiv($days, 146097); $days %= 146097;
  if ($days > 36524) { $gy += 100 * intdiv(--$days, 36524); $days %= 36524; if ($days >= 365) $days++; }
  $gy += 4 * intdiv($days, 1461); $days %= 1461;
  if ($days > 365) { $gy += intdiv($days - 1, 365); $days = ($days - 1) % 365; }
  $gd = $days + 1; $sal = [0,31,(($gy % 4 == 0 && $gy % 100 != 0) || $gy % 400 == 0) ? 29 : 28,31,30,31,30,31,31,30,31,30,31];
  for ($gm = 0; $gm < 13 && $gd > $sal[$gm]; $gm++) $gd -= $sal[$gm];
  return [$gy, $gm, $gd];
}
function jdate(string $iso): string { [$y,$m,$d] = array_map('intval', explode('-', $iso)); [$jy,$jm,$jd] = g2j($y,$m,$d); return sprintf('%04d/%02d/%02d', $jy, $jm, $jd); }
function latin_digits(string $s): string { return strtr($s, ['۰'=>'0','۱'=>'1','۲'=>'2','۳'=>'3','۴'=>'4','۵'=>'5','۶'=>'6','۷'=>'7','۸'=>'8','۹'=>'9','٠'=>'0','١'=>'1','٢'=>'2','٣'=>'3','٤'=>'4','٥'=>'5','٦'=>'6','٧'=>'7','٨'=>'8','٩'=>'9']); }
/** "1405/08/04" (any digits) -> "2026-10-26" or null */
function jparse(string $s): ?string { $p = array_map('intval', preg_split('/[\/\-.]/', latin_digits(trim($s)))); if (count($p) !== 3 || $p[0] < 1300 || $p[1] < 1 || $p[1] > 12 || $p[2] < 1 || $p[2] > 31) return null; [$y,$m,$d] = j2g($p[0], $p[1], $p[2]); return checkdate($m, $d, $y) ? sprintf('%04d-%02d-%02d', $y, $m, $d) : null; }

require_once __DIR__ . '/integrations.php';

// Set a booking to confirmed/completed ONLY if no other confirmed/completed booking overlaps it (buffer included).
// Runs under BEGIN IMMEDIATE and re-reads the row inside the lock, so simultaneous requests cannot both succeed.
// $paid = true also marks the deposit as paid in the same transaction. Returns false (nothing changed) on conflict.
function rg_confirm_booking(PDO $db, int $id, string $st = 'confirmed', bool $paid = false): bool {
  global $CFG; $buf = (int)$CFG['buffer_min'];
  $db->exec('BEGIN IMMEDIATE');
  try {
    $r = $db->prepare('SELECT date, start_min, end_min FROM bookings WHERE id=?'); $r->execute([$id]); $b = $r->fetch();
    if (!$b) { $db->exec('ROLLBACK'); return false; }
    $q = $db->prepare("SELECT COUNT(*) c FROM bookings WHERE id != CAST(? AS INTEGER) AND date=? AND status IN ('confirmed','completed') AND start_min < CAST(? AS INTEGER) AND end_min + CAST(? AS INTEGER) > CAST(? AS INTEGER)");
    $q->execute([$id, $b['date'], (int)$b['end_min'] + $buf, $buf, (int)$b['start_min']]);
    if ((int)$q->fetch()['c'] > 0) { $db->exec('ROLLBACK'); return false; }
    $db->prepare('UPDATE bookings SET status=?' . ($paid ? ", deposit='paid'" : '') . ' WHERE id=?')->execute([$st, $id]);
    $db->exec('COMMIT'); return true;
  } catch (Throwable $e) { try { $db->exec('ROLLBACK'); } catch (Throwable $x) {} throw $e; }
}

// Spend a verified-phone token (from api/otp.php) exactly once. Call inside the booking transaction. True only if it matches this phone, is verified, unexpired and unused.
function otp_consume_token(PDO $db, string $phone, string $token): bool {
  if (!preg_match('/^[0-9a-f]{32}$/', $token)) return false;
  $u = $db->prepare("UPDATE otp SET status='used' WHERE phone=? AND status='verified' AND token_hash=? AND token_exp > ?"); $u->execute([$phone, hash('sha256', $token), time()]);
  return $u->rowCount() === 1;
}
