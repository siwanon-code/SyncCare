      <footer class="app-footer">
        Created by Siwanon Khamchana. This project is a part of MN637 Software Development and Applications.
      </footer>
    </div>
  </main>
</div>
<div class="toast-container position-fixed bottom-0 end-0 p-3" id="toastContainer"></div>
<section class="ai-chat-widget" id="aiChatWidget" aria-live="polite">
  <button class="ai-chat-toggle" id="aiChatToggle" type="button" aria-label="Open SyncCare AI chat">
    <i class="bi bi-stars"></i>
  </button>
  <div class="ai-chat-panel" id="aiChatPanel" hidden>
    <div class="ai-chat-head">
      <div>
        <strong>SyncCare AI</strong>
        <span>Local-first assistant</span>
      </div>
      <button class="btn-icon" id="aiChatClose" type="button" aria-label="Close chat"><i class="bi bi-x-lg"></i></button>
    </div>
    <div class="ai-chat-body" id="aiChatMessages"></div>
    <form class="ai-chat-form" id="aiChatForm">
      <textarea id="aiChatInput" rows="1" placeholder="ถามข้อมูลในระบบหรือคู่มือ..." required></textarea>
      <button type="submit" aria-label="Send message"><i class="bi bi-send-fill"></i></button>
    </form>
  </div>
</section>
<script>
window.SyncCareUser = <?= json_encode($currentUser, JSON_UNESCAPED_UNICODE) ?>;
window.SyncCareCsrfToken = <?= json_encode($_SESSION['csrf_token'] ?? '') ?>;
document.addEventListener('DOMContentLoaded', function () {
  const toggle = document.getElementById('sidebarToggle');
  if (!toggle) return;
  const syncIcon = () => {
    const icon = toggle.querySelector('i');
    if (!icon) return;
    icon.className = document.documentElement.classList.contains('sidebar-collapsed')
      ? 'bi bi-layout-sidebar'
      : 'bi bi-layout-sidebar-inset';
  };
  toggle.addEventListener('click', function () {
    document.documentElement.classList.toggle('sidebar-collapsed');
    localStorage.setItem(
      'synccareSidebarCollapsed',
      document.documentElement.classList.contains('sidebar-collapsed') ? '1' : '0'
    );
    syncIcon();
  });
  syncIcon();
});
</script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
<script src="public/assets/js/api.js"></script>
<script src="public/assets/js/ai-chat-widget.js?v=20260429-ai"></script>
<script src="public/assets/js/telemedicine-notifications.js?v=20260428-callnotify"></script>
<?php foreach (($pageScripts ?? []) as $script): ?>
<script src="<?= e($script) ?>"></script>
<?php endforeach; ?>
</body>
</html>
