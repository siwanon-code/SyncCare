<?php
require_once dirname(__DIR__, 2) . '/api/helpers.php';
if ($user = currentUser()) {
    require_once dirname(__DIR__, 2) . '/api/db.php';
    auditLog($pdo, (int)$user['id'], 'logout', 'User logged out');
}
session_destroy();
header('Location: login.php');
exit;
