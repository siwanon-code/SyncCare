<?php
declare(strict_types=1);
require_once __DIR__ . '/../app/bootstrap.php';
$controller = new App\Controllers\UserController();
($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'GET' ? $controller->index() : $controller->save();
