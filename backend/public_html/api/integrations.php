<?php
// Optional integrations. Every one is OFF until configured in rg-private/config.php. None has been tested against a live account.

function http_call(string $method, string $url, $body = null, array $headers = []): array {
  $c = curl_init($url);
  curl_setopt_array($c, [CURLOPT_CUSTOMREQUEST => $method, CURLOPT_RETURNTRANSFER => 1, CURLOPT_TIMEOUT => 20, CURLOPT_HTTPHEADER => $headers]);
  if ($body !== null) curl_setopt($c, CURLOPT_POSTFIELDS, $body);
  $r = curl_exec($c); $code = (int)curl_getinfo($c, CURLINFO_HTTP_CODE); $err = curl_error($c); curl_close($c);
  return ['code' => $code, 'body' => (string)$r, 'json' => json_decode((string)$r, true), 'err' => $err];
}

// ------------------------------------------------------------ SMS
function sms_enabled(): bool { global $CFG; $d = $CFG['sms']['driver'] ?? ''; return ($d === 'kavenegar' && ($CFG['sms']['kavenegar_key'] ?? '') !== '') || ($d === 'generic' && ($CFG['sms']['generic_url'] ?? '') !== '') || ($d === 'nationalpayamak' && np_configured()); }

// ---- National Payamak (ملی‌پیامک / Melipayamak console REST API). Secrets live ONLY in rg-private/config.php (or the environment), never in public_html.
//   simple : POST {base}/simple/{api_key}  {"from": line, "to": "09...", "text": "..."}
//   shared : POST {base}/shared/{api_key}  {"bodyId": <pattern id>, "to": "09...", "args": ["code"]}     (pattern / OTP)
// Success = HTTP 2xx AND a positive integer recId. Anything else is a failure; details go to rg-private/logs/app.log, never to the visitor.
function np_cfg(): array {
  global $CFG; $c = $CFG['nationalpayamak'] ?? []; $legacy = $CFG['sms'] ?? [];   // credentials typed inside the 'sms' block are accepted too
  $pick = fn(string $k, string $env) => trim((string)(($c[$k] ?? '') !== '' ? $c[$k] : (($legacy[$k] ?? '') !== '' ? $legacy[$k] : (getenv($env) ?: ''))));
  $cfg = ['username' => $pick('username', 'NATIONALPAYAMAK_USERNAME'), 'api_key' => $pick('api_key', 'NATIONALPAYAMAK_API_KEY'), 'line' => $pick('line', 'NATIONALPAYAMAK_LINE'),
    'otp_pattern_id' => $pick('otp_pattern_id', 'NATIONALPAYAMAK_OTP_PATTERN_ID'), 'booking_pattern_id' => $pick('booking_pattern_id', 'NATIONALPAYAMAK_BOOKING_PATTERN_ID') ?: '599698', 'base_url' => rtrim($pick('base_url', 'NATIONALPAYAMAK_BASE_URL') ?: 'https://console.melipayamak.com/api/send', '/'),
    'mode' => strtolower($pick('mode', 'NATIONALPAYAMAK_MODE')) === 'console' ? 'console' : 'panel',   // panel = API key sent as password; console = token in URL
    'panel_base_url' => rtrim($pick('panel_base_url', 'NATIONALPAYAMAK_PANEL_BASE_URL') ?: 'https://api.payamak-panel.com/post', '/'),
    'pattern_url' => rtrim($pick('pattern_url', 'NATIONALPAYAMAK_PATTERN_URL') ?: 'https://api.payamak-panel.com/post/Send.asmx/SendByBaseNumber2', '/')];
  if (!ctype_digit($cfg['otp_pattern_id']) || (int)$cfg['otp_pattern_id'] <= 0) $cfg['otp_pattern_id'] = '';   // 0 / junk = "not set"
  return $cfg;
}
function np_configured(): bool { $c = np_cfg(); return $c['api_key'] !== '' && $c['line'] !== '' && ($c['mode'] === 'console' || $c['username'] !== ''); }
function np_mask(string $phone): string { return strlen($phone) >= 7 ? substr($phone, 0, 4) . '***' . substr($phone, -3) : '***'; }
/** @return array{ok:bool,error:string,rec_id:int}  error: '' | 'not_configured' | 'bad_phone' | 'provider' */
function np_request(string $kind, array $payload): array {
  $c = np_cfg(); $fail = fn(string $e) => ['ok' => false, 'error' => $e, 'rec_id' => 0];
  if (!np_configured()) { rg_log('ERROR', 'NationalPayamak: not configured (api_key and line are required in rg-private/config.php)'); return $fail('not_configured'); }
  if (!preg_match('/^09\d{9}$/', (string)($payload['to'] ?? ''))) return $fail('bad_phone');
  if ($c['mode'] === 'panel') return np_panel_request($kind, $payload, $c);
  $base = $c['base_url']; $h = (string)parse_url($base, PHP_URL_HOST); $sch = (string)parse_url($base, PHP_URL_SCHEME);
  if ($sch !== 'https' && !($sch === 'http' && in_array($h, ['127.0.0.1', 'localhost'], true))) { rg_log('ERROR', 'NationalPayamak: base_url must be https'); return $fail('not_configured'); }
  $ch = curl_init($base . '/' . $kind . '/' . rawurlencode($c['api_key']));
  curl_setopt_array($ch, [CURLOPT_POST => 1, CURLOPT_POSTFIELDS => json_encode($payload, JSON_UNESCAPED_UNICODE), CURLOPT_RETURNTRANSFER => 1, CURLOPT_CONNECTTIMEOUT => 6, CURLOPT_TIMEOUT => 12,
    CURLOPT_HTTPHEADER => ['Content-Type: application/json', 'Accept: application/json'], CURLOPT_FOLLOWLOCATION => 0]);
  $body = curl_exec($ch); $code = (int)curl_getinfo($ch, CURLINFO_HTTP_CODE); $err = curl_error($ch); curl_close($ch);
  $j = is_string($body) ? json_decode($body, true) : null; $rec = is_array($j) && isset($j['recId']) && is_numeric($j['recId']) ? (int)$j['recId'] : 0;
  if ($code >= 200 && $code < 300 && $rec > 0) return ['ok' => true, 'error' => '', 'rec_id' => $rec];
  $st = is_array($j) ? (string)($j['status'] ?? $j['message'] ?? $j['error'] ?? '') : '';
  $k = $c['api_key']; $fp = strlen($k) >= 8 ? substr($k, 0, 4) . '…' . substr($k, -4) : '(short)';   // fingerprint only, never the whole key
  rg_log('WARN', 'NationalPayamak ' . $kind . ' failed for ' . np_mask((string)$payload['to']) . ': HTTP ' . $code . ($err !== '' ? ' curl="' . $err . '"' : '') . ' recId=' . (is_array($j) ? ($j['recId'] ?? '-') : '-') . ' status="' . mb_substr($st !== '' ? $st : (string)$body, 0, 200) . '" key=' . $fp . ' endpoint=' . $h . '/' . $kind . ' cfg=' . (defined('RG_PRIVATE') ? RG_PRIVATE : '?') . '/config.php');
  return $fail('provider');
}
/** Classic web-service panel API ("APIKey" from the panel's web-service settings is sent as `password`).
 *  simple : POST {panel_base}/sendsms.ashx       username, password, to, from, text, isFlash=false
 *  shared : POST {pattern_url}/SendByBaseNumber2  username, password, text="arg1;arg2", to, bodyId
 *  Reply  : {"Value":"<recId>","RetStatus":1,"StrRetStatus":"Ok"}  -> success only when RetStatus is 1 and Value is a positive number. */
function np_panel_request(string $kind, array $payload, array $c): array {
  $fail = fn(string $e) => ['ok' => false, 'error' => $e, 'rec_id' => 0];
  $base = $c['panel_base_url']; $h = (string)parse_url($base, PHP_URL_HOST); $sch = (string)parse_url($base, PHP_URL_SCHEME);
  if ($sch !== 'https' && !($sch === 'http' && in_array($h, ['127.0.0.1', 'localhost'], true))) { rg_log('ERROR', 'NationalPayamak: panel_base_url must be https'); return $fail('not_configured'); }
  $auth = ['username' => $c['username'], 'password' => $c['api_key']];
  if ($kind === 'simple') { $url = $base . '/sendsms.ashx'; $form = $auth + ['to' => $payload['to'], 'from' => $payload['from'] ?? $c['line'], 'text' => $payload['text'] ?? '', 'isFlash' => 'false']; }
  else { $url = $c['pattern_url']; $form = $auth + ['text' => implode(';', array_map('strval', $payload['args'] ?? [])), 'to' => $payload['to'], 'bodyId' => (string)($payload['bodyId'] ?? '')]; }
  $ch = curl_init($url);
  curl_setopt_array($ch, [CURLOPT_POST => 1, CURLOPT_POSTFIELDS => http_build_query($form), CURLOPT_RETURNTRANSFER => 1, CURLOPT_CONNECTTIMEOUT => 6, CURLOPT_TIMEOUT => 12,
    CURLOPT_HTTPHEADER => ['Accept: application/json'], CURLOPT_FOLLOWLOCATION => 0]);
  $body = curl_exec($ch); $code = (int)curl_getinfo($ch, CURLINFO_HTTP_CODE); $err = curl_error($ch); curl_close($ch);
  $j = is_string($body) ? json_decode($body, true) : null;
  $ret = is_array($j) && isset($j['RetStatus']) && is_numeric($j['RetStatus']) ? (int)$j['RetStatus'] : -1; $val = is_array($j) && isset($j['Value']) && is_numeric($j['Value']) ? (int)$j['Value'] : 0;
  if ($kind === 'shared' && $val === 0 && is_string($body)) { $plain = trim(strip_tags($body)); if (preg_match('/^-?\d+$/', $plain)) $val = (int)$plain; }
  if ($code >= 200 && $code < 300 && (($kind === 'shared' && $val > 0) || ($kind !== 'shared' && $ret === 1 && $val > 0))) return ['ok' => true, 'error' => '', 'rec_id' => $val];
  $k = $c['api_key']; $fp = strlen($k) >= 8 ? substr($k, 0, 4) . '…' . substr($k, -4) : '(short)';
  rg_log('WARN', 'NationalPayamak(panel) ' . $kind . ' failed for ' . np_mask((string)$payload['to']) . ': HTTP ' . $code . ($err !== '' ? ' curl="' . $err . '"' : '') . ' RetStatus=' . ($ret === -1 ? '-' : $ret) . ' Value=' . (is_array($j) ? mb_substr((string)($j['Value'] ?? '-'), 0, 40) : '-') . ' status="' . mb_substr(is_array($j) ? (string)($j['StrRetStatus'] ?? '') : (string)$body, 0, 200) . '" user=' . np_mask((string)$c['username']) . ' key=' . $fp . ' endpoint=' . $h . ' cfg=' . (defined('RG_PRIVATE') ? RG_PRIVATE : '?') . '/config.php');
  return $fail('provider');
}
/** Send the OTP code with the approved pattern (shared service). Same result shape; error may also be 'pattern_not_configured'. */
function np_send_otp(string $to, string $code): array {
  $c = np_cfg();
  if (!np_configured()) return np_request('shared', ['to' => $to]);   // logs the problem and returns not_configured
  if ($c['otp_pattern_id'] === '' || !ctype_digit($c['otp_pattern_id'])) { rg_log('ERROR', 'NationalPayamak: NATIONALPAYAMAK_OTP_PATTERN_ID (nationalpayamak.otp_pattern_id) is not set or not numeric'); return ['ok' => false, 'error' => 'pattern_not_configured', 'rec_id' => 0]; }
  return np_request('shared', ['bodyId' => (int)$c['otp_pattern_id'], 'to' => $to, 'args' => [$code]]);
}
function sms_send(string $to, string $text): bool {
  global $CFG;
  if (!sms_enabled()) { rg_log('INFO', 'SMS skipped: driver "' . ($CFG['sms']['driver'] ?? '') . '" is off or not fully configured (nationalpayamak needs username, api_key and line)'); return false; }
  if (!preg_match('/^09\d{9}$/', $to)) { rg_log('INFO', 'SMS skipped: not a valid mobile number'); return false; }
  $s = $CFG['sms'];
  if ($s['driver'] === 'nationalpayamak') {
    $r = np_request('simple', ['from' => np_cfg()['line'], 'to' => $to, 'text' => $text]);
    if ($r['ok']) rg_log('INFO', 'NationalPayamak simple accepted for ' . np_mask($to) . ' recId=' . $r['rec_id'] . ' (provider accepted it; delivery is shown in the panel report)');
    return $r['ok'];
  }
  if ($s['driver'] === 'kavenegar') {
    $r = http_call('POST', 'https://api.kavenegar.com/v1/' . rawurlencode($s['kavenegar_key']) . '/sms/send.json', http_build_query(['receptor' => $to, 'message' => $text, 'sender' => $s['sender']]), ['Content-Type: application/x-www-form-urlencoded']);
    $ok = ($r['json']['return']['status'] ?? 0) === 200;
  } else {
    $url = str_replace(['{to}', '{text}'], [rawurlencode($to), rawurlencode($text)], $s['generic_url']);
    $r = http_call(strtoupper($s['generic_method'] ?? 'GET') === 'POST' ? 'POST' : 'GET', $url);
    $ok = $r['code'] >= 200 && $r['code'] < 300;
  }
  if (!$ok) rg_log('WARN', 'SMS failed: HTTP ' . $r['code'] . ' ' . $r['err']);
  return $ok;
}
function booking_vars(array $b): array { return ['{ref}' => $b['ref'], '{date}' => jdate($b['date']), '{time}' => hm((int)$b['start_min']), '{name}' => $b['name']]; }
function np_send_booking(string $to, string $ref): array {
  $c = np_cfg();
  if ($c['booking_pattern_id'] === '' || !ctype_digit($c['booking_pattern_id'])) { rg_log('ERROR', 'NationalPayamak: booking pattern id is not configured'); return ['ok' => false, 'error' => 'pattern_not_configured', 'rec_id' => 0]; }
  return np_request('shared', ['bodyId' => (int)$c['booking_pattern_id'], 'to' => $to, 'args' => [$ref]]);
}
function notify_booking(array $b, string $event): void {
  global $CFG;
  if ($event === 'created' && (($CFG['sms']['driver'] ?? '') === 'nationalpayamak')) {
    $r = np_send_booking($b['phone'], $b['ref']);
    if ($r['ok']) rg_log('INFO', 'NationalPayamak booking pattern accepted for ' . np_mask($b['phone']) . ' recId=' . $r['rec_id']);
  } elseif (isset($CFG['sms_text'][$event])) sms_send($b['phone'], strtr($CFG['sms_text'][$event], booking_vars($b)));
  else rg_log('INFO', 'SMS skipped: no sms_text.' . $event . ' in config.php');
  if ($event === 'created' && !empty($CFG['notify_email'])) {
    @mail($CFG['notify_email'], '=?UTF-8?B?' . base64_encode('Rayan Garden: new booking ' . $b['ref']) . '?=',
      "Ref: {$b['ref']}\nService: {$b['service']}\nDate: {$b['date']} (" . jdate($b['date']) . ")\nTime: " . hm((int)$b['start_min']) . '-' . hm((int)$b['end_min']) . "\nName: {$b['name']}\nPhone: {$b['phone']}\nNotes: {$b['notes']}\n",
      "Content-Type: text/plain; charset=UTF-8\r\n");
  }
}

// ------------------------------------------------------------ Google Calendar (OAuth2, real API calls)
function gcal_configured(): bool { global $CFG; return ($CFG['google']['client_id'] ?? '') !== '' && ($CFG['google']['client_secret'] ?? '') !== ''; }
function gcal_connected(): bool { return gcal_configured() && (bool)setting('google_refresh'); }
function gcal_redirect_uri(): string { global $CFG; return rtrim($CFG['site_url'], '/') . '/admin/?do=gcb'; }
function gcal_auth_url(string $state): string {
  global $CFG;
  return 'https://accounts.google.com/o/oauth2/v2/auth?' . http_build_query(['client_id' => $CFG['google']['client_id'], 'redirect_uri' => gcal_redirect_uri(), 'response_type' => 'code',
    'scope' => 'https://www.googleapis.com/auth/calendar.events', 'access_type' => 'offline', 'prompt' => 'consent', 'state' => $state]);
}
function gcal_exchange(string $code): bool {
  global $CFG;
  $r = http_call('POST', 'https://oauth2.googleapis.com/token', http_build_query(['code' => $code, 'client_id' => $CFG['google']['client_id'], 'client_secret' => $CFG['google']['client_secret'], 'redirect_uri' => gcal_redirect_uri(), 'grant_type' => 'authorization_code']), ['Content-Type: application/x-www-form-urlencoded']);
  if (empty($r['json']['refresh_token'])) { rg_log('WARN', 'Google token exchange failed: HTTP ' . $r['code']); return false; }
  set_setting('google_refresh', $r['json']['refresh_token']); return true;
}
function gcal_token(): ?string {
  global $CFG; if ((int)setting('google_at_exp') > time() + 60) return setting('google_at');
  $r = http_call('POST', 'https://oauth2.googleapis.com/token', http_build_query(['client_id' => $CFG['google']['client_id'], 'client_secret' => $CFG['google']['client_secret'], 'refresh_token' => setting('google_refresh'), 'grant_type' => 'refresh_token']), ['Content-Type: application/x-www-form-urlencoded']);
  if (empty($r['json']['access_token'])) { rg_log('WARN', 'Google refresh failed: HTTP ' . $r['code']); return null; }
  set_setting('google_at', $r['json']['access_token']); set_setting('google_at_exp', (string)(time() + (int)$r['json']['expires_in'])); return $r['json']['access_token'];
}
/** Make Google Calendar match this booking. Never throws; failures are only logged. */
function gcal_sync(int $id): void {
  global $CFG; if (!gcal_connected()) return;
  try {
    $q = db()->prepare('SELECT * FROM bookings WHERE id=?'); $q->execute([$id]); $b = $q->fetch(); if (!$b) return;
    $tok = gcal_token(); if (!$tok) return;
    $cal = rawurlencode($CFG['google']['calendar_id'] ?: 'primary'); $base = "https://www.googleapis.com/calendar/v3/calendars/$cal/events";
    $h = ['Authorization: Bearer ' . $tok, 'Content-Type: application/json'];
    if (!in_array($b['status'], ['confirmed', 'completed'], true)) {
      if ($b['gcal_id']) { http_call('DELETE', $base . '/' . rawurlencode($b['gcal_id']), null, $h); db()->prepare('UPDATE bookings SET gcal_id=NULL WHERE id=?')->execute([$id]); }
      return;
    }
    $s = service($b['service'], false);
    $ev = ['summary' => ($s['title_fa'] ?? $b['service']) . ' — ' . $b['name'], 'description' => 'Tel: ' . $b['phone'] . "\nRef: " . $b['ref'] . ($b['notes'] ? "\n" . $b['notes'] : ''),
      'start' => ['dateTime' => $b['date'] . 'T' . hm((int)$b['start_min']) . ':00+03:30', 'timeZone' => 'Asia/Tehran'],
      'end'   => ['dateTime' => $b['date'] . 'T' . hm((int)$b['end_min']) . ':00+03:30', 'timeZone' => 'Asia/Tehran']];
    if ((int)$b['end_min'] >= 1440) $ev['end']['dateTime'] = date('Y-m-d', strtotime($b['date'] . ' +1 day')) . 'T' . hm((int)$b['end_min'] - 1440) . ':00+03:30';
    $r = $b['gcal_id'] ? http_call('PATCH', $base . '/' . rawurlencode($b['gcal_id']), json_encode($ev), $h) : http_call('POST', $base, json_encode($ev), $h);
    if (!empty($r['json']['id'])) db()->prepare('UPDATE bookings SET gcal_id=? WHERE id=?')->execute([$r['json']['id'], $id]);
    else rg_log('WARN', 'Google event sync failed for ' . $b['ref'] . ': HTTP ' . $r['code']);
  } catch (Throwable $e) { rg_log('ERROR', 'gcal_sync: ' . $e->getMessage()); }
}

function zp_enabled(): bool { global $CFG; return ($CFG['zarinpal']['merchant_id'] ?? '') !== ''; }
