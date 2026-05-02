<?php $pageTitle='Settings'; $activePage='settings'; require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php'; ?>
<section class="app-page-hero settings-hero"><div><span class="eyebrow">Workspace</span><h2>Settings</h2><p>Review account information and system configuration available to your role.</p></div></section>
<section class="settings-grid">
  <article class="card-soft profile-settings-card"><span class="avatar-xl"><?= e(strtoupper(substr($currentUser['full_name'] ?? 'U', 0, 1))) ?></span><div><h3>Profile</h3><p><strong><?= e($currentUser['full_name']) ?></strong></p><p><?= e($currentUser['email']) ?></p><span class="status-pill connected"><?= e($currentUser['role']) ?></span></div></article>
  <article class="card-soft settings-panel"><h3><?= $currentUser['role'] === 'admin' ? 'System Settings' : 'Account Settings' ?></h3><?php if ($currentUser['role'] === 'admin'): ?><div class="settings-row"><span>Device API Key</span><code>synccare-device-key-2026</code></div><div class="settings-row"><span>Polling interval</span><strong>5 seconds</strong></div><?php else: ?><p class="muted">System settings are managed by administrators.</p><?php endif; ?><a class="btn btn-outline-danger" href="logout.php"><i class="bi bi-box-arrow-right"></i> Logout</a></article>
</section>
<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>
