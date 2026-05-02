<?php
require_once dirname(__DIR__, 2) . '/api/helpers.php';
header('Location: ' . (currentUser() ? 'dashboard.php' : 'login.php'));
exit;
