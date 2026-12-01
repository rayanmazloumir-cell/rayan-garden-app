<?php
// Private folder (config, database, logs, backups) lives OUTSIDE public_html, next to it.
// Default: the folder "rg-private" beside public_html. Change only if you put it elsewhere.
if (!defined('RG_PRIVATE')) define('RG_PRIVATE', rtrim(getenv('RG_PRIVATE') ?: dirname(__DIR__, 2) . '/rg-private', '/'));
