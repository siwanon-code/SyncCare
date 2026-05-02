<?php require_once dirname(__DIR__, 2) . '/api/helpers.php'; if (currentUser()) { header('Location: dashboard.php'); exit; } ?>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Login | SyncCare</title>
  <link rel="icon" href="public/assets/images/SyncCare.ico" sizes="any">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
  <link href="public/assets/css/style.css" rel="stylesheet">
</head>
<body class="login-page">
  <section class="login-card">
    <div class="brand login-brand"><i class="bi bi-heart-pulse-fill"></i><span>SyncCare Watch</span></div>
    <h1>Sign in</h1>
    <p>Smart watch monitoring telemedicine dashboard</p>
    <div class="alert alert-danger d-none" id="loginError"></div>
    <form id="loginForm">
      <label class="form-label">Email</label>
      <input class="form-control" name="email" type="email" value="admin@synccare.local" required>
      <label class="form-label mt-3">Password</label>
      <input class="form-control" name="password" type="password" value="admin123" required>
      <button class="btn btn-primary w-100 mt-4" type="submit"><i class="bi bi-box-arrow-in-right"></i> Login</button>
    </form>
    <div class="demo-accounts">
      <strong>Demo accounts</strong>
      <span>admin@synccare.local / admin123</span>
      <span>doctor@synccare.local / doctor123</span>
      <span>nurse@synccare.local / nurse123</span>
      <span>patient@synccare.local / patient123</span>
    </div>
  </section>
  <script>window.SyncCareCsrfToken = <?= json_encode($_SESSION['csrf_token'] ?? '') ?>;</script>
  <script src="public/assets/js/api.js"></script>
  <script>
  document.getElementById('loginForm').addEventListener('submit', async (event) => {
    event.preventDefault();
    const data = Object.fromEntries(new FormData(event.target).entries());
    const res = await apiPost('api/login.php', data);
    if (res.success) location.href = 'dashboard.php';
    else {
      const err = document.getElementById('loginError');
      err.textContent = res.message || 'Login failed';
      err.classList.remove('d-none');
    }
  });
  </script>
</body>
</html>
