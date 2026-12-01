<?php
// Copy to rg-private/config.php on a non-public server and fill values there.
// Never commit the real config.php, credentials, database, logs, or backups.
return [
  'timezone' => 'Asia/Tehran', 'site_url' => 'https://rayangarden.com',
  'open' => '06:00', 'close' => '20:00', 'step' => 30, 'buffer_min' => 0,
  'lead_min' => 120, 'days_ahead' => 120, 'hold_hours' => 24, 'otp_required' => false,
  'seed_services' => [],
  'sms' => ['driver' => 'off'],
  'nationalpayamak' => [
    // Provide username, API key and service line through the server secret store.
    'username' => '', 'api_key' => '', 'line' => '',
    'booking_pattern_id' => '599698',
    'pattern_url' => 'https://api.payamak-panel.com/post/Send.asmx/SendByBaseNumber2',
  ],
  'sms_text' => ['created' => 'Rayan Garden: booking {ref}'],
  'notify_email' => '', 'google' => ['client_id' => '', 'client_secret' => '', 'calendar_id' => ''],
  'zarinpal' => ['merchant_id' => '', 'sandbox' => true],
  'setup_code' => '',
];
