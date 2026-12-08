<?php
// Shared config: starts the session (once) and holds the portal accounts.
if (session_status() === PHP_SESSION_NONE) {
    session_start([
        'cookie_httponly' => true,
        'cookie_samesite' => 'Lax',
    ]);
}

// Portal accounts are generated randomly each time the lab starts (see
// ssh/plant-portal.sh). Only password hashes are stored, in a shared volume.
$LAB_DIR = getenv('LAB_DIR') ?: '/lab';
$users = [];
foreach (@file($LAB_DIR . '/hashes.txt', FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) ?: [] as $line) {
    [$name, $hash] = array_pad(explode(':', $line, 2), 2, '');
    if ($name !== '' && $hash !== '') { $users[$name] = $hash; }
}
