<?php $requiredRoles=['admin']; $pageTitle='Users'; $activePage='users'; $pageScripts=['public/assets/js/users.js?v=20260429-users-ui']; require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php'; ?>
<section class="app-page-hero users-hero">
  <div><span class="eyebrow">Administration</span><h2>User Directory</h2><p>Manage accounts across patient, nurse, doctor and admin roles with clear status and permission context.</p></div>
  <div class="user-hero-actions">
    <a class="btn btn-light" href="patient-form.php"><i class="bi bi-person-plus"></i> Patient</a>
    <a class="btn btn-light" href="doctor-form.php"><i class="bi bi-person-plus-fill"></i> Doctor</a>
    <a class="btn btn-light" href="nurse-form.php"><i class="bi bi-person-plus"></i> Nurse</a>
  </div>
</section>
<section class="user-summary-grid" id="userSummary"></section>
<article class="card-soft filter-card user-filter-card">
  <div class="toolbar filter-toolbar">
    <input id="userSearch" class="form-control" placeholder="Search name, email, phone or code">
    <select id="roleFilter" class="form-select"><option value="">All roles</option><option value="patient">Patient</option><option value="nurse">Nurse</option><option value="doctor">Doctor</option><option value="admin">Admin</option></select>
    <select id="statusFilter" class="form-select"><option value="">All statuses</option><option value="active">Active</option><option value="inactive">Inactive</option></select>
  </div>
</article>
<section class="user-directory-grid" id="usersBody"></section>
<div class="modal fade" id="editUserModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <form class="modal-content user-edit-modal" id="editUserForm">
      <div class="modal-header">
        <div>
          <h5 class="modal-title">Edit User</h5>
          <small class="muted">Update account basics and role.</small>
        </div>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <div class="modal-body">
        <input type="hidden" name="id" id="editUserId">
        <div class="mb-3"><label class="form-label">Full Name</label><input class="form-control" name="full_name" id="editFullName" required></div>
        <div class="mb-3"><label class="form-label">Email</label><input class="form-control" type="email" name="email" id="editEmail" required></div>
        <div class="mb-3"><label class="form-label">Phone</label><input class="form-control" name="phone" id="editPhone"></div>
        <div class="row g-3">
          <div class="col-md-6"><label class="form-label">Role</label><select class="form-select" name="role" id="editRole"><option value="patient">Patient</option><option value="nurse">Nurse</option><option value="doctor">Doctor</option><option value="admin">Admin</option></select></div>
          <div class="col-md-6"><label class="form-label">Status</label><select class="form-select" name="status" id="editStatus"><option value="active">Active</option><option value="inactive">Inactive</option></select></div>
        </div>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
        <button type="submit" class="btn btn-primary"><i class="bi bi-check2-circle"></i> Save Changes</button>
      </div>
    </form>
  </div>
</div>
<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>
