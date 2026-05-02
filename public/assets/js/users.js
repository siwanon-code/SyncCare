let loadedUsers = [];

function roleIcon(role) {
  return {
    admin: 'bi-shield-lock',
    doctor: 'bi-person-vcard',
    nurse: 'bi-person-hearts',
    patient: 'bi-person'
  }[role] || 'bi-person-circle';
}

function roleTone(role) {
  return {
    admin: 'role-admin',
    doctor: 'role-doctor',
    nurse: 'role-nurse',
    patient: 'role-patient'
  }[role] || 'role-user';
}

function initials(name) {
  return String(name || 'U').split(' ').filter(Boolean).map(part => part[0]).join('').slice(0, 2).toUpperCase();
}

function renderUserSummary(rows) {
  const count = key => rows.filter(user => user.role === key).length;
  const active = rows.filter(user => user.status === 'active').length;
  const inactive = rows.filter(user => user.status === 'inactive').length;
  document.getElementById('userSummary').innerHTML = [
    ['All Users', rows.length, 'bi-people', 'blue'],
    ['Active', active, 'bi-check-circle', 'green'],
    ['Inactive', inactive, 'bi-slash-circle', 'yellow'],
    ['Doctors', count('doctor'), 'bi-person-vcard', 'blue'],
    ['Nurses', count('nurse'), 'bi-person-hearts', 'green'],
    ['Patients', count('patient'), 'bi-person', 'blue'],
    ['Admins', count('admin'), 'bi-shield-lock', 'red']
  ].map(item => `<article class="card-soft user-summary-card tone-${item[3]}">
    <span><i class="bi ${item[2]}"></i></span>
    <div><small>${item[0]}</small><strong>${item[1]}</strong></div>
  </article>`).join('');
}

function userCard(user) {
  const code = user.patient_code || user.staff_code || '';
  const meta = user.department || user.risk_level || code || 'SyncCare account';
  const statusClass = user.status === 'active' ? 'connected' : 'yellow';
  return `<article class="card-soft user-card ${roleTone(user.role)}">
    <div class="user-card-head">
      <span class="user-avatar">${esc(initials(user.full_name))}</span>
      <div>
        <h3>${esc(user.full_name || 'Unnamed User')}</h3>
        <p>${esc(user.email || '')}</p>
      </div>
      <span class="status-pill ${statusClass}">${esc(user.status || '')}</span>
    </div>
    <div class="user-role-row">
      <span class="role-chip ${roleTone(user.role)}"><i class="bi ${roleIcon(user.role)}"></i>${esc(user.role)}</span>
      <span>${esc(meta)}</span>
    </div>
    <div class="user-meta-grid">
      <div><small>Phone</small><strong>${esc(user.phone || '--')}</strong></div>
      <div><small>Code</small><strong>${esc(code || '--')}</strong></div>
      <div><small>Created</small><strong>${fmtTime(user.created_at)}</strong></div>
      <div><small>Last Login</small><strong>${fmtTime(user.last_login_at)}</strong></div>
    </div>
    <div class="user-card-actions">
      <button class="btn btn-sm btn-outline-primary" onclick="openEditUser(${user.id})"><i class="bi bi-pencil-square"></i> Edit</button>
      <button class="btn btn-sm btn-outline-warning" onclick="resetPass(${user.id})"><i class="bi bi-key"></i> Reset</button>
      <button class="btn btn-sm btn-outline-danger" onclick="deactivate(${user.id})"><i class="bi bi-slash-circle"></i> Deactivate</button>
    </div>
  </article>`;
}

async function loadUsers() {
  const q = new URLSearchParams();
  ['userSearch', 'roleFilter', 'statusFilter'].forEach(id => {
    const el = document.getElementById(id);
    if (el?.value) q.set(id === 'userSearch' ? 'q' : id.replace('Filter', ''), el.value);
  });
  const res = await apiGet('api/admin/users.php?' + q);
  loadedUsers = res.users || [];
  renderUserSummary(loadedUsers);
  document.getElementById('usersBody').innerHTML = loadedUsers.length
    ? loadedUsers.map(userCard).join('')
    : '<article class="card-soft empty-state"><i class="bi bi-search"></i><strong>No users found</strong><span>Try changing filters or search keywords.</span></article>';
}

function openEditUser(userId) {
  const user = loadedUsers.find(item => Number(item.id) === Number(userId));
  if (!user) return;
  document.getElementById('editUserId').value = user.id;
  document.getElementById('editFullName').value = user.full_name || '';
  document.getElementById('editEmail').value = user.email || '';
  document.getElementById('editPhone').value = user.phone || '';
  document.getElementById('editRole').value = user.role || 'patient';
  document.getElementById('editStatus').value = user.status || 'active';
  bootstrap.Modal.getOrCreateInstance(document.getElementById('editUserModal')).show();
}

async function saveEditedUser(event) {
  event.preventDefault();
  const form = event.currentTarget;
  const button = form.querySelector('button[type="submit"]');
  const data = Object.fromEntries(new FormData(form).entries());
  data.action = 'update';
  data.id = Number(data.id);
  button.disabled = true;
  const res = await apiPost('api/admin/users.php', data);
  button.disabled = false;
  showToast(res.message || 'Updated', res.success ? 'success' : 'danger');
  if (res.success) {
    bootstrap.Modal.getOrCreateInstance(document.getElementById('editUserModal')).hide();
    loadUsers();
  }
}

async function resetPass(userId) {
  const p = prompt('New password (min 6 characters)');
  if (!p) return;
  const res = await apiPost('api/admin/reset_password.php', { user_id: userId, new_password: p });
  showToast(res.message || 'Done', res.success ? 'success' : 'danger');
}

async function deactivate(userId) {
  if (!confirm('Deactivate this account?')) return;
  const res = await apiPost('api/admin/deactivate_user.php', { user_id: userId });
  showToast(res.message || 'Done', res.success ? 'success' : 'danger');
  loadUsers();
}

document.addEventListener('DOMContentLoaded', () => {
  loadUsers();
  document.getElementById('editUserForm')?.addEventListener('submit', saveEditedUser);
  ['userSearch', 'roleFilter', 'statusFilter'].forEach(id => document.getElementById(id)?.addEventListener('input', loadUsers));
});
