<?php
require __DIR__ . '/lib.php';
header('X-Robots-Tag: noindex');
$date = (string)($_GET['date'] ?? ''); $svc = service((string)($_GET['service'] ?? ''));
if (!$svc || !date_ok($date)) json_out(['ok' => false, 'error' => 'bad'], 400);
$dur = (int)$svc['dur']; $db = db(); $min = min_start($date); $slots = [];
foreach (day_starts() as $s) $slots[] = ['t' => hm($s), 'free' => $s >= $min && is_free($db, $date, $s, $s + $dur)];
json_out(['ok' => true, 'date' => $date, 'duration' => $dur, 'slots' => $slots]);
