-- TaskTrack — Full Database Schema
-- Run this in the Supabase SQL Editor (Database > SQL Editor > New Query)
-- Click "Run without RLS" if prompted about enabling RLS.

-- Enable UUID generation
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

------------------------------------------------------------
-- TABLES
------------------------------------------------------------

-- Categories
CREATE TABLE categories (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name        TEXT NOT NULL UNIQUE,
  description TEXT,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- Tasks
CREATE TABLE tasks (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title       TEXT NOT NULL,
  description TEXT NOT NULL,
  difficulty  TEXT NOT NULL CHECK (difficulty IN ('easy', 'medium', 'hard')),
  is_active   BOOLEAN NOT NULL DEFAULT TRUE,
  created_by  UUID REFERENCES auth.users(id),
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

-- Task <-> Category (many-to-many)
CREATE TABLE task_categories (
  task_id     UUID REFERENCES tasks(id) ON DELETE CASCADE,
  category_id UUID REFERENCES categories(id) ON DELETE CASCADE,
  PRIMARY KEY (task_id, category_id)
);

-- Solutions (one per task)
CREATE TABLE solutions (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  task_id     UUID NOT NULL UNIQUE REFERENCES tasks(id) ON DELETE CASCADE,
  content     TEXT NOT NULL,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

-- Prerequisites (self-join on tasks)
CREATE TABLE prerequisites (
  task_id          UUID REFERENCES tasks(id) ON DELETE CASCADE,
  required_task_id UUID REFERENCES tasks(id) ON DELETE CASCADE,
  PRIMARY KEY (task_id, required_task_id),
  CHECK (task_id <> required_task_id)
);

-- User profiles (extends auth.users)
CREATE TABLE profiles (
  id         UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username   TEXT,
  role       TEXT NOT NULL DEFAULT 'student' CHECK (role IN ('student', 'admin')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- User progress
CREATE TABLE user_progress (
  user_id      UUID REFERENCES profiles(id) ON DELETE CASCADE,
  task_id      UUID REFERENCES tasks(id) ON DELETE CASCADE,
  completed_at TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (user_id, task_id)
);

------------------------------------------------------------
-- TRIGGER: Auto-create profile on signup
------------------------------------------------------------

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

------------------------------------------------------------
-- TRIGGER: Auto-update updated_at on tasks
------------------------------------------------------------

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

CREATE TRIGGER tasks_updated_at
  BEFORE UPDATE ON tasks
  FOR EACH ROW EXECUTE PROCEDURE update_updated_at();

CREATE TRIGGER solutions_updated_at
  BEFORE UPDATE ON solutions
  FOR EACH ROW EXECUTE PROCEDURE update_updated_at();

------------------------------------------------------------
-- INDEXES
------------------------------------------------------------

CREATE INDEX idx_task_categories_category ON task_categories(category_id);
CREATE INDEX idx_task_categories_task     ON task_categories(task_id);
CREATE INDEX idx_user_progress_user       ON user_progress(user_id);
CREATE INDEX idx_user_progress_task       ON user_progress(task_id);
CREATE INDEX idx_prerequisites_task       ON prerequisites(task_id);
CREATE INDEX idx_prerequisites_required   ON prerequisites(required_task_id);
CREATE INDEX idx_tasks_difficulty         ON tasks(difficulty);
CREATE INDEX idx_tasks_is_active          ON tasks(is_active);

------------------------------------------------------------
-- HELPER FUNCTION: is_admin()
-- SECURITY DEFINER avoids infinite recursion when RLS
-- policies on profiles reference profiles itself.
------------------------------------------------------------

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

------------------------------------------------------------
-- ROW LEVEL SECURITY
------------------------------------------------------------

ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE solutions ENABLE ROW LEVEL SECURITY;
ALTER TABLE prerequisites ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_progress ENABLE ROW LEVEL SECURITY;

-- PROFILES
CREATE POLICY "Users can read own profile"
  ON profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Admin full access on profiles"
  ON profiles FOR ALL
  USING (is_admin());

-- CATEGORIES: all authenticated users can read
CREATE POLICY "Authenticated users read categories"
  ON categories FOR SELECT
  USING (auth.uid() IS NOT NULL);

CREATE POLICY "Admin full access on categories"
  ON categories FOR ALL
  USING (is_admin());

-- TASKS: authenticated users read active tasks; admins full access
CREATE POLICY "Students read active tasks"
  ON tasks FOR SELECT
  USING (auth.uid() IS NOT NULL AND is_active = TRUE);

CREATE POLICY "Admin full access on tasks"
  ON tasks FOR ALL
  USING (is_admin());

-- TASK_CATEGORIES
CREATE POLICY "Authenticated users read task_categories"
  ON task_categories FOR SELECT
  USING (auth.uid() IS NOT NULL);

CREATE POLICY "Admin full access on task_categories"
  ON task_categories FOR ALL
  USING (is_admin());

-- SOLUTIONS: authenticated users can read
CREATE POLICY "Students read solutions"
  ON solutions FOR SELECT
  USING (auth.uid() IS NOT NULL);

CREATE POLICY "Admin full access on solutions"
  ON solutions FOR ALL
  USING (is_admin());

-- PREREQUISITES
CREATE POLICY "Authenticated users read prerequisites"
  ON prerequisites FOR SELECT
  USING (auth.uid() IS NOT NULL);

CREATE POLICY "Admin full access on prerequisites"
  ON prerequisites FOR ALL
  USING (is_admin());

-- USER_PROGRESS: each user manages only their own rows
CREATE POLICY "Own progress select"
  ON user_progress FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Own progress insert"
  ON user_progress FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Own progress delete"
  ON user_progress FOR DELETE
  USING (auth.uid() = user_id);

CREATE POLICY "Admin read all progress"
  ON user_progress FOR SELECT
  USING (is_admin());
