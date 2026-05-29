// Category filter logic (used on index.html)

let _allCategories = [];
let _currentCategoryId = null;
let _completedIds = new Set();

async function loadCategoryFilter() {
  const { data: categories } = await _supabase
    .from('categories')
    .select('id, name')
    .order('name');

  _allCategories = categories || [];
  const bar = document.getElementById('category-filter');
  bar.innerHTML = '';

  // "All" button
  const allBtn = document.createElement('button');
  allBtn.className = 'filter-btn active';
  allBtn.textContent = 'All';
  allBtn.addEventListener('click', () => selectCategory(null, allBtn));
  bar.appendChild(allBtn);

  _allCategories.forEach(cat => {
    const btn = document.createElement('button');
    btn.className = 'filter-btn';
    btn.textContent = cat.name;
    btn.addEventListener('click', () => selectCategory(cat.id, btn));
    bar.appendChild(btn);
  });
}

async function selectCategory(categoryId, activeBtn) {
  _currentCategoryId = categoryId;
  document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
  activeBtn.classList.add('active');

  const user = await getCurrentUser();
  if (user) {
    const { data: progress } = await _supabase
      .from('user_progress')
      .select('task_id')
      .eq('user_id', user.id);
    _completedIds = new Set((progress || []).map(p => p.task_id));
  }

  // Reset search
  const searchInput = document.getElementById('search-input');
  if (searchInput) { searchInput.value = ''; _taskSearchTerm = ''; }

  await loadTasks(categoryId, _completedIds);
}
