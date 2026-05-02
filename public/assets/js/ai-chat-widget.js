(function () {
  const widget = document.getElementById('aiChatWidget');
  if (!widget || !window.SyncCareUser) return;

  const toggle = document.getElementById('aiChatToggle');
  const panel = document.getElementById('aiChatPanel');
  const close = document.getElementById('aiChatClose');
  const body = document.getElementById('aiChatMessages');
  const form = document.getElementById('aiChatForm');
  const input = document.getElementById('aiChatInput');
  let historyLoaded = false;
  let sending = false;

  const labels = {
    local: 'Local Docs',
    system: 'System',
    huggingface: 'Hugging Face',
    hybrid: 'Hybrid'
  };

  function openPanel() {
    panel.hidden = false;
    widget.classList.add('open');
    input.focus();
    if (!historyLoaded) loadHistory();
  }

  function closePanel() {
    widget.classList.remove('open');
    panel.hidden = true;
  }

  function messageHtml(role, text, source) {
    const badge = source ? `<span class="ai-source">${esc(labels[source] || source)}</span>` : '';
    return `<div class="ai-msg ${role}">
      <div class="ai-msg-bubble">${esc(text).replace(/\n/g, '<br>')}${badge}</div>
    </div>`;
  }

  function append(role, text, source) {
    body.insertAdjacentHTML('beforeend', messageHtml(role, text, source));
    body.scrollTop = body.scrollHeight;
  }

  function setBusy(value) {
    sending = value;
    form.classList.toggle('is-busy', value);
    form.querySelector('button').disabled = value;
    input.disabled = value;
  }

  async function loadHistory() {
    historyLoaded = true;
    body.innerHTML = `<div class="ai-welcome">
      <strong>สวัสดีครับ</strong>
      <span>ถามข้อมูลสุขภาพ ข้อมูลผู้ป่วยตามสิทธิ์ หรือเอกสารที่ Admin อัปโหลดได้เลย</span>
    </div>`;
    const res = await apiGet('api/ai_history.php');
    if (!res.success) return;
    [...(res.history || [])].reverse().slice(-8).forEach(row => {
      append('user', row.question);
      append('bot', row.answer, row.source_type);
    });
  }

  form.addEventListener('submit', async function (event) {
    event.preventDefault();
    const message = input.value.trim();
    if (!message || sending) return;
    input.value = '';
    append('user', message);
    append('bot typing', 'กำลังค้นจากข้อมูลในระบบ...');
    setBusy(true);
    const res = await apiPost('api/ai_chat.php', { message });
    const typing = body.querySelector('.ai-msg.typing');
    if (typing) typing.remove();
    setBusy(false);
    if (res.success) {
      append('bot', res.answer || 'ไม่มีคำตอบ', res.source_type);
      return;
    }
    if (res.message === 'Authentication required') {
      location.href = 'login.php';
      return;
    }
    append('bot', res.message || 'ไม่สามารถตอบคำถามได้ในขณะนี้', 'system');
  });

  input.addEventListener('input', function () {
    input.style.height = 'auto';
    input.style.height = Math.min(input.scrollHeight, 96) + 'px';
  });

  input.addEventListener('keydown', function (event) {
    if (event.key !== 'Enter' || event.shiftKey || event.isComposing) return;
    event.preventDefault();
    form.requestSubmit();
  });

  toggle.addEventListener('click', openPanel);
  close.addEventListener('click', closePanel);
})();
