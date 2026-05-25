# Sriniously — Database

PostgreSQL database setup for the Sriniously backend, managed with [dbmate](https://github.com/amacneil/dbmate) for schema migrations.

---

## Tech Stack

| Tool          | Purpose                                |
| ------------- | -------------------------------------- |
| PostgreSQL 18 | Relational database                    |
| dbmate        | Migration tool (framework-independent) |
| pgAdmin       | GUI to inspect the database            |

---

## Prerequisites

- PostgreSQL running on `localhost:5432`
- [Scoop](https://scoop.sh/) (Windows package manager)
- dbmate installed via Scoop:
  ```powershell
  scoop install dbmate
  ```

---

## Setup

1. **Clone the repo and navigate to this folder**

2. **Create the `.env` file** (already exists, do not commit it):

   ```
   DATABASE_URL=postgresql://postgres:<password>@localhost:5432/sriniously_db?sslmode=disable
   ```

3. **Run all migrations** (creates the database, tables, indexes, triggers and seeds test data):
   ```powershell
   dbmate up
   ```

---

## Project Structure

```
Database/
├── .env                        # Database connection URL (git-ignored)
├── .gitignore
├── README.md
└── db/
    ├── schema.sql              # Auto-generated full schema snapshot
    └── migrations/
        ├── 20260523020545_create_user_table.sql      # Schema: tables & enums
        ├── 20260523110814_seed_data.sql               # Test/seed data
        └── 20260525000001_add_triggers_and_indexes.sql # Indexes & triggers
```

---

## Database Schema

### Enum Types

| Type             | Values                                             |
| ---------------- | -------------------------------------------------- |
| `project_status` | `active`, `completed`, `archived`                  |
| `task_status`    | `pending`, `in_progress`, `completed`, `cancelled` |
| `member_role`    | `owner`, `admin`, `member`                         |

### Tables

#### `users`

| Column          | Type        | Notes                       |
| --------------- | ----------- | --------------------------- |
| `id`            | UUID        | Primary key, auto-generated |
| `email`         | TEXT        | Unique, not null            |
| `full_name`     | TEXT        | Not null                    |
| `password_hash` | TEXT        | Not null                    |
| `created_at`    | TIMESTAMPTZ | Auto-set                    |
| `updated_at`    | TIMESTAMPTZ | Auto-updated via trigger    |

#### `user_profiles`

One-to-one with `users`.

| Column       | Type | Notes                                 |
| ------------ | ---- | ------------------------------------- |
| `user_id`    | UUID | PK + FK → `users.id` (CASCADE delete) |
| `avatar_url` | TEXT | Optional                              |
| `bio`        | TEXT | Optional                              |
| `phone`      | TEXT | Optional                              |

#### `projects`

| Column        | Type             | Notes                             |
| ------------- | ---------------- | --------------------------------- |
| `id`          | UUID             | Primary key                       |
| `name`        | TEXT             | Not null                          |
| `description` | TEXT             | Optional                          |
| `status`      | `project_status` | Default `active`                  |
| `owner_id`    | UUID             | FK → `users.id` (RESTRICT delete) |

#### `tasks`

| Column        | Type          | Notes                                |
| ------------- | ------------- | ------------------------------------ |
| `id`          | UUID          | Primary key                          |
| `project_id`  | UUID          | FK → `projects.id` (CASCADE delete)  |
| `title`       | TEXT          | Not null                             |
| `priority`    | INTEGER       | 1–5, default 1                       |
| `status`      | `task_status` | Default `pending`                    |
| `due_date`    | DATE          | Optional                             |
| `assignee_id` | UUID          | FK → `users.id` (SET NULL on delete) |

#### `project_members`

Many-to-many join table between `users` and `projects`.

| Column       | Type          | Notes                               |
| ------------ | ------------- | ----------------------------------- |
| `project_id` | UUID          | FK → `projects.id` (CASCADE delete) |
| `user_id`    | UUID          | FK → `users.id` (CASCADE delete)    |
| `role`       | `member_role` | Default `member`                    |
| **PK**       |               | Composite `(project_id, user_id)`   |

---

## Indexes

| Index                         | Table             | Column        | Purpose                 |
| ----------------------------- | ----------------- | ------------- | ----------------------- |
| `idx_users_email`             | `users`           | `email`       | Fast login lookup       |
| `idx_projects_owner_id`       | `projects`        | `owner_id`    | Filter by owner         |
| `idx_projects_status`         | `projects`        | `status`      | Filter by status        |
| `idx_tasks_project_id`        | `tasks`           | `project_id`  | Get tasks in a project  |
| `idx_tasks_assignee_id`       | `tasks`           | `assignee_id` | Get tasks for a user    |
| `idx_tasks_status`            | `tasks`           | `status`      | Filter by task status   |
| `idx_tasks_due_date`          | `tasks`           | `due_date`    | Sort/filter by deadline |
| `idx_project_members_user_id` | `project_members` | `user_id`     | Find projects of a user |

---

## Triggers

### `set_updated_at`

Automatically sets `updated_at = CURRENT_TIMESTAMP` on every `UPDATE`.
Applied to: `users`, `user_profiles`, `projects`, `tasks`, `project_members`.

> No need to manually set `updated_at` from the application layer.

### `enforce_owner_role`

When a project's owner is inserted/updated in `project_members`, their role is automatically forced to `'owner'` regardless of what value was provided.

---

## Common dbmate Commands

```powershell
# Apply all pending migrations
dbmate up

# Rollback the last migration
dbmate down

# Check migration status
dbmate status

# Create a new migration file
dbmate new <migration_name>
```

---

## Useful Queries (pgAdmin Query Tool)

```sql
-- All tables in the database
SELECT table_name FROM information_schema.tables
WHERE table_schema = 'public' ORDER BY table_name;

-- Users with their profiles
SELECT u.full_name, u.email, p.bio, p.phone
FROM users u JOIN user_profiles p ON p.user_id = u.id;

-- Projects with owner names
SELECT p.name, p.status, u.full_name AS owner
FROM projects p JOIN users u ON u.id = p.owner_id;

-- Project members with roles
SELECT p.name AS project, u.full_name AS member, pm.role
FROM project_members pm
JOIN projects p ON p.id = pm.project_id
JOIN users u ON u.id = pm.user_id
ORDER BY p.name, pm.role;

-- Tasks with assignee and project
SELECT t.title, t.status, t.priority, t.due_date,
       u.full_name AS assignee, p.name AS project
FROM tasks t
JOIN projects p ON p.id = t.project_id
LEFT JOIN users u ON u.id = t.assignee_id
ORDER BY t.priority DESC;
```
