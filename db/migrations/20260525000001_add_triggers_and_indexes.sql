-- migrate:up

-- ─────────────────────────────────────────
-- INDEXES
-- ─────────────────────────────────────────

-- users: fast lookup by email (login)
CREATE INDEX idx_users_email ON users (email);

-- projects: filter by owner and status
CREATE INDEX idx_projects_owner_id ON projects (owner_id);
CREATE INDEX idx_projects_status   ON projects (status);

-- tasks: filter by project, assignee, status, due_date
CREATE INDEX idx_tasks_project_id  ON tasks (project_id);
CREATE INDEX idx_tasks_assignee_id ON tasks (assignee_id);
CREATE INDEX idx_tasks_status      ON tasks (status);
CREATE INDEX idx_tasks_due_date    ON tasks (due_date);

-- project_members: lookup all projects a user belongs to
CREATE INDEX idx_project_members_user_id ON project_members (user_id);


-- ─────────────────────────────────────────
-- TRIGGER FUNCTION: auto-update updated_at
-- ─────────────────────────────────────────

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


-- ─────────────────────────────────────────
-- TRIGGERS: updated_at on every table
-- ─────────────────────────────────────────

CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_user_profiles_updated_at
    BEFORE UPDATE ON user_profiles
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_projects_updated_at
    BEFORE UPDATE ON projects
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_tasks_updated_at
    BEFORE UPDATE ON tasks
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_project_members_updated_at
    BEFORE UPDATE ON project_members
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();


-- ─────────────────────────────────────────
-- TRIGGER FUNCTION: prevent duplicate project owner as non-owner member
-- ─────────────────────────────────────────

CREATE OR REPLACE FUNCTION enforce_owner_role()
RETURNS TRIGGER AS $$
BEGIN
    -- If the user being added is the project owner, force role = 'owner'
    IF EXISTS (
        SELECT 1 FROM projects
        WHERE id = NEW.project_id AND owner_id = NEW.user_id
    ) THEN
        NEW.role = 'owner';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_enforce_owner_role
    BEFORE INSERT OR UPDATE ON project_members
    FOR EACH ROW EXECUTE FUNCTION enforce_owner_role();


-- migrate:down

-- Drop triggers
DROP TRIGGER IF EXISTS trg_users_updated_at          ON users;
DROP TRIGGER IF EXISTS trg_user_profiles_updated_at  ON user_profiles;
DROP TRIGGER IF EXISTS trg_projects_updated_at       ON projects;
DROP TRIGGER IF EXISTS trg_tasks_updated_at          ON tasks;
DROP TRIGGER IF EXISTS trg_project_members_updated_at ON project_members;
DROP TRIGGER IF EXISTS trg_enforce_owner_role        ON project_members;

-- Drop trigger functions
DROP FUNCTION IF EXISTS set_updated_at();
DROP FUNCTION IF EXISTS enforce_owner_role();

-- Drop indexes
DROP INDEX IF EXISTS idx_users_email;
DROP INDEX IF EXISTS idx_projects_owner_id;
DROP INDEX IF EXISTS idx_projects_status;
DROP INDEX IF EXISTS idx_tasks_project_id;
DROP INDEX IF EXISTS idx_tasks_assignee_id;
DROP INDEX IF EXISTS idx_tasks_status;
DROP INDEX IF EXISTS idx_tasks_due_date;
DROP INDEX IF EXISTS idx_project_members_user_id;
