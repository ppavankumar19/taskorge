// Task list (index.html) and task detail (task.html) logic

let _taskSearchTerm = '';
let _allLoadedTasks = [];

// ---- INDEX PAGE ----
async function initTaskList() {
  const session = await requireAuth();
  if (!session) return;

  const user = session.user;
  document.getElementById('user-email').textContent = user.email;

  // Show admin link if admin
  checkIsAdmin().then(isAdmin => {
    if (isAdmin) document.getElementById('btn-admin').style.display = '';
  });

  // Load user progress
  const { data: progress } = await _supabase
    .from('user_progress')
    .select('task_id')
    .eq('user_id', user.id);
  const completedIds = new Set((progress || []).map(p => p.task_id));

  await loadCategoryFilter();
  await loadTasks(null, completedIds);

  // Search
  const searchInput = document.getElementById('search-input');
  let debounce;
  searchInput.addEventListener('input', () => {
    clearTimeout(debounce);
    debounce = setTimeout(() => {
      _taskSearchTerm = searchInput.value.trim().toLowerCase();
      renderFilteredTasks(completedIds);
    }, 200);
  });

  document.getElementById('btn-signout').addEventListener('click', async () => {
    await _supabase.auth.signOut();
  });
}

async function loadTasks(categoryId, completedIds) {
  const grid = document.getElementById('task-grid');
  grid.innerHTML = '<div class="loading-container"><span class="spinner"></span> Loading tasks...</div>';

  let query = _supabase
    .from('tasks')
    .select('id, title, description, difficulty, task_categories(category_id), prerequisites!prerequisites_task_id_fkey(required_task_id)')
    .eq('is_active', true)
    .order('created_at', { ascending: true });

  if (categoryId) {
    query = _supabase
      .from('tasks')
      .select('id, title, description, difficulty, task_categories!inner(category_id), prerequisites!prerequisites_task_id_fkey(required_task_id)')
      .eq('is_active', true)
      .eq('task_categories.category_id', categoryId)
      .order('created_at', { ascending: true });
  }

  const { data: tasks, error } = await query;

  if (error) {
    grid.innerHTML = '<div class="empty-state"><div class="empty-state-icon">&#9888;</div><p>Could not load tasks. Please check your connection.</p></div>';
    return;
  }

  _allLoadedTasks = tasks || [];
  renderFilteredTasks(completedIds);
}

function renderFilteredTasks(completedIds) {
  const grid = document.getElementById('task-grid');
  const countEl = document.getElementById('task-count');

  let tasks = _allLoadedTasks;
  if (_taskSearchTerm) {
    tasks = tasks.filter(t =>
      t.title.toLowerCase().includes(_taskSearchTerm) ||
      t.description.toLowerCase().includes(_taskSearchTerm)
    );
  }

  if (countEl) {
    countEl.textContent = `${tasks.length} task${tasks.length !== 1 ? 's' : ''}`;
  }

  if (!tasks || tasks.length === 0) {
    grid.innerHTML = '<div class="empty-state"><div class="empty-state-icon">&#128214;</div><p>No tasks found.</p></div>';
    return;
  }

  grid.innerHTML = '';
  tasks.forEach((task, idx) => {
    const isComplete = completedIds.has(task.id);
    const isLocked = (task.prerequisites || []).some(p => !completedIds.has(p.required_task_id));

    const card = document.createElement('a');
    card.href = `task.html?id=${task.id}`;
    card.className = `card task-card${isLocked ? ' locked' : ''}`;
    card.dataset.title = task.title.toLowerCase();

    card.innerHTML = `
      <div class="task-card-header">
        <div>
          <div class="task-card-number">#${idx + 1}</div>
          <span class="card-title">${escapeHtml(task.title)}</span>
        </div>
        ${isComplete
          ? '<span class="status-icon status-complete" title="Completed">&#10003;</span>'
          : isLocked
            ? '<span class="status-icon status-locked" title="Locked">&#128274;</span>'
            : ''
        }
      </div>
      <div class="task-card-body">${escapeHtml(task.description)}</div>
      <div class="task-card-footer">
        <span class="badge badge-${task.difficulty}">${task.difficulty}</span>
      </div>
    `;
    grid.appendChild(card);
  });
}

// ---- TASK DETAIL PAGE ----
async function initTaskDetail() {
  const session = await requireAuth();
  if (!session) return;

  const user = session.user;
  document.getElementById('user-email').textContent = user.email;

  const params = new URLSearchParams(window.location.search);
  const taskId = params.get('id');
  if (!taskId) { window.location.href = 'index.html'; return; }

  const { data: task, error } = await _supabase
    .from('tasks')
    .select(`*, solutions(id), prerequisites!prerequisites_task_id_fkey(required_task_id), task_categories(category_id)`)
    .eq('id', taskId)
    .single();

  if (error || !task) {
    document.getElementById('task-content').innerHTML = '<div class="banner banner-error mt-2">Task not found.</div>';
    return;
  }

  // Load user progress
  const { data: progress } = await _supabase
    .from('user_progress')
    .select('task_id')
    .eq('user_id', user.id);
  const completedIds = new Set((progress || []).map(p => p.task_id));

  const isComplete = completedIds.has(task.id);
  const prereqs = task.prerequisites || [];
  const isLocked = prereqs.some(p => !completedIds.has(p.required_task_id));
  const hasSolution = task.solutions && task.solutions.length > 0;

  // Title & difficulty
  document.getElementById('task-title').textContent = task.title;
  document.getElementById('task-difficulty').textContent = task.difficulty;
  document.getElementById('task-difficulty').className = `badge badge-${task.difficulty}`;
  document.title = `TaskTrack - ${task.title}`;

  // Category badges
  const catIds = (task.task_categories || []).map(tc => tc.category_id);
  if (catIds.length > 0) {
    const { data: cats } = await _supabase.from('categories').select('name').in('id', catIds);
    const catDiv = document.getElementById('task-categories');
    (cats || []).forEach(c => {
      const span = document.createElement('span');
      span.className = 'badge badge-category';
      span.textContent = c.name;
      catDiv.appendChild(span);
    });
  }

  // Description
  document.getElementById('task-description').innerHTML = renderMarkdown(task.description);

  // Prerequisites
  const prereqSection = document.getElementById('prereq-section');
  if (prereqs.length > 0) {
    prereqSection.hidden = false;
    const prereqIds = prereqs.map(p => p.required_task_id);
    const { data: prereqTasks } = await _supabase.from('tasks').select('id, title').in('id', prereqIds);
    const prereqMap = {};
    (prereqTasks || []).forEach(t => { prereqMap[t.id] = t.title; });

    const list = document.getElementById('prereq-list');
    list.innerHTML = '';
    prereqs.forEach(p => {
      const done = completedIds.has(p.required_task_id);
      const li = document.createElement('li');
      li.className = `prereq-item ${done ? 'completed' : 'pending'}`;
      li.innerHTML = `
        <span class="status-icon ${done ? 'status-complete' : 'status-locked'}">${done ? '&#10003;' : '&#128274;'}</span>
        <a href="task.html?id=${p.required_task_id}">${escapeHtml(prereqMap[p.required_task_id] || 'Unknown task')}</a>
      `;
      list.appendChild(li);
    });
  }

  // Solution toggle
  const solutionSection = document.getElementById('solution-section');
  if (hasSolution) {
    solutionSection.hidden = false;
    const toggleBtn = document.getElementById('toggle-solution');
    const solutionBlock = document.getElementById('solution-block');

    toggleBtn.addEventListener('click', async () => {
      const isHidden = solutionBlock.hidden;
      if (isHidden && !solutionBlock.dataset.loaded) {
        toggleBtn.disabled = true;
        toggleBtn.innerHTML = '<span class="spinner"></span> Loading...';
        const { data } = await _supabase.from('solutions').select('content').eq('task_id', taskId).single();
        const content = data ? data.content : 'Solution not available.';
        document.getElementById('solution-text').innerHTML = renderMarkdown(content);
        solutionBlock.dataset.loaded = 'true';
        toggleBtn.disabled = false;
      }
      solutionBlock.hidden = !isHidden;
      toggleBtn.setAttribute('aria-expanded', String(isHidden));
      toggleBtn.textContent = isHidden ? 'Hide Solution' : 'Show Solution';
    });
  } else {
    solutionSection.hidden = false;
    solutionSection.innerHTML = '<p class="text-muted text-sm">No solution added yet.</p>';
  }

  // Mark complete
  const completeBtn = document.getElementById('btn-complete');
  if (isComplete) {
    completeBtn.textContent = 'Completed';
    completeBtn.disabled = true;
    completeBtn.classList.add('btn-success');
  } else if (isLocked) {
    completeBtn.textContent = 'Locked - Complete prerequisites first';
    completeBtn.disabled = true;
  } else {
    completeBtn.addEventListener('click', async () => {
      completeBtn.disabled = true;
      completeBtn.innerHTML = '<span class="spinner"></span> Saving...';
      const { error: err } = await _supabase
        .from('user_progress')
        .upsert({ user_id: user.id, task_id: taskId });
      if (err) {
        showError(err.message);
        completeBtn.disabled = false;
        completeBtn.textContent = 'Mark as Complete';
      } else {
        completeBtn.textContent = 'Completed';
        completeBtn.classList.remove('btn-primary');
        completeBtn.classList.add('btn-success');
      }
    });
  }

  document.getElementById('btn-signout').addEventListener('click', async () => {
    await _supabase.auth.signOut();
  });
}

// ---- Helpers ----
function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = str;
  return div.innerHTML;
}

function renderMarkdown(text) {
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
  // Line breaks (but not inside pre/code)
  html = html.replace(/\n/g, '<br>');
  // Clean up brs inside pre
  html = html.replace(/<pre><code>([\s\S]*?)<\/code><\/pre>/g, (m, code) => {
    return '<pre><code>' + code.replace(/<br>/g, '\n') + '</code></pre>';
  });
  return html;
}

function showError(message) {
  const banner = document.getElementById('error-banner');
  if (banner) {
    banner.textContent = message;
    banner.hidden = false;
    setTimeout(() => { banner.hidden = true; }, 5000);
  }
}
