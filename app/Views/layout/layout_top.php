<?php
require_once __DIR__ . '/../../../api/helpers.php';
$currentUser = pageRequireLogin($requiredRoles ?? null);
$pageTitle = $pageTitle ?? 'SyncCare Watch Dashboard';
$activePage = $activePage ?? '';
?>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><?= e($pageTitle) ?> | SyncCare</title>
  <link rel="icon" href="public/assets/images/SyncCare.ico" sizes="any">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
  <script>
  if (localStorage.getItem('synccareSidebarCollapsed') === '1') {
    document.documentElement.classList.add('sidebar-collapsed');
  }
  </script>
  <link href="public/assets/css/style.css?v=20260429-ai" rel="stylesheet">
</head>
<body>
<div class="app-shell">
  <?php require __DIR__ . '/sidebar.php'; ?>
  <main class="main-content">
    <?php require __DIR__ . '/navbar.php'; ?>
    <div class="content-wrap">
