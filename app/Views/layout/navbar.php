<header class="topbar">
  <div class="topbar-title">
    <button class="icon-btn sidebar-toggle" id="sidebarToggle" type="button" title="Toggle sidebar" aria-label="Toggle sidebar">
      <i class="bi bi-layout-sidebar-inset"></i>
    </button>
    <div>
    <h1><?= e($pageTitle) ?></h1>
    <p>Realtime smart watch monitoring and telemedicine workspace</p>
    </div>
  </div>
  <div class="topbar-actions">
    <div class="search-box"><i class="bi bi-search"></i><input type="search" placeholder="Search patients, devices"></div>
    <button class="icon-btn" type="button" title="Notifications"><i class="bi bi-bell"></i></button>
    <div class="user-chip">
      <span class="avatar-mini"><?= e(strtoupper(substr($currentUser['full_name'] ?? 'U', 0, 1))) ?></span>
      <span><strong><?= e($currentUser['full_name'] ?? '') ?></strong><small><?= e($currentUser['role'] ?? '') ?></small></span>
    </div>
  </div>
</header>
