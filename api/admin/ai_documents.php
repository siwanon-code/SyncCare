<?php
declare(strict_types=1);

require_once __DIR__ . '/../../app/bootstrap.php';

$controller = new App\Controllers\AiController();
($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'GET' ? $controller->documents() : $controller->uploadDocument();
