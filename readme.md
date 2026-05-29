# TaskTrack — Student Task Management App

A lightweight, browser-based task-tracking application built for students. TaskTrack lets learners browse, complete, and reflect on structured tasks organised by category, with solutions hidden by default and prerequisites enforced so students progress at the right pace.

---

## Goals

- Give students a single, distraction-free place to find and complete learning tasks.
- Protect solutions until a student is ready to reveal them.
- Enforce prerequisite ordering so no one skips foundational work.
- Provide instructors with an admin panel to manage content without touching code.

## Intended Audience

| Role | Description |
|---|---|
| **Students** | Primary users; browse tasks, mark progress, reveal solutions |
| **Instructors / Admins** | Manage tasks, categories, and solutions via admin panel |
| **Developers** | Extend or self-host the app |

---

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | HTML, CSS, Vanilla JavaScript (no framework, no build step) |
| Backend / Database | [Supabase](https://supabase.com) (PostgreSQL, Row Level Security, Auth) |
| Authentication | Supabase Auth — email/password with email confirmation |
| Hosting | Any static host (Netlify, Vercel, GitHub Pages, or VS Code Live Server locally) |

> **Why Supabase?** It provides a fully managed PostgreSQL database, built-in auth, and a JavaScript client library — no custom server needed, making it ideal for student projects and solo developers.

---

## Features

### Student-Facing
- **Task list** — browse all available tasks with search and category filtering.
- **Task detail** — view description (Markdown rendered), difficulty badge, and prerequisites; mark as complete.
- **Solution toggle** — solutions are hidden by default; revealed on demand with a single click.
- **Prerequisite enforcement** — locked tasks display which tasks must be completed first.
- **Category filter** — horizontal scrollable category bar to filter tasks by topic.
- **Search** — real-time search across task titles and descriptions with debounce.
- **Email authentication** — sign up and log in via Supabase Auth; progress is saved per user.
- **Responsive layout** — works on desktop, tablet, and mobile browsers.

### Admin Panel
- **Dashboard stats** — total tasks, categories, students, and solutions at a glance.
- **Task CRUD** — create, edit, delete tasks with category assignment via checkboxes.
- **Category CRUD** — manage categories; see task counts per category.
- **Solution editor** — Markdown editor with live preview, toolbar (bold, italic, code, headings, lists, links).
- **Prerequisite management** — define prerequisite chains with cycle detection.
- **Student overview** — view enrolled students and completion stats (read-only).
- **Search/filter** — search tasks and solutions tables in the admin panel.

---

## Architecture Overview

```
+-----------------------------+
|        Browser (Client)     |
|  HTML / CSS / JavaScript    |
|  supabase-js SDK (CDN)      |
+-------------+---------------+
              | HTTPS (REST)
              v
+-----------------------------+
|         Supabase            |
|  +---------------------+   |
|  |   PostgreSQL DB      |   |
|  |  tasks, categories, |   |
|  |  solutions, prereqs |   |
|  +---------------------+   |
|  +---------------------+   |
|  |   Supabase Auth      |   |
|  |  (JWT, email/pw)    |   |
|  +---------------------+   |
|  +---------------------+   |
|  |   Row Level Security |   |
|  |  + is_admin() fn    |   |
|  +---------------------+   |
+-----------------------------+
```

All data access goes through the `supabase-js` client loaded via CDN. Row Level Security (RLS) policies enforce per-user boundaries. An `is_admin()` SECURITY DEFINER function prevents infinite recursion in admin policies that query the profiles table.

---

## Setup & Installation

### Prerequisites
- A free [Supabase account](https://supabase.com)
- A modern web browser
- (Optional) [VS Code + Live Server](https://marketplace.visualstudio.com/items?itemName=ritwickdey.LiveServer) for local development

### 1. Clone the Repository

```bash
git clone https://github.com/your-org/tasktrack.git
cd tasktrack
```

### 2. Create a Supabase Project

1. Log in to [supabase.com](https://supabase.com) and create a new project.
2. Note your **Project URL** and **anon public key** from **Settings > API**.

### 3. Configure Credentials

Copy the example config file and fill in your keys:

```bash
cp config.example.js config.js
```

Edit `config.js`:

```js
const SUPABASE_URL = 'https://your-project.supabase.co';
const SUPABASE_ANON_KEY = 'your-anon-key-here';
```

> **Never commit `config.js` to version control.** It is already listed in `.gitignore`.

### 4. Initialise the Database

1. Go to **Database > SQL Editor > New Query** in Supabase.
2. Paste the contents of `db/schema.sql` and click **"Run without RLS"**.

The schema creates all tables, triggers, indexes, the `is_admin()` helper function, and RLS policies.

### 5. (Optional) Seed Sample Data

Paste `db/seed.sql` into the SQL editor and run it to load example tasks and categories.

### 6. Configure Auth URLs

In **Supabase > Authentication > URL Configuration**:
- **Site URL**: Set to your local dev URL (e.g. `http://127.0.0.1:5500`)
- **Redirect URLs**: Add `http://127.0.0.1:5500/**`

### 7. Run Locally

Open `index.html` with Live Server or any static file server. No build step required.

### 8. Create an Admin User

1. Sign up through the app's login page.
2. Confirm your email.
3. In Supabase **Table Editor > profiles**, find your user row and change `role` from `student` to `admin`.
4. Refresh the app — you'll see the "Admin" link in the navbar.

---

## Basic Usage

1. **Sign up** with your email address on the login page.
2. Confirm your email (check your inbox).
3. **Browse tasks** on the main dashboard, filtered by category or searched by keyword.
4. Click a task to open its **detail page** — read the description and attempt it.
5. When ready, click **"Show Solution"** to reveal the answer.
6. Mark the task **Complete** to unlock any tasks that depended on it.

---

## Project Structure

```
tasktrack/
+-- index.html          # Task list page (student dashboard)
+-- task.html           # Task detail page
+-- login.html          # Auth page (sign up / sign in)
+-- admin.html          # Admin dashboard
+-- css/
|   +-- styles.css      # Complete stylesheet
+-- js/
|   +-- supabase.js     # Supabase client, auth helpers, is_admin check
|   +-- auth.js         # Login/signup form logic
|   +-- tasks.js        # Task list & task detail page logic
|   +-- categories.js   # Category filter bar
|   +-- admin.js        # Admin panel (CRUD, markdown editor, stats)
+-- db/
|   +-- schema.sql      # Full database schema + RLS policies + is_admin()
|   +-- seed.sql        # Sample data (categories + tasks)
+-- config.example.js   # Template for Supabase credentials
+-- config.js           # Your keys (git-ignored)
+-- .gitignore
```

---

## Security

- The Supabase `anon` key is safe in client-side code because RLS policies are the enforcement layer.
- Admin access is enforced at the database level via `is_admin()` SECURITY DEFINER function, not just the UI.
- Students can only read/write their own `user_progress` rows.
- Passwords are hashed by Supabase Auth (bcrypt); the app never handles raw passwords.
- Solution content is fetched on demand (not embedded in HTML).

---

## Future Enhancements

- **Progress dashboard** — visual charts showing completion rate per category.
- **Difficulty ratings** — student-submitted ratings after completing a task.
- **Magic link auth** — passwordless login via Supabase magic links.
- **Realtime updates** — Supabase Realtime subscriptions for live task list refresh.
- **Export** — download personal progress as CSV.
- **Dark mode** — CSS custom property toggle.

---

## Contributing

Contributions are welcome! Please:

1. Fork the repository and create a feature branch (`git checkout -b feature/my-feature`).
2. Follow the existing code style (no framework dependencies, plain JS).
3. Test your changes locally before opening a pull request.
4. Open a PR with a clear description of what was changed and why.

For bugs or feature requests, open a GitHub Issue.

---

## License

This project is released under the [MIT License](LICENSE). You are free to use, modify, and distribute it for educational and personal projects.
