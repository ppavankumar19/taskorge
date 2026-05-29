

# TaskTrack — Technical Specification

This document covers the data model, API interactions, UI/UX requirements, validation rules, and deployment steps for the TaskTrack application.

---

## 1. Data Model

### 1.1 Entity-Relationship Summary

```
categories --< task_categories >-- tasks
                                    |
                                    +--< solutions
                                    +--< prerequisites (self-join on tasks)
                                    +--< user_progress >-- profiles (users)
```

### 1.2 Table Definitions

#### `categories`
Stores grouping labels for tasks (e.g. "Algorithms", "Databases").

```sql
CREATE TABLE categories (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name        TEXT NOT NULL UNIQUE,
  description TEXT,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);
```

#### `tasks`
Core content table. Each row is one task a student can attempt.

```sql
CREATE TABLE tasks (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title       TEXT NOT NULL,                 -- 5-120 chars
  description TEXT NOT NULL,                 -- min 20 chars
  difficulty  TEXT NOT NULL
                CHECK (difficulty IN ('easy', 'medium', 'hard')),
  is_active   BOOLEAN NOT NULL DEFAULT TRUE,
  created_by  UUID REFERENCES auth.users(id),
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);
```

#### `task_categories`
Many-to-many join: a task can belong to multiple categories.

```sql
CREATE TABLE task_categories (
  task_id     UUID REFERENCES tasks(id) ON DELETE CASCADE,
  category_id UUID REFERENCES categories(id) ON DELETE CASCADE,
  PRIMARY KEY (task_id, category_id)
);
```

#### `solutions`
One solution per task (1-to-1). Stored separately so RLS can control access.

```sql
CREATE TABLE solutions (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  task_id     UUID NOT NULL UNIQUE REFERENCES tasks(id) ON DELETE CASCADE,
  content     TEXT NOT NULL,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);
```

#### `prerequisites`
Self-referential join on `tasks`. Represents "task B requires task A first".

```sql
CREATE TABLE prerequisites (
  task_id          UUID REFERENCES tasks(id) ON DELETE CASCADE,
  required_task_id UUID REFERENCES tasks(id) ON DELETE CASCADE,
  PRIMARY KEY (task_id, required_task_id),
  CHECK (task_id <> required_task_id)
);
```

#### `profiles`
Extends `auth.users`. Created automatically via a Supabase trigger on signup.

```sql
CREATE TABLE profiles (
  id         UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username   TEXT,
  role       TEXT NOT NULL DEFAULT 'student'
               CHECK (role IN ('student', 'admin')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### `user_progress`
Tracks which tasks each student has completed.

```sql
CREATE TABLE user_progress (
  user_id      UUID REFERENCES profiles(id) ON DELETE CASCADE,
  task_id      UUID REFERENCES tasks(id) ON DELETE CASCADE,
  completed_at TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (user_id, task_id)
);
```

### 1.3 Trigger — Auto-Create Profile on Signup

```sql
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO profiles (id) VALUES (NEW.id);
  RETURN NEW;
END;
$$;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE handle_new_user();
```

### 1.4 Helper Function — is_admin()

Used by RLS policies to avoid infinite recursion when admin policies on the `profiles` table query `profiles` itself.

```sql
CREATE OR REPLACE FUNCTION is_admin()
RETURNS BOOLEAN LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM profiles
    WHERE id = auth.uid() AND role = 'admin'
  );
END;
$$;
```

---

## 2. Row Level Security Policies

RLS is **enabled on all tables**. The `anon` key is safe to use in the browser because RLS enforces per-user boundaries. All admin policies use the `is_admin()` SECURITY DEFINER function instead of direct subqueries on `profiles` to prevent infinite recursion.

**Authentication check:** Policies use `auth.uid() IS NOT NULL` instead of `auth.role() = 'authenticated'` for compatibility with newer Supabase versions.

```sql
-- Tasks: authenticated users read active tasks; admins full access
CREATE POLICY "Students read active tasks"
  ON tasks FOR SELECT
  USING (auth.uid() IS NOT NULL AND is_active = TRUE);

CREATE POLICY "Admin full access on tasks"
  ON tasks FOR ALL
  USING (is_admin());

-- Solutions: authenticated users can read
CREATE POLICY "Students read solutions"
  ON solutions FOR SELECT
  USING (auth.uid() IS NOT NULL);

CREATE POLICY "Admin full access on solutions"
  ON solutions FOR ALL
  USING (is_admin());

-- user_progress: each user can only see and write their own rows
CREATE POLICY "Own progress select"
  ON user_progress FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Own progress insert"
  ON user_progress FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Admin read all progress"
  ON user_progress FOR SELECT
  USING (is_admin());

-- Profiles: users read own; admins full access
CREATE POLICY "Users can read own profile"
  ON profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Admin full access on profiles"
  ON profiles FOR ALL
  USING (is_admin());
```

---

## 3. API / Client Interactions

The app uses the `supabase-js` v2 SDK loaded via CDN. There is no custom REST API or backend server.

### 3.1 Authentication Flow

```
Browser                         Supabase Auth
  |  signUp(email, pw)              |
  |-------------------------------->|
  |  <-- confirmation email sent    |
  |                                 |
  |  signInWithPassword()           |
  |-------------------------------->|
  |  <-- JWT session                |
  |                                 |
  |  onAuthStateChange()  (persists across reloads)
```

### 3.2 Task Queries

**List tasks (with category filter and prerequisites):**

```js
// No filter
const { data: tasks } = await _supabase
  .from('tasks')
  .select('id, title, description, difficulty, task_categories(category_id), prerequisites!prerequisites_task_id_fkey(required_task_id)')
  .eq('is_active', true)
  .order('created_at', { ascending: true });

// With category filter (uses !inner join)
const { data: tasks } = await _supabase
  .from('tasks')
  .select('id, title, description, difficulty, task_categories!inner(category_id), prerequisites!prerequisites_task_id_fkey(required_task_id)')
  .eq('is_active', true)
  .eq('task_categories.category_id', categoryId)
  .order('created_at', { ascending: true });
```

> **Important:** The `prerequisites` table has two foreign keys to `tasks`. Always use the explicit FK hint `prerequisites!prerequisites_task_id_fkey` to avoid ambiguous relationship errors from PostgREST.

### 3.3 Solution Flow

Solutions are lazy-loaded only when the student clicks "Show Solution":

```js
const { data } = await _supabase
  .from('solutions')
  .select('content')
  .eq('task_id', taskId)
  .single();
```

### 3.4 User Progress

```js
// Mark task complete
await _supabase
  .from('user_progress')
  .upsert({ user_id: userId, task_id: taskId });

// Load all completed tasks (for prereq checking)
const { data: progress } = await _supabase
  .from('user_progress')
  .select('task_id')
  .eq('user_id', userId);
const completedIds = new Set(progress.map(p => p.task_id));
```

### 3.5 Admin Role Check

Every admin page checks the role on load:

```js
async function checkIsAdmin() {
  const user = await getCurrentUser();
  if (!user) return false;
  const { data: profile } = await _supabase
    .from('profiles')
    .select('role')
    .eq('id', user.id)
    .single();
  return profile && profile.role === 'admin';
}
```

---

## 4. UI / UX Requirements

### 4.1 Pages and Routes

| File | Route | Description |
|---|---|---|
| `login.html` | `/login.html` | Sign up / sign in with password toggle |
| `index.html` | `/` | Task list with category filter and search |
| `task.html` | `/task.html?id=<uuid>` | Task detail with Markdown description and solution toggle |
| `admin.html` | `/admin.html` | Admin dashboard with sidebar navigation |

All pages redirect unauthenticated users to `/login.html`.

### 4.2 Task List Page (`index.html`)

- **Navbar:** App name, logged-in user email, Admin link (for admins), Sign Out button.
- **Search bar:** Real-time search with debounce (200ms) across titles and descriptions.
- **Category filter bar:** Horizontal scrollable pill buttons; "All" selected by default.
- **Task count:** Shows number of visible tasks.
- **Task grid:** Responsive card grid (1 col mobile, 2 col tablet, 3 col desktop). Cards show task number, title, description preview, difficulty badge, and completion/locked status.
- **Empty state:** Friendly message with icon if no tasks match.

### 4.3 Task Detail Page (`task.html`)

Layout (top to bottom):

1. Back link to task list.
2. Task title and difficulty badge.
3. Category badges.
4. **Prerequisites section** — list of required tasks; green check if complete, lock icon if not.
5. Task description (Markdown rendered as HTML via `renderMarkdown()`).
6. **"Show Solution" button** — toggles visibility with `aria-expanded`.
7. Solution block (Markdown rendered).
8. **"Mark as Complete"** button — disabled if task is locked.

### 4.4 Admin Dashboard (`admin.html`)

Sidebar sections (collapses to horizontal tabs on mobile):

- **Stats row:** 4 stat cards (Tasks, Categories, Students, Solutions).
- **Tasks** — table with search, Edit/Delete buttons; "Add Task" modal with category checkboxes.
- **Categories** — table with task counts; "Add Category" modal.
- **Solutions** — table with search; Markdown editor modal with Write/Preview tabs and toolbar.
- **Prerequisites** — dual-select dropdowns to link tasks; cycle detection; existing links table.
- **Students** — read-only table with completion counts.

### 4.5 Login Page (`login.html`)

- Gradient background (`linear-gradient(135deg, #667eea, #764ba2)`).
- Card with Sign In / Sign Up tabs.
- Password visibility toggle buttons.
- Inline error/success banners (no alert boxes).
- Password minimum 8 characters, confirm password matching on signup.

---

## 5. Validation Rules and Edge Cases

### Client-Side Validation

| Field | Rule |
|---|---|
| Task title | Required; 5-120 characters; trimmed |
| Task description | Required; >= 20 characters |
| Difficulty | Must be one of `easy`, `medium`, `hard` |
| Category name | Required; 2-60 characters; unique (checked against DB) |
| Solution content | Required; >= 10 characters |
| Email | Valid email format (browser `type="email"` + Supabase validates) |
| Password | >= 8 characters (Supabase Auth default minimum) |

### Edge Cases

| Case | Handling |
|---|---|
| Task has no solution | Detail page shows "No solution added yet." |
| Task has no prerequisites | Prerequisites section hidden entirely |
| Student marks task complete when prereqs not met | Button disabled with explanatory text |
| Circular prerequisite chain (A->B->A) | Admin UI checks for cycles before saving; shows error |
| Admin deletes a task with progress rows | `ON DELETE CASCADE` removes progress rows |
| Category deleted with assigned tasks | `task_categories` rows cascade-deleted; tasks remain |
| Network failure during data fetch | Error banner: "Could not load tasks." |
| Session expired mid-session | `onAuthStateChange` detects `SIGNED_OUT` and redirects |
| Duplicate category name | UI shows "A category with this name already exists." |

---

## 6. Performance Notes

- **Select only needed columns** — task list fetches `id, title, description, difficulty` plus relations; not `SELECT *`.
- **Lazy-load solutions** — solution content is fetched only on "Show Solution" click.
- **Batch prerequisite check** — `user_progress` is fetched once per page load into a `Set` for O(1) lookups.
- **Search debounce** — 200ms debounce prevents excessive DOM updates.
- **Indexes** on all foreign keys and commonly filtered columns (`difficulty`, `is_active`).

---

## 7. Security Notes

- The Supabase `anon` key is safe in client-side JavaScript; RLS policies are the enforcement layer.
- Never use the `service_role` key in client-side code — it bypasses RLS entirely.
- Admin access enforced at the database level via `is_admin()` SECURITY DEFINER function.
- `handle_new_user()` trigger uses `SECURITY DEFINER` with `SET search_path = public` for safety.
- Passwords are never handled by the application; Supabase Auth manages hashing (bcrypt).
- Solution content is not embedded in page HTML; fetched on demand.

---

## 8. Known Supabase Quirks

| Issue | Solution |
|---|---|
| SQL Editor auto-appends `ALTER TABLE ... ENABLE ROW LEVEL SECURITY` | Click "Run without RLS" button |
| `auth.role() = 'authenticated'` doesn't work in newer Supabase | Use `auth.uid() IS NOT NULL` instead |
| Admin RLS policies querying `profiles` cause infinite recursion | Use `is_admin()` SECURITY DEFINER function |
| `prerequisites` table has two FKs to `tasks` (ambiguous join) | Use explicit FK hint: `prerequisites!prerequisites_task_id_fkey(required_task_id)` |
| `handle_new_user()` trigger fails without `search_path` | Add `SET search_path = public` to function |
| `BEGIN;`/`COMMIT;` wrappers fail in SQL Editor | Remove transaction wrappers |

---

## 9. Deployment Steps

### Static Hosting (Netlify example)

1. Push repository to GitHub.
2. Connect the repository to Netlify.
3. Set build command: *(none — static site)*.
4. Set publish directory: `/` (root).
5. Deploy `config.js` securely (not committed to repo).
6. Configure **Supabase > Auth > URL Configuration**:
   - Site URL: `https://your-site.netlify.app`
   - Redirect URLs: `https://your-site.netlify.app/**`
7. Run schema and seed SQL on the live Supabase project.
8. Test all acceptance criteria from `scope.md`.
