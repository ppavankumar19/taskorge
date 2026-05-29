// Admin panel logic (admin.html)

let adminUser = null;
let _adminCategories = [];

async function initAdmin() {
  const session = await requireAuth();
  if (!session) return;

  adminUser = session.user;
  document.getElementById('user-email').textContent = adminUser.email;

  // Role check
  const isAdmin = await checkIsAdmin();
  if (!isAdmin) {
    window.location.href = 'index.html';
    return;
  }

  // Load dashboard stats
  await loadStats();

  // Sidebar navigation
  document.querySelectorAll('.admin-sidebar-link').forEach(link => {
    link.addEventListener('click', (e) => {
      e.preventDefault();
      switchSection(link.dataset.section);
    });
  });

  // Form event listeners
  document.getElementById('task-form').addEventListener('submit', handleTaskSubmit);
  document.getElementById('cat-form').addEventListener('submit', handleCatSubmit);
  document.getElementById('sol-form').addEventListener('submit', handleSolSubmit);

  // Load initial section
  switchSection('tasks');

  // Sign out
  document.getElementById('btn-signout').addEventListener('click', async () => {
    await _supabase.auth.signOut();
  });
}

function switchSection(section) {
  document.querySelectorAll('.admin-sidebar-link').forEach(l => l.classList.remove('active'));
  document.querySelector(`.admin-sidebar-link[data-section="${section}"]`).classList.add('active');
  document.querySelectorAll('.admin-section').forEach(s => s.hidden = true);
  document.getElementById(`section-${section}`).hidden = false;

  if (section === 'tasks') loadAdminTasks();
  else if (section === 'categories') loadAdminCategories();
  else if (section === 'solutions') loadAdminSolutions();
  else if (section === 'prerequisites') loadAdminPrerequisites();
  else if (section === 'students') loadAdminStudents();
}

// ---- Stats ----
async function loadStats() {
  const [tasksRes, catsRes, studentsRes, solsRes] = await Promise.all([
    _supabase.from('tasks').select('id', { count: 'exact', head: true }),
    _supabase.from('categories').select('id', { count: 'exact', head: true }),
    _supabase.from('profiles').select('id', { count: 'exact', head: true }).eq('role', 'student'),
    _supabase.from('solutions').select('id', { count: 'exact', head: true }),
  ]);
  document.getElementById('stat-tasks').textContent = tasksRes.count || 0;
  document.getElementById('stat-categories').textContent = catsRes.count || 0;
  document.getElementById('stat-students').textContent = studentsRes.count || 0;
  document.getElementById('stat-solutions').textContent = solsRes.count || 0;
}

// ---- Admin Table Search / Filter ----
function filterAdminTable(tbodyId, searchValue) {
  const tbody = document.getElementById(tbodyId);
  const term = searchValue.trim().toLowerCase();
  const rows = tbody.querySelectorAll('tr');
  rows.forEach(row => {
    const text = row.textContent.toLowerCase();
    row.style.display = !term || text.includes(term) ? '' : 'none';
  });
}

// ---- TASKS CRUD ----
async function loadAdminTasks() {
  const tbody = document.getElementById('tasks-tbody');
  tbody.innerHTML = '<tr><td colspan="5" class="text-center"><span class="spinner"></span></td></tr>';

  const { data: tasks } = await _supabase
    .from('tasks')
    .select('id, title, difficulty, is_active, created_at')
    .order('created_at', { ascending: true });

  tbody.innerHTML = '';
  (tasks || []).forEach(t => {
    const tr = document.createElement('tr');
    tr.dataset.search = t.title.toLowerCase();
    tr.innerHTML = `
      <td>${escapeHtml(t.title)}</td>
      <td><span class="badge badge-${t.difficulty}">${t.difficulty}</span></td>
      <td>${t.is_active ? '<span style="color:var(--color-success)">Active</span>' : '<span class="text-muted">Inactive</span>'}</td>
      <td>${new Date(t.created_at).toLocaleDateString()}</td>
      <td class="table-actions">
        <button class="btn btn-sm btn-secondary" onclick="editTask('${t.id}')">Edit</button>
        <button class="btn btn-sm btn-danger" onclick="deleteTask('${t.id}', '${escapeHtml(t.title).replace(/'/g, "\\'")}')">Delete</button>
      </td>
    `;
    tbody.appendChild(tr);
  });
}

// Load categories for task modal checkboxes
async function loadCategoriesForTaskModal(selectedCategoryIds) {
  const { data: cats } = await _supabase.from('categories').select('id, name').order('name');
  _adminCategories = cats || [];

  const container = document.getElementById('task-categories-checkboxes');
  container.innerHTML = '';
  _adminCategories.forEach(cat => {
    const label = document.createElement('label');
    label.style.cssText = 'display:flex;align-items:center;gap:0.375rem;cursor:pointer;font-size:0.875rem';
    const cb = document.createElement('input');
    cb.type = 'checkbox';
    cb.value = cat.id;
    cb.checked = selectedCategoryIds.includes(cat.id);
    label.appendChild(cb);
    label.appendChild(document.createTextNode(cat.name));
    container.appendChild(label);
  });
}

function showAddTaskModal() {
  document.getElementById('task-modal-title').textContent = 'Add Task';
  document.getElementById('task-form').reset();
  document.getElementById('task-form').dataset.taskId = '';
  document.getElementById('task-input-active').checked = true;
  loadCategoriesForTaskModal([]);
  document.getElementById('task-modal').hidden = false;
}

async function editTask(id) {
  const [taskRes, catRes] = await Promise.all([
    _supabase.from('tasks').select('*').eq('id', id).single(),
    _supabase.from('task_categories').select('category_id').eq('task_id', id),
  ]);

  const task = taskRes.data;
  if (!task) return;

  const selectedCatIds = (catRes.data || []).map(tc => tc.category_id);

  document.getElementById('task-modal-title').textContent = 'Edit Task';
  document.getElementById('task-form').dataset.taskId = id;
  document.getElementById('task-input-title').value = task.title;
  document.getElementById('task-input-description').value = task.description;
  document.getElementById('task-input-difficulty').value = task.difficulty;
  document.getElementById('task-input-active').checked = task.is_active;
  await loadCategoriesForTaskModal(selectedCatIds);
  document.getElementById('task-modal').hidden = false;
}

async function handleTaskSubmit(e) {
  e.preventDefault();
  const form = e.target;
  const id = form.dataset.taskId;
  const title = document.getElementById('task-input-title').value.trim();
  const description = document.getElementById('task-input-description').value.trim();
  const difficulty = document.getElementById('task-input-difficulty').value;
  const is_active = document.getElementById('task-input-active').checked;

  if (title.length < 5 || title.length > 120) return showAdminError('Title must be 5-120 characters.');
  if (description.length < 20) return showAdminError('Description must be at least 20 characters.');

  // Get selected categories
  const checkboxes = document.querySelectorAll('#task-categories-checkboxes input[type="checkbox"]:checked');
  const selectedCatIds = Array.from(checkboxes).map(cb => cb.value);

  let taskId = id;

  if (id) {
    const { error } = await _supabase.from('tasks').update({ title, description, difficulty, is_active }).eq('id', id);
    if (error) return showAdminError(error.message);
  } else {
    const { data, error } = await _supabase.from('tasks').insert({ title, description, difficulty, is_active, created_by: adminUser.id }).select('id').single();
    if (error) return showAdminError(error.message);
    taskId = data.id;
  }

  // Sync task_categories: delete old, insert new
  await _supabase.from('task_categories').delete().eq('task_id', taskId);
  if (selectedCatIds.length > 0) {
    const rows = selectedCatIds.map(cid => ({ task_id: taskId, category_id: cid }));
    await _supabase.from('task_categories').insert(rows);
  }

  closeTaskModal();
  loadAdminTasks();
  loadStats();
}

async function deleteTask(id, title) {
  if (!confirm(`Delete task "${title}"? This cannot be undone.`)) return;
  await _supabase.from('tasks').delete().eq('id', id);
  loadAdminTasks();
  loadStats();
}

function closeTaskModal() {
  document.getElementById('task-modal').hidden = true;
}

// ---- CATEGORIES CRUD ----
async function loadAdminCategories() {
  const tbody = document.getElementById('categories-tbody');
  tbody.innerHTML = '<tr><td colspan="4" class="text-center"><span class="spinner"></span></td></tr>';

  const { data: cats } = await _supabase
    .from('categories')
    .select('id, name, description')
    .order('name');

  // Get task counts per category
  const { data: taskCats } = await _supabase.from('task_categories').select('category_id');
  const countMap = {};
  (taskCats || []).forEach(tc => {
    countMap[tc.category_id] = (countMap[tc.category_id] || 0) + 1;
  });

  tbody.innerHTML = '';
  (cats || []).forEach(c => {
    const tr = document.createElement('tr');
    tr.innerHTML = `
      <td>${escapeHtml(c.name)}</td>
      <td class="text-muted">${escapeHtml(c.description || '-')}</td>
      <td>${countMap[c.id] || 0}</td>
      <td class="table-actions">
        <button class="btn btn-sm btn-secondary" onclick="editCategory('${c.id}')">Edit</button>
        <button class="btn btn-sm btn-danger" onclick="deleteCategory('${c.id}', '${escapeHtml(c.name).replace(/'/g, "\\'")}')">Delete</button>
      </td>
    `;
    tbody.appendChild(tr);
  });
}

function showAddCategoryModal() {
  document.getElementById('cat-modal-title').textContent = 'Add Category';
  document.getElementById('cat-form').reset();
  document.getElementById('cat-form').dataset.catId = '';
  document.getElementById('cat-modal').hidden = false;
}

async function editCategory(id) {
  const { data: cat } = await _supabase.from('categories').select('*').eq('id', id).single();
  if (!cat) return;
  document.getElementById('cat-modal-title').textContent = 'Edit Category';
  document.getElementById('cat-form').dataset.catId = id;
  document.getElementById('cat-input-name').value = cat.name;
  document.getElementById('cat-input-desc').value = cat.description || '';
  document.getElementById('cat-modal').hidden = false;
}

async function handleCatSubmit(e) {
  e.preventDefault();
  const form = e.target;
  const id = form.dataset.catId;
  const name = document.getElementById('cat-input-name').value.trim();
  const description = document.getElementById('cat-input-desc').value.trim();

  if (name.length < 2 || name.length > 60) return showAdminError('Name must be 2-60 characters.');

  if (id) {
    const { error } = await _supabase.from('categories').update({ name, description }).eq('id', id);
    if (error) return showAdminError(error.message);
  } else {
    const { error } = await _supabase.from('categories').insert({ name, description });
    if (error) {
      if (error.message.includes('unique') || error.message.includes('duplicate')) {
        return showAdminError('A category with this name already exists.');
      }
      return showAdminError(error.message);
    }
  }

  closeCatModal();
  loadAdminCategories();
  loadStats();
}

async function deleteCategory(id, name) {
  if (!confirm(`Delete category "${name}"?`)) return;
  await _supabase.from('categories').delete().eq('id', id);
  loadAdminCategories();
  loadStats();
}

function closeCatModal() {
  document.getElementById('cat-modal').hidden = true;
}

// ---- SOLUTIONS CRUD ----
async function loadAdminSolutions() {
  const tbody = document.getElementById('solutions-tbody');
  tbody.innerHTML = '<tr><td colspan="4" class="text-center"><span class="spinner"></span></td></tr>';

  const { data: tasks } = await _supabase
    .from('tasks')
    .select('id, title, solutions(id, content)')
    .order('created_at', { ascending: true });

  tbody.innerHTML = '';
  (tasks || []).forEach(t => {
    const sol = t.solutions && t.solutions.length > 0 ? t.solutions[0] : null;
    const tr = document.createElement('tr');
    tr.dataset.search = t.title.toLowerCase();
    tr.innerHTML = `
      <td>${escapeHtml(t.title)}</td>
      <td>${sol ? '<span class="badge badge-easy">Has Solution</span>' : '<span class="text-muted">None</span>'}</td>
      <td class="text-muted">${sol ? escapeHtml(sol.content.substring(0, 80)) + (sol.content.length > 80 ? '...' : '') : '-'}</td>
      <td class="table-actions">
        <button class="btn btn-sm btn-primary" onclick="editSolution('${t.id}', '${escapeHtml(t.title).replace(/'/g, "\\'")}')">${sol ? 'Edit' : 'Add'}</button>
        ${sol ? `<button class="btn btn-sm btn-danger" onclick="deleteSolution('${t.id}')">Remove</button>` : ''}
      </td>
    `;
    tbody.appendChild(tr);
  });
}

async function editSolution(taskId, taskTitle) {
  document.getElementById('sol-modal-title').textContent = `Solution: ${taskTitle}`;
  document.getElementById('sol-form').dataset.taskId = taskId;

  const { data: sol } = await _supabase.from('solutions').select('content').eq('task_id', taskId).single();
  document.getElementById('sol-input-content').value = sol ? sol.content : '';

  // Reset editor to write tab
  switchEditorTab('write');

  document.getElementById('sol-modal').hidden = false;
}

async function handleSolSubmit(e) {
  e.preventDefault();
  const form = e.target;
  const taskId = form.dataset.taskId;
  const content = document.getElementById('sol-input-content').value.trim();

  if (content.length < 10) return showAdminError('Solution must be at least 10 characters.');

  const { data: existing } = await _supabase.from('solutions').select('id').eq('task_id', taskId).single();

  if (existing) {
    const { error } = await _supabase.from('solutions').update({ content }).eq('task_id', taskId);
    if (error) return showAdminError(error.message);
  } else {
    const { error } = await _supabase.from('solutions').insert({ task_id: taskId, content });
    if (error) return showAdminError(error.message);
  }

  closeSolModal();
  loadAdminSolutions();
  loadStats();
}

async function deleteSolution(taskId) {
  if (!confirm('Remove this solution?')) return;
  await _supabase.from('solutions').delete().eq('task_id', taskId);
  loadAdminSolutions();
  loadStats();
}

function closeSolModal() {
  document.getElementById('sol-modal').hidden = true;
}

// ---- Markdown Editor ----
function switchEditorTab(tab) {
  const writeBtn = document.querySelector('.editor-tab[onclick*="write"]');
  const previewBtn = document.querySelector('.editor-tab[onclick*="preview"]');
  const writeDiv = document.getElementById('editor-write');
  const previewDiv = document.getElementById('editor-preview');

  if (tab === 'write') {
    writeBtn.classList.add('active');
    previewBtn.classList.remove('active');
    writeDiv.style.display = '';
    previewDiv.style.display = 'none';
  } else {
    writeBtn.classList.remove('active');
    previewBtn.classList.add('active');
    writeDiv.style.display = 'none';
    previewDiv.style.display = '';
    // Render preview
    const content = document.getElementById('sol-input-content').value;
    previewDiv.innerHTML = renderMarkdownAdmin(content);
  }
}

function insertMd(before, after) {
  const textarea = document.getElementById('sol-input-content');
  const start = textarea.selectionStart;
  const end = textarea.selectionEnd;
  const selected = textarea.value.substring(start, end);
  const replacement = before + (selected || 'text') + after;

  textarea.setRangeText(replacement, start, end, 'select');
  textarea.focus();

  // Adjust selection to highlight inserted content
  const newStart = start + before.length;
  const newEnd = newStart + (selected || 'text').length;
  textarea.setSelectionRange(newStart, newEnd);
}

function renderMarkdownAdmin(text) {
  let html = escapeHtml(text);
  // Code blocks
  html = html.replace(/```(\w*)\n?([\s\S]*?)```/g, '<pre><code>$2</code></pre>');
  html = html.replace(/```([\s\S]*?)```/g, '<pre><code>$1</code></pre>');
  // Inline code
  html = html.replace(/`([^`]+)`/g, '<code>$1</code>');
  // Headings
  html = html.replace(/^### (.+)$/gm, '<h3>$1</h3>');
  html = html.replace(/^## (.+)$/gm, '<h2>$1</h2>');
  html = html.replace(/^# (.+)$/gm, '<h1>$1</h1>');
  // Bold and italic
  html = html.replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>');
  html = html.replace(/\*(.+?)\*/g, '<em>$1</em>');
  // Lists
  html = html.replace(/^- (.+)$/gm, '<li>$1</li>');
  html = html.replace(/(<li>.*<\/li>)/gs, '<ul>$1</ul>');
  // Blockquotes
  html = html.replace(/^&gt; (.+)$/gm, '<blockquote>$1</blockquote>');
  // Links
  html = html.replace(/\[([^\]]+)\]\(([^)]+)\)/g, '<a href="$2" target="_blank" rel="noopener">$1</a>');
  // Line breaks
  html = html.replace(/\n/g, '<br>');
  // Clean up brs inside pre
  html = html.replace(/<pre><code>([\s\S]*?)<\/code><\/pre>/g, (m, code) => {
    return '<pre><code>' + code.replace(/<br>/g, '\n') + '</code></pre>';
  });
  return html;
}

// ---- PREREQUISITES ----
async function loadAdminPrerequisites() {
  const container = document.getElementById('prereq-container');
  container.innerHTML = '<div class="loading-container"><span class="spinner"></span></div>';

  const [tasksRes, prereqsRes] = await Promise.all([
    _supabase.from('tasks').select('id, title').order('title'),
    _supabase.from('prerequisites').select('task_id, required_task_id, task:tasks!prerequisites_task_id_fkey(title), req:tasks!prerequisites_required_task_id_fkey(title)')
  ]);

  const tasks = tasksRes.data || [];
  const prereqs = prereqsRes.data || [];

  let html = `
    <div class="card mb-2">
      <h3 class="card-title">Add Prerequisite</h3>
      <div class="flex gap-1 flex-wrap items-center mt-1">
        <select id="prereq-task" class="form-control" style="max-width:250px">
          <option value="">-- Task --</option>
          ${tasks.map(t => `<option value="${t.id}">${escapeHtml(t.title)}</option>`).join('')}
        </select>
        <span class="text-muted">requires</span>
        <select id="prereq-required" class="form-control" style="max-width:250px">
          <option value="">-- Required Task --</option>
          ${tasks.map(t => `<option value="${t.id}">${escapeHtml(t.title)}</option>`).join('')}
        </select>
        <button class="btn btn-primary btn-sm" onclick="addPrerequisite()">Add</button>
      </div>
      <div id="prereq-error" class="banner banner-error mt-1" hidden></div>
    </div>

    <div class="table-wrapper card">
      <table>
        <thead><tr><th>Task</th><th>Requires</th><th>Actions</th></tr></thead>
        <tbody>
          ${prereqs.length === 0
            ? '<tr><td colspan="3" class="text-center text-muted">No prerequisites defined.</td></tr>'
            : prereqs.map(p => `
              <tr>
                <td>${escapeHtml(p.task ? p.task.title : '?')}</td>
                <td>${escapeHtml(p.req ? p.req.title : '?')}</td>
                <td><button class="btn btn-sm btn-danger" onclick="removePrerequisite('${p.task_id}', '${p.required_task_id}')">Remove</button></td>
              </tr>
            `).join('')}
        </tbody>
      </table>
    </div>
  `;
  container.innerHTML = html;
}

async function addPrerequisite() {
  const taskId = document.getElementById('prereq-task').value;
  const requiredId = document.getElementById('prereq-required').value;
  const errDiv = document.getElementById('prereq-error');
  errDiv.hidden = true;

  if (!taskId || !requiredId) { errDiv.textContent = 'Select both tasks.'; errDiv.hidden = false; return; }
  if (taskId === requiredId) { errDiv.textContent = 'A task cannot require itself.'; errDiv.hidden = false; return; }

  // Cycle check
  const { data: existing } = await _supabase.from('prerequisites').select('task_id, required_task_id');
  const graph = {};
  (existing || []).forEach(e => {
    if (!graph[e.task_id]) graph[e.task_id] = [];
    graph[e.task_id].push(e.required_task_id);
  });
  if (!graph[taskId]) graph[taskId] = [];
  graph[taskId].push(requiredId);

  if (hasCycle(graph, taskId, requiredId)) {
    errDiv.textContent = 'This would create a circular dependency!';
    errDiv.hidden = false;
    return;
  }

  const { error } = await _supabase.from('prerequisites').insert({ task_id: taskId, required_task_id: requiredId });
  if (error) {
    errDiv.textContent = error.message.includes('duplicate') ? 'This prerequisite already exists.' : error.message;
    errDiv.hidden = false;
    return;
  }
  loadAdminPrerequisites();
}

function hasCycle(graph, taskId, requiredId) {
  // Check if we can reach taskId starting from requiredId (would mean a cycle)
  const visited = new Set();
  const stack = [requiredId];
  while (stack.length) {
    const node = stack.pop();
    if (node === taskId) return true;
    if (visited.has(node)) continue;
    visited.add(node);
    (graph[node] || []).forEach(n => stack.push(n));
  }
  return false;
}

async function removePrerequisite(taskId, requiredId) {
  await _supabase.from('prerequisites').delete().eq('task_id', taskId).eq('required_task_id', requiredId);
  loadAdminPrerequisites();
}

// ---- STUDENTS ----
async function loadAdminStudents() {
  const tbody = document.getElementById('students-tbody');
  tbody.innerHTML = '<tr><td colspan="4" class="text-center"><span class="spinner"></span></td></tr>';

  const { data: profiles } = await _supabase
    .from('profiles')
    .select('id, username, role, created_at')
    .eq('role', 'student')
    .order('created_at', { ascending: false });

  // Get progress counts per student
  const { data: progress } = await _supabase.from('user_progress').select('user_id');
  const progressMap = {};
  (progress || []).forEach(p => {
    progressMap[p.user_id] = (progressMap[p.user_id] || 0) + 1;
  });

  tbody.innerHTML = '';
  if (!profiles || profiles.length === 0) {
    tbody.innerHTML = '<tr><td colspan="4" class="text-center text-muted">No students registered yet.</td></tr>';
    return;
  }

  profiles.forEach(p => {
    const tr = document.createElement('tr');
    tr.innerHTML = `
      <td>${escapeHtml(p.username || p.id.substring(0, 8) + '...')}</td>
      <td><span class="badge badge-category">${p.role}</span></td>
      <td>${progressMap[p.id] || 0}</td>
      <td>${new Date(p.created_at).toLocaleDateString()}</td>
    `;
    tbody.appendChild(tr);
  });
}

// ---- Error Display ----
function showAdminError(message) {
  alert(message);
}

// ---- Escape HTML (admin.js loads independently from tasks.js) ----
function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = str || '';
  return div.innerHTML;
}
