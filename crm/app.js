const DEFAULT_API = location.pathname.startsWith('/crm')
  ? `${location.origin}/api/v1`
  : 'https://welearn-app-ehjs.onrender.com/api/v1';

let apiBase = localStorage.getItem('welearn-crm-api') || DEFAULT_API;
let state = {
  profile: null,
  courses: [],
  sessions: [],
  questions: [],
  progress: null,
  courseFilter: 'All',
  courseSearch: '',
  qaFilter: 'all',
  activeReplyQuestionId: null,
};

// Light-dismiss fallback for <dialog closedby="any"> in Safari
if (!('closedBy' in HTMLDialogElement.prototype)) {
  const outside = (e, dialog) => {
    const r = dialog.getBoundingClientRect();
    return e.clientX < r.left || e.clientX > r.right || e.clientY < r.top || e.clientY > r.bottom;
  };
  for (const dialog of document.querySelectorAll('dialog[closedby="any"]')) {
    let pressedOutside = false;
    dialog.addEventListener('pointerdown', (e) => { pressedOutside = outside(e, dialog); });
    dialog.addEventListener('pointerup', (e) => { if (pressedOutside && outside(e, dialog)) dialog.close(); });
  }
}

const el = (id) => document.getElementById(id);
function showToast(msg) {
  const t = el('toast');
  t.textContent = msg;
  t.classList.add('show');
  clearTimeout(showToast._timer);
  showToast._timer = setTimeout(() => t.classList.remove('show'), 2600);
}

async function api(path, options = {}) {
  const res = await fetch(`${apiBase}${path}`, {
    headers: { 'Content-Type': 'application/json', ...(options.headers || {}) },
    ...options,
  });
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  return res.json();
}

function escapeHtml(s) {
  return String(s ?? '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
}

async function loadAll() {
  try {
    const health = await api('/health');
    el('status-dot').className = 'status-dot online';
    el('status-label').textContent = 'API Connected';
    el('status-mode').textContent = `Mode: ${health.databaseMode}`;

    const [profile, courses, sessions, questions, progress] = await Promise.all([
      api('/profile'),
      api('/courses'),
      api('/sessions'),
      api('/questions'),
      api('/progress'),
    ]);
    state.profile = profile;
    state.courses = courses;
    state.sessions = sessions;
    state.questions = questions;
    state.progress = progress;
    renderAll();
  } catch (err) {
    el('status-dot').className = 'status-dot offline';
    el('status-label').textContent = 'API Unreachable';
    el('status-mode').textContent = err.message;
    showToast('Could not reach backend API. Check Settings.');
  }
}

function renderAll() {
  renderOverview();
  renderCourses();
  renderLearners();
  renderCommunity();
  renderCertificates();
}

function renderOverview() {
  const p = state.profile;
  const prog = state.progress;
  const featuredCount = state.courses.filter((c) => c.featured).length;
  const solvedCount = state.questions.filter((q) => q.solved).length;

  el('kpi-courses').textContent = state.courses.length;
  el('kpi-featured').textContent = `${featuredCount} featured`;
  el('kpi-streak').textContent = `${p?.streakDays ?? 0} days`;
  const mins = p?.totalWeeklyMinutes ?? 0;
  el('kpi-minutes').textContent = `${mins} min`;
  el('kpi-questions').textContent = state.questions.length;
  el('kpi-solved').textContent = `${solvedCount} solved`;

  const hrs = Math.floor(mins / 60);
  const rem = mins % 60;
  el('chart-total-label').textContent = hrs > 0 ? `${hrs} h ${rem} min` : `${rem} min`;

  const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  const weekly = p?.weeklyMinutes ?? [0, 0, 0, 0, 0, 0, 0];
  const max = Math.max(30, ...weekly);
  el('weekly-chart').innerHTML = weekly
    .map((m, i) => `
      <div class="bar-col">
        <span class="bar-val">${m > 0 ? m : ''}</span>
        <div class="bar-fill ${i === 5 ? 'today' : ''}" style="height:${Math.max(6, Math.round((m / max) * 125))}px"></div>
        <span class="bar-day">${days[i]}</span>
      </div>`)
    .join('');

  const milestones = prog?.milestones ?? [];
  el('milestone-list').innerHTML = milestones.length
    ? milestones
        .map(
          (m) => `
        <div class="milestone-item">
          <div class="milestone-top">
            <span>${escapeHtml(m.title)}</span>
            <span>${m.percent}%</span>
          </div>
          <div class="progress-track">
            <div class="progress-fill ${m.percent >= 100 ? 'done' : ''}" style="width:${m.percent}%"></div>
          </div>
        </div>`
        )
        .join('')
    : '<p class="muted">No enrolled courses yet.</p>';
}

function renderCourses() {
  const q = state.courseSearch.toLowerCase();
  const rows = state.courses.filter((c) => {
    const catOk = state.courseFilter === 'All' || c.category === state.courseFilter;
    const searchOk =
      !q ||
      c.title.toLowerCase().includes(q) ||
      c.category.toLowerCase().includes(q) ||
      c.instructor?.name?.toLowerCase().includes(q);
    return catOk && searchOk;
  });

  el('courses-tbody').innerHTML = rows.length
    ? rows
        .map((c) => {
          const pct = c.totalLessons ? Math.round((c.completedLessons / c.totalLessons) * 100) : 0;
          return `
          <tr>
            <th>${escapeHtml(c.title)}</th>
            <td data-label="Category"><span class="pill pill-soft">${escapeHtml(c.category)}</span></td>
            <td data-label="Instructor">${escapeHtml(c.instructor?.name || '—')}</td>
            <td data-label="Level">${escapeHtml(c.level)}</td>
            <td data-label="Progress">${c.completedLessons}/${c.totalLessons} (${pct}%)</td>
            <td data-label="Status">
              ${c.completed ? '<span class="pill pill-success">Completed</span>' : c.enrolled ? '<span class="pill pill-sun">In progress</span>' : '<span class="pill pill-soft">Published</span>'}
            </td>
            <td data-label="Actions">
              <div class="actions-cell">
                <button type="button" class="btn btn-outline btn-sm" data-complete-course="${escapeHtml(c.id)}">+1 Lesson</button>
                <button type="button" class="btn btn-danger-outline btn-sm" data-delete-course="${escapeHtml(c.id)}">Delete</button>
              </div>
            </td>
          </tr>`;
        })
        .join('')
    : '<tr><td colspan="7" class="muted">No matching courses found.</td></tr>';
}

function renderLearners() {
  const p = state.profile;
  if (p) {
    el('learner-initials').textContent = p.initials || 'WL';
    el('prof-name').value = p.name || '';
    el('prof-email').value = p.email || '';
    el('prof-2fa').checked = Boolean(p.twoStepEnabled);
    el('prof-bio').checked = Boolean(p.biometricEnabled);
    el('prof-wifi').checked = Boolean(p.wifiOnlyDownloads);
  }

  el('sessions-tbody').innerHTML = state.sessions
    .map(
      (s) => `
      <tr>
        <th>${escapeHtml(s.device)}</th>
        <td data-label="Location">${escapeHtml(s.location)}</td>
        <td data-label="Status">${s.isCurrent ? '<span class="pill pill-success">This device</span>' : '<span class="pill pill-soft">Active</span>'}</td>
        <td data-label="Action">${s.isCurrent ? '—' : `<button type="button" class="btn btn-danger-outline btn-sm" data-revoke-session="${escapeHtml(s.id)}">Sign out</button>`}</td>
      </tr>`
    )
    .join('');
}

function renderCommunity() {
  const rows = state.questions.filter((q) => {
    if (state.qaFilter === 'solved') return q.solved;
    if (state.qaFilter === 'unanswered') return !q.solved && (q.replies?.length || 0) === 0;
    return true;
  });

  el('qa-tbody').innerHTML = rows.length
    ? rows
        .map(
          (q) => `
        <tr>
          <th>${escapeHtml(q.title)}</th>
          <td data-label="Author">${escapeHtml(q.authorName)}</td>
          <td data-label="Upvotes">${q.upvotes}</td>
          <td data-label="Replies">${q.replies?.length || 0}</td>
          <td data-label="Status">${q.solved ? '<span class="pill pill-success">Solved</span>' : '<span class="pill pill-soft">Open</span>'}</td>
          <td data-label="Actions">
            <div class="actions-cell">
              <button type="button" class="btn btn-outline btn-sm" data-reply-q="${escapeHtml(q.id)}">Reply</button>
              <button type="button" class="btn btn-outline btn-sm" data-solve-q="${escapeHtml(q.id)}">${q.solved ? 'Reopen' : 'Mark Solved'}</button>
              <button type="button" class="btn btn-danger-outline btn-sm" data-delete-q="${escapeHtml(q.id)}">Delete</button>
            </div>
          </td>
        </tr>`
        )
        .join('')
    : '<tr><td colspan="6" class="muted">No questions match this filter.</td></tr>';
}

function renderCertificates() {
  const cert = state.progress?.certificate;
  if (cert) {
    el('cert-name').textContent = cert.recipientName;
    el('cert-course').textContent = cert.courseTitle;
    el('cert-instructor').textContent = cert.instructorName;
    el('cert-date').textContent = cert.issuedDate;
    el('cert-url').textContent = cert.publicUrl;
  }

  const badges = state.progress?.badges ?? [];
  const bgMap = { sun: '#FFC93C', lilac: '#C9C0FF', neutral: 'var(--surface)' };
  const iconMap = { flame: '🔥', certificate: '🏅', lock: '🔒' };
  el('badges-grid').innerHTML = badges
    .map(
      (b) => `
      <div class="badge-card">
        <div class="badge-circle" style="background:${bgMap[b.color] || 'var(--surface)'}">${iconMap[b.icon] || '★'}</div>
        <strong>${escapeHtml(b.title)}</strong>
        ${b.subtitle ? `<div><small class="muted">${escapeHtml(b.subtitle)}</small></div>` : ''}
      </div>`
    )
    .join('');
}

// Navigation
const titles = {
  overview: ['Overview', 'Live metrics and management for WeLearn.'],
  courses: ['Courses', 'Create, monitor progress, and manage your catalog.'],
  learners: ['Learners & Sessions', 'Edit profile settings and control signed-in devices.'],
  community: ['Community Q&A', 'Moderate questions, reply as mentor, and mark solved.'],
  certificates: ['Certificates', 'Preview issued certificates and learner badges.'],
  settings: ['Settings', 'Configure theme and backend API endpoint.'],
};

document.querySelectorAll('.nav-item').forEach((btn) => {
  btn.addEventListener('click', () => {
    const view = btn.dataset.view;
    document.querySelectorAll('.nav-item').forEach((b) => b.classList.toggle('active', b === btn));
    document.querySelectorAll('.view').forEach((v) => v.classList.toggle('active', v.id === `view-${view}`));
    el('page-title').textContent = titles[view][0];
    el('page-subtitle').textContent = titles[view][1];
  });
});

// Events
el('btn-refresh').addEventListener('click', async () => {
  await loadAll();
  showToast('Data refreshed');
});

el('course-search').addEventListener('input', (e) => {
  state.courseSearch = e.target.value;
  renderCourses();
});

document.querySelectorAll('#course-filter-chips .chip').forEach((chip) => {
  chip.addEventListener('click', () => {
    state.courseFilter = chip.dataset.cat;
    document.querySelectorAll('#course-filter-chips .chip').forEach((c) => c.classList.toggle('active', c === chip));
    renderCourses();
  });
});

document.querySelectorAll('#qa-filter-chips .chip').forEach((chip) => {
  chip.addEventListener('click', () => {
    state.qaFilter = chip.dataset.filter;
    document.querySelectorAll('#qa-filter-chips .chip').forEach((c) => c.classList.toggle('active', c === chip));
    renderCommunity();
  });
});

// Course dialog
const courseDialog = el('course-dialog');
el('btn-open-new-course').addEventListener('click', () => courseDialog.showModal());
el('btn-cancel-course').addEventListener('click', () => courseDialog.close());

el('new-course-form').addEventListener('submit', async (e) => {
  e.preventDefault();
  const fd = new FormData(e.target);
  try {
    await api('/courses', {
      method: 'POST',
      body: JSON.stringify({
        title: fd.get('title'),
        subtitle: fd.get('subtitle'),
        category: fd.get('category'),
        level: fd.get('level'),
        instructorName: fd.get('instructorName'),
        totalLessons: Number(fd.get('totalLessons')) || 6,
        durationLabel: fd.get('durationLabel') || '3 h',
        artStyle: fd.get('artStyle'),
      }),
    });
    e.target.reset();
    courseDialog.close();
    await loadAll();
    showToast('Course created');
  } catch (err) {
    showToast(`Failed to create course: ${err.message}`);
  }
});

// Delegated table actions
document.body.addEventListener('click', async (e) => {
  const target = e.target.closest('button');
  if (!target) return;

  if (target.dataset.deleteCourse) {
    await api(`/courses/${target.dataset.deleteCourse}`, { method: 'DELETE' });
    await loadAll();
    showToast('Course deleted');
  } else if (target.dataset.completeCourse) {
    await api(`/courses/${target.dataset.completeCourse}/complete-lesson`, { method: 'POST', body: '{}' });
    await loadAll();
    showToast('Lesson progress updated (+5 min)');
  } else if (target.dataset.revokeSession) {
    await api(`/sessions/${target.dataset.revokeSession}`, { method: 'DELETE' });
    await loadAll();
    showToast('Device signed out');
  } else if (target.dataset.solveQ) {
    await api(`/questions/${target.dataset.solveQ}/solve`, { method: 'PATCH' });
    await loadAll();
    showToast('Question status updated');
  } else if (target.dataset.deleteQ) {
    await api(`/questions/${target.dataset.deleteQ}`, { method: 'DELETE' });
    await loadAll();
    showToast('Question removed');
  } else if (target.dataset.replyQ) {
    const q = state.questions.find((item) => item.id === target.dataset.replyQ);
    if (!q) return;
    state.activeReplyQuestionId = q.id;
    el('reply-question-preview').textContent = q.title;
    el('reply-existing-list').innerHTML = (q.replies || [])
      .map((r) => `<div class="reply-bubble"><strong>${escapeHtml(r.authorName)}:</strong> ${escapeHtml(r.body)}</div>`)
      .join('');
    el('reply-dialog').showModal();
  }
});

el('btn-cancel-reply').addEventListener('click', () => el('reply-dialog').close());
el('reply-form').addEventListener('submit', async (e) => {
  e.preventDefault();
  const body = new FormData(e.target).get('body');
  if (!state.activeReplyQuestionId || !body) return;
  await api(`/questions/${state.activeReplyQuestionId}/replies`, {
    method: 'POST',
    body: JSON.stringify({ body }),
  });
  e.target.reset();
  el('reply-dialog').close();
  await loadAll();
  showToast('Reply sent');
});

el('profile-form').addEventListener('submit', async (e) => {
  e.preventDefault();
  await api('/profile', {
    method: 'PATCH',
    body: JSON.stringify({
      name: el('prof-name').value.trim(),
      email: el('prof-email').value.trim(),
      twoStepEnabled: el('prof-2fa').checked,
      biometricEnabled: el('prof-bio').checked,
      wifiOnlyDownloads: el('prof-wifi').checked,
    }),
  });
  await loadAll();
  showToast('Profile saved');
});

el('btn-signout-others').addEventListener('click', async () => {
  await api('/sessions/sign-out-others', { method: 'POST' });
  await loadAll();
  showToast('Signed out of all other devices');
});

el('btn-copy-cert').addEventListener('click', async () => {
  const url = `https://${el('cert-url').textContent}`;
  await navigator.clipboard?.writeText(url);
  showToast('Certificate link copied');
});

// Theme scheme selector
const metaScheme = document.querySelector('meta[name="color-scheme"]');
const currentScheme = localStorage.getItem('welearn-crm-scheme') || 'light dark';
document.querySelectorAll('input[name="scheme"]').forEach((radio) => {
  radio.checked = radio.value === currentScheme;
  radio.addEventListener('change', () => {
    metaScheme.content = radio.value;
    try {
      if (radio.value === 'light dark') localStorage.removeItem('welearn-crm-scheme');
      else localStorage.setItem('welearn-crm-scheme', radio.value);
    } catch (_) {}
  });
});

// API URL settings
el('api-url-input').value = apiBase;
el('api-form').addEventListener('submit', async (e) => {
  e.preventDefault();
  apiBase = el('api-url-input').value.trim().replace(/\/$/, '');
  localStorage.setItem('welearn-crm-api', apiBase);
  await loadAll();
  showToast('API endpoint updated');
});

loadAll();
