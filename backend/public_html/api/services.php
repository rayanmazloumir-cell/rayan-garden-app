<?php
require __DIR__ . '/lib.php';
$out = [];
foreach (db()->query('SELECT * FROM services WHERE active=1 ORDER BY sort,id') as $s)
  $out[] = ['id' => $s['id'], 'fa' => $s['title_fa'], 'en' => $s['title_en'], 'hint_fa' => $s['hint_fa'], 'hint_en' => $s['hint_en'], 'dur' => (int)$s['dur'], 'price' => (int)$s['price'], 'deposit' => (int)$s['deposit']];
json_out(['ok' => true, 'services' => $out, 'gateway' => zp_enabled()]);
