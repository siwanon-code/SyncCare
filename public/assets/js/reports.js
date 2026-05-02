let reportChart;

function avg(rows, key) {
  const values = rows.map(row => Number(row[key])).filter(Number.isFinite);
  if (!values.length) return null;
  return values.reduce((sum, value) => sum + value, 0) / values.length;
}

function minMax(rows, key) {
  const values = rows.map(row => Number(row[key])).filter(Number.isFinite);
  if (!values.length) return ['--', '--'];
  return [Math.min(...values), Math.max(...values)];
}

function reportRisk(row) {
  const hr = Number(row.heart_rate);
  const spo2 = Number(row.spo2);
  const temp = Number(row.temperature);
  if (hr < 50 || hr > 120 || spo2 < 90 || temp > 38) return 'red';
  if ((hr >= 50 && hr <= 59) || (hr >= 101 && hr <= 120) || (spo2 >= 90 && spo2 <= 94) || (temp >= 37.6 && temp <= 38)) return 'yellow';
  return 'green';
}

function summaryCard(label, value, unit, icon, color, subtext) {
  return `<article class="card-soft report-summary-card ${color}">
    <span class="summary-icon"><i class="bi ${icon}"></i></span>
    <div>
      <small>${label}</small>
      <strong>${value}<span>${unit}</span></strong>
      <em>${subtext}</em>
    </div>
  </article>`;
}

function renderSummary(rows) {
  const hrAvg = avg(rows, 'heart_rate');
  const spo2Avg = avg(rows, 'spo2');
  const tempAvg = avg(rows, 'temperature');
  const batteryAvg = avg(rows, 'battery_level');
  const redCount = rows.filter(row => reportRisk(row) === 'red').length;
  const yellowCount = rows.filter(row => reportRisk(row) === 'yellow').length;
  const [hrMin, hrMax] = minMax(rows, 'heart_rate');
  const [spo2Min, spo2Max] = minMax(rows, 'spo2');
  const [tempMin, tempMax] = minMax(rows, 'temperature');

  document.getElementById('reportSummary').innerHTML = [
    summaryCard('Avg Heart Rate', hrAvg ? Math.round(hrAvg) : '--', ' bpm', 'bi-heart-pulse', 'heart', `Range ${hrMin}-${hrMax}`),
    summaryCard('Avg SpO2', spo2Avg ? Math.round(spo2Avg) : '--', '%', 'bi-droplet', 'spo2', `Range ${spo2Min}-${spo2Max}`),
    summaryCard('Avg Temperature', tempAvg ? tempAvg.toFixed(1) : '--', ' C', 'bi-thermometer-half', 'temp', `Range ${tempMin}-${tempMax}`),
    summaryCard('Avg Battery', batteryAvg ? Math.round(batteryAvg) : '--', '%', 'bi-battery-charging', 'battery', 'Device health'),
    summaryCard('Warnings', yellowCount, '', 'bi-exclamation-circle', 'warn', `${redCount} critical records`)
  ].join('');

  const status = document.getElementById('reportStatus');
  if (redCount > 0) {
    status.className = 'status-pill red';
    status.textContent = 'Critical';
  } else if (yellowCount > 0) {
    status.className = 'status-pill yellow';
    status.textContent = 'Review';
  } else {
    status.className = 'status-pill green';
    status.textContent = 'Normal';
  }

  document.getElementById('reportInsights').innerHTML = rows.length ? `
    <div class="insight-row"><i class="bi bi-check-circle"></i><div><strong>${rows.length} vital records</strong><span>Available for this date range.</span></div></div>
    <div class="insight-row"><i class="bi bi-activity"></i><div><strong>${Math.round(hrAvg || 0)} bpm average HR</strong><span>Normal range target: 60-100 bpm.</span></div></div>
    <div class="insight-row"><i class="bi bi-droplet"></i><div><strong>${Math.round(spo2Avg || 0)}% average SpO2</strong><span>Normal range target: 95% and above.</span></div></div>
    <div class="insight-row"><i class="bi bi-shield-check"></i><div><strong>${redCount + yellowCount} records need attention</strong><span>Calculated from SyncCare MVP thresholds.</span></div></div>
  ` : '<p class="muted">No insights available for this range.</p>';
}

function renderTable(rows) {
  document.getElementById('reportBody').innerHTML = rows.length ? rows.map(row => {
    const risk = reportRisk(row);
    return `<tr>
      <td>${fmtTime(row.recorded_at)}</td>
      <td><strong>${row.heart_rate}</strong> bpm</td>
      <td><strong>${row.spo2}</strong>%</td>
      <td><strong>${row.temperature}</strong> C</td>
      <td>${row.battery_level}%</td>
      <td><span class="motion-pill">${esc(row.motion_level)}</span></td>
      <td><span class="status-pill ${risk}">${risk === 'green' ? 'Normal' : risk}</span></td>
    </tr>`;
  }).join('') : '<tr><td colspan="7">No data for selected range.</td></tr>';
}

function renderChart(rows) {
  const ctx = document.getElementById('reportChart');
  if (reportChart) reportChart.destroy();
  reportChart = new Chart(ctx, {
    type: 'line',
    data: {
      labels: rows.map(row => fmtTime(row.recorded_at)),
      datasets: [
        { label: 'Heart Rate', data: rows.map(row => row.heart_rate), borderColor: '#ef4444', backgroundColor: '#ef444422', yAxisID: 'vitals', tension: .35, fill: false },
        { label: 'SpO2', data: rows.map(row => row.spo2), borderColor: '#0d6efd', backgroundColor: '#0d6efd22', yAxisID: 'vitals', tension: .35, fill: false },
        { label: 'Temperature', data: rows.map(row => row.temperature), borderColor: '#f59e0b', backgroundColor: '#f59e0b22', yAxisID: 'temp', tension: .35, fill: false }
      ]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      interaction: { mode: 'index', intersect: false },
      plugins: { legend: { labels: { usePointStyle: true, boxWidth: 8 } } },
      scales: {
        x: { grid: { display: false } },
        vitals: { position: 'left', suggestedMin: 40, suggestedMax: 110 },
        temp: { position: 'right', suggestedMin: 35, suggestedMax: 39, grid: { drawOnChartArea: false } }
      }
    }
  });
}

function setQuickRange(range) {
  const today = new Date();
  const from = new Date(today);
  if (range === '1d') from.setDate(today.getDate() - 1);
  if (range === '7d') from.setDate(today.getDate() - 7);
  if (range === '30d') from.setDate(today.getDate() - 30);
  document.getElementById('dateTo').value = today.toISOString().slice(0, 10);
  document.getElementById('dateFrom').value = from.toISOString().slice(0, 10);
  loadReport();
}

async function initReports() {
  const today = new Date().toISOString().slice(0, 10);
  document.getElementById('dateTo').value = today;
  document.getElementById('dateFrom').value = new Date(Date.now() - 7 * 864e5).toISOString().slice(0, 10);
  await loadReport();
}

async function loadReport() {
  const select = document.getElementById('reportPatient');
  let id = select.value;
  const from = document.getElementById('dateFrom').value;
  const to = document.getElementById('dateTo').value;
  const q = new URLSearchParams({ from, to });
  if (id) q.set('patient_id', id);

  const res = await apiGet('api/reports.php?' + q.toString());
  if (!res.success) {
    showToast(res.message || 'Cannot load report', 'danger');
    return;
  }

  if (!id) {
    select.innerHTML = (res.patients || []).map(p => `<option value="${p.id}">${esc(p.full_name)} - ${esc(p.patient_code)}</option>`).join('');
    id = select.value;
  }

  const selectedText = select.options[select.selectedIndex]?.text || 'Selected patient';
  const rows = res.history || [];
  document.getElementById('reportRangeLabel').textContent = `${from} to ${to}`;
  document.getElementById('reportPointCount').textContent = `${rows.length} records - ${selectedText}`;

  renderSummary(rows);
  renderTable(rows);
  renderChart(rows);
}

document.addEventListener('DOMContentLoaded', () => {
  initReports();
  document.getElementById('reportForm').addEventListener('submit', event => {
    event.preventDefault();
    loadReport();
  });
  document.getElementById('reportPatient').addEventListener('change', loadReport);
  document.querySelectorAll('[data-range]').forEach(btn => btn.addEventListener('click', () => setQuickRange(btn.dataset.range)));
  document.getElementById('printReportBtn').addEventListener('click', () => window.print());
});
