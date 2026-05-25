-- migrate:up

-- seed users
INSERT INTO users (id, email, full_name, password_hash) VALUES
    ('a0000000-0000-0000-0000-000000000001', 'alice@example.com',   'Alice Johnson', 'hashed_password_1'),
    ('a0000000-0000-0000-0000-000000000002', 'bob@example.com',     'Bob Smith',     'hashed_password_2'),
    ('a0000000-0000-0000-0000-000000000003', 'charlie@example.com', 'Charlie Brown', 'hashed_password_3'),
    ('a0000000-0000-0000-0000-000000000004', 'dave@example.com',    'Dave Wilson',   'hashed_password_4');

-- seed user_profiles (one-to-one with users)
INSERT INTO user_profiles (user_id, avatar_url, bio, phone) VALUES
    ('a0000000-0000-0000-0000-000000000001', 'https://example.com/avatars/alice.png',   'Full-stack developer and coffee enthusiast.', '+1-555-0101'),
    ('a0000000-0000-0000-0000-000000000002', 'https://example.com/avatars/bob.png',     'Backend engineer, loves distributed systems.', '+1-555-0102'),
    ('a0000000-0000-0000-0000-000000000003', 'https://example.com/avatars/charlie.png', 'UI/UX designer turned front-end dev.',          '+1-555-0103'),
    ('a0000000-0000-0000-0000-000000000004', 'https://example.com/avatars/dave.png',    'DevOps and cloud infrastructure specialist.',   '+1-555-0104');

-- seed projects (alice and bob are owners)
INSERT INTO projects (id, name, description, status, owner_id) VALUES
    ('b0000000-0000-0000-0000-000000000001', 'Sriniously App',      'Main product application.',              'active',    'a0000000-0000-0000-0000-000000000001'),
    ('b0000000-0000-0000-0000-000000000002', 'Marketing Website',   'Company landing and marketing pages.',   'active',    'a0000000-0000-0000-0000-000000000002'),
    ('b0000000-0000-0000-0000-000000000003', 'Internal Dashboard',  'Admin dashboard for internal metrics.',  'completed', 'a0000000-0000-0000-0000-000000000001'),
    ('b0000000-0000-0000-0000-000000000004', 'Legacy API Cleanup',  'Refactor and archive old API endpoints.','archived',  'a0000000-0000-0000-0000-000000000002');

-- seed project_members (many-to-many)
INSERT INTO project_members (project_id, user_id, role) VALUES
    ('b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', 'owner'),
    ('b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000002', 'admin'),
    ('b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000003', 'member'),
    ('b0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000002', 'owner'),
    ('b0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000004', 'member'),
    ('b0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000001', 'owner'),
    ('b0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000004', 'admin'),
    ('b0000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-000000000002', 'owner'),
    ('b0000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-000000000003', 'member');

-- seed tasks
INSERT INTO tasks (id, project_id, title, description, priority, status, due_date, assignee_id) VALUES
    ('c0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 'Set up authentication',       'Implement JWT-based login and registration.',     5, 'in_progress', '2026-06-01', 'a0000000-0000-0000-0000-000000000002'),
    ('c0000000-0000-0000-0000-000000000002', 'b0000000-0000-0000-0000-000000000001', 'Design user profile page',    'Create wireframes and implement profile UI.',     3, 'pending',     '2026-06-10', 'a0000000-0000-0000-0000-000000000003'),
    ('c0000000-0000-0000-0000-000000000003', 'b0000000-0000-0000-0000-000000000001', 'Write API documentation',     'Document all REST endpoints using OpenAPI spec.', 2, 'pending',     '2026-06-15', 'a0000000-0000-0000-0000-000000000001'),
    ('c0000000-0000-0000-0000-000000000004', 'b0000000-0000-0000-0000-000000000002', 'Build landing page',          'Develop responsive homepage with hero section.',  4, 'in_progress', '2026-05-30', 'a0000000-0000-0000-0000-000000000003'),
    ('c0000000-0000-0000-0000-000000000005', 'b0000000-0000-0000-0000-000000000002', 'SEO optimization',            'Add meta tags, sitemap, and structured data.',    3, 'pending',     '2026-06-20', 'a0000000-0000-0000-0000-000000000004'),
    ('c0000000-0000-0000-0000-000000000006', 'b0000000-0000-0000-0000-000000000003', 'Dashboard charts',            'Integrate Chart.js for metrics visualisation.',   4, 'completed',   '2026-04-15', 'a0000000-0000-0000-0000-000000000004'),
    ('c0000000-0000-0000-0000-000000000007', 'b0000000-0000-0000-0000-000000000003', 'User activity logs',          'Show recent login and action history table.',     2, 'completed',   '2026-04-20', 'a0000000-0000-0000-0000-000000000001'),
    ('c0000000-0000-0000-0000-000000000008', 'b0000000-0000-0000-0000-000000000004', 'Identify deprecated routes',  'Audit all v1 API routes marked for removal.',     3, 'completed',   '2026-03-01', 'a0000000-0000-0000-0000-000000000002'),
    ('c0000000-0000-0000-0000-000000000009', 'b0000000-0000-0000-0000-000000000004', 'Remove unused endpoints',     'Delete and clean up deprecated endpoint code.',   5, 'cancelled',   '2026-03-15', 'a0000000-0000-0000-0000-000000000003');

-- migrate:down

DELETE FROM tasks;
DELETE FROM project_members;
DELETE FROM projects;
DELETE FROM user_profiles;
DELETE FROM users;

