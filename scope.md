# TaskTrack — Project Scope

This document defines what is and is not being built, the phased delivery plan, non-functional requirements, constraints, and the criteria used to judge success.

---

## 1. In-Scope Features

The following features are committed to across the full project lifecycle.

### Phase 1 — MVP (Student Experience) [COMPLETE]

| # | Feature | Notes |
|---|---|---|
| 1 | User registration and login | Email/password via Supabase Auth |
| 2 | Email confirmation flow | Supabase sends confirmation email automatically |
| 3 | Task list page | Shows all tasks with search; sortable by category |
| 4 | Task detail page | Title, description (Markdown), difficulty, prerequisites |
| 5 | Solution visibility toggle | Hidden by default; revealed on click |
| 6 | Mark task complete | Stored per user in `user_progress` table |
| 7 | Prerequisite enforcement | Locked tasks shown with reason; unlocked when prereqs met |
| 8 | Category filter | Horizontal scrollable filter bar |
| 9 | Responsive layout | Works on desktop, tablet, and mobile browsers |
| 10 | Basic error handling | Auth errors, missing tasks, network failures |

### Phase 2 — Admin Panel [COMPLETE]

| # | Feature | Notes |
|---|---|---|
| 11 | Admin login | Same Supabase Auth; admin role checked via `is_admin()` function |
| 12 | Task CRUD | Create, edit, delete tasks with category assignment |
| 13 | Solution CRUD | Markdown editor with live preview and toolbar |
| 14 | Category CRUD | Add, rename, remove categories; task count display |
| 15 | Prerequisite management | Assign/remove links with cycle detection |
| 16 | Student progress overview | Read-only list of students and completion counts |
| 17 | Dashboard stats | Task, category, student, and solution counts |
| 18 | Admin search | Filter tasks and solutions tables |

### Phase 3 — Enhancements *(Stretch Goals)*

| # | Feature |
|---|---|
| 19 | Student difficulty ratings |
| 20 | Progress visualisation (charts) |
| 21 | Magic link / passwordless auth |
| 22 | Dark mode |
| 23 | CSV progress export |

---

## 2. Out-of-Scope Features

The following are explicitly **not** being built in this project:

- **Real-time collaboration** — students working on tasks simultaneously (no live co-editing).
- **Video or rich media uploads** — task content is text and code only; no file storage.
- **Payment or subscription gating** — all features are free; no Stripe integration.
- **Native mobile app** — web-only; no React Native or Flutter build.
- **Third-party OAuth** — no Google/GitHub SSO (may be added later).
- **Automated grading / code execution** — solutions are text-based; no sandboxed runners.
- **Discussion forums or comments** — no social or messaging features.
- **Notifications / push alerts** — no email reminders or browser push notifications.
- **Multi-language / i18n** — English only.
- **Custom domain email** — Supabase's default transactional email is used as-is.

---

## 3. Milestones and Phases

```
Phase 1 — MVP [DONE]       Phase 2 — Admin [DONE]        Phase 3 — Enhancements
---------------------       ----------------------        ----------------------
DB schema & seed data       Admin auth + role check       Difficulty ratings
Auth flow (login/out)       Task CRUD + categories        Progress charts
Task list + search          Solution CRUD + MD editor     Dark mode
Task detail page            Category CRUD                 CSV export
Solution toggle             Prerequisite editor
Mark complete               Student progress view
Prereq locking              Dashboard stats + search
Category filter
Responsive design
```

---

## 4. Non-Functional Requirements

### Security
- All database access uses the Supabase `anon` key + Row Level Security (RLS). No secret service-role key is ever exposed to the browser.
- Students can only read/write their own `user_progress` rows.
- Admin access is enforced at the RLS policy level via an `is_admin()` SECURITY DEFINER function, not just the UI.
- Passwords are hashed by Supabase Auth (bcrypt); the application never stores or handles raw passwords.
- The `config.js` file containing API keys is `.gitignore`-d; a `config.example.js` template is committed instead.

### Data Validation
- All form inputs are validated client-side before any Supabase call.
- Task titles: required, 5-120 characters.
- Descriptions: required, minimum 20 characters.
- Difficulty: must be one of `easy | medium | hard`.
- Prerequisite chains must not form cycles (validated on save in the admin panel).
- Emails validated by Supabase Auth; no custom regex needed.

### Accessibility
- Semantic HTML5 elements throughout (`<main>`, `<nav>`, `<article>`, `<button>`).
- All interactive elements reachable and operable by keyboard.
- Solution toggle button has clear `aria-expanded` state.
- Minimum contrast ratio of 4.5:1 for body text (WCAG 2.1 AA).

### Responsiveness
- Single-column layout on screens < 640px (mobile).
- Two-column grid on screens >= 640px, three-column on >= 960px.
- Admin sidebar collapses to horizontal tabs on mobile (<768px).
- No horizontal scrolling at any supported viewport width.
- Touch targets >= 44x44px on mobile.

### Performance
- Initial page load (task list) under 2 seconds on standard broadband.
- Supabase queries include only needed columns (no `SELECT *` in production code).
- Category filter applied via Supabase query parameter, not client-side filtering.
- Solutions lazy-loaded only when student clicks "Show Solution".
- Search debounced at 200ms to avoid excessive re-renders.

---

## 5. Constraints and Assumptions

| Constraint / Assumption | Detail |
|---|---|
| **Database** | Supabase uses PostgreSQL. Queries use PostgreSQL syntax; `uuid_generate_v4()` for primary keys. |
| **No custom server** | The app is 100% static files + Supabase. There is no Node.js or Python backend. |
| **Supabase JS SDK** | Loaded via CDN (`https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2`). No npm/build step. |
| **Hosting** | Static hosting (Netlify, GitHub Pages, or Live Server locally). |
| **Browser support** | Modern evergreen browsers only (Chrome, Firefox, Safari, Edge — last 2 major versions). |
| **Single Supabase project** | One Supabase project serves both student and admin functionality. |
| **Admin role is manual** | Admin users are promoted by setting `role = 'admin'` in the `profiles` table. No self-service admin registration. |
| **No offline support** | The app requires an internet connection; no service worker or local cache. |
| **Supabase free tier** | Supabase pauses inactive projects on the free tier after 1 week. |

---

## 6. Success Criteria and Acceptance Tests

### Phase 1 — MVP

| # | Acceptance Test | Pass Condition |
|---|---|---|
| AT-01 | Student registers with a new email | Account created; confirmation email received |
| AT-02 | Student logs in with confirmed account | Redirected to task list; session persists on refresh |
| AT-03 | Task list loads | All seeded tasks visible; sorted by default order |
| AT-04 | Category filter applied | Only tasks in selected category shown |
| AT-05 | Task detail opens | Title, description, difficulty, prerequisite list displayed |
| AT-06 | Solution hidden on load | Solution text not visible; button reads "Show Solution" |
| AT-07 | Solution revealed on click | Solution becomes visible; button reads "Hide Solution" |
| AT-08 | Prerequisite task locked | Task with unmet prereqs shows locked state and lists required tasks |
| AT-09 | Completing a task unlocks dependents | After marking prereq complete, dependent task becomes accessible |
| AT-10 | Unauthenticated access redirected | Visiting task pages without a session redirects to login |
| AT-11 | Search filters tasks | Typing in search bar filters visible tasks in real-time |

### Phase 2 — Admin Panel

| # | Acceptance Test | Pass Condition |
|---|---|---|
| AT-12 | Admin logs in | Sees admin dashboard; student without admin role is redirected |
| AT-13 | Admin creates a task | Task appears in student task list immediately |
| AT-14 | Admin edits a task | Changes reflected on task detail page |
| AT-15 | Admin assigns categories | Task-category checkboxes save correctly |
| AT-16 | Admin deletes a task | Task removed; associated data cascade-deleted |
| AT-17 | Admin adds a category | Category appears in student filter bar |
| AT-18 | Admin creates solution | Markdown editor saves; preview renders correctly |
| AT-19 | Admin sets a prerequisite | Target task locked for students who haven't completed prereq |
| AT-20 | Cycle detection | Adding a circular prerequisite shows error |
| AT-21 | Admin views student progress | Can see student list with completion counts |

### Non-Functional

| # | Acceptance Test | Pass Condition |
|---|---|---|
| AT-22 | RLS enforcement | Student JWT cannot read another student's progress |
| AT-23 | Page load time | Task list loads in < 2s on simulated fast 3G |
| AT-24 | Mobile layout | No horizontal scroll on 375px viewport; all buttons tappable |
| AT-25 | Keyboard navigation | Tab order logical; solution toggle operable without mouse |
