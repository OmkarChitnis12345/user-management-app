-- ============================================================
--  SCRIPT 03 — Insert Seed / Sample Data
--  Run this AFTER Script 02
-- ============================================================

USE UserManagementDb;
GO

-- ── Seed Roles ───────────────────────────────────────────────────────────────
PRINT 'Inserting roles...';

IF NOT EXISTS (SELECT 1 FROM app.Roles)
BEGIN
    SET IDENTITY_INSERT app.Roles ON;

    INSERT INTO app.Roles (Id, Name) VALUES
        (1, 'Admin'),
        (2, 'Manager'),
        (3, 'User'),
        (4, 'Viewer');

    SET IDENTITY_INSERT app.Roles OFF;

    PRINT '  → 4 roles inserted.';
END
ELSE
    PRINT '  → Roles already exist — skipping.';
GO

-- ── Seed Departments ─────────────────────────────────────────────────────────
PRINT 'Inserting departments...';

IF NOT EXISTS (SELECT 1 FROM app.Departments)
BEGIN
    SET IDENTITY_INSERT app.Departments ON;

    INSERT INTO app.Departments (Id, Name) VALUES
        (1,  'Engineering'),
        (2,  'Marketing'),
        (3,  'HR'),
        (4,  'Finance'),
        (5,  'Operations'),
        (6,  'Sales'),
        (7,  'Design'),
        (8,  'Legal'),
        (9,  'Product'),
        (10, 'Customer Support');

    SET IDENTITY_INSERT app.Departments OFF;

    PRINT '  → 10 departments inserted.';
END
ELSE
    PRINT '  → Departments already exist — skipping.';
GO

-- ── Seed Users ───────────────────────────────────────────────────────────────
PRINT 'Inserting users...';

-- Use MERGE so the script is safe to re-run (won't duplicate rows)
MERGE app.Users AS target
USING (VALUES
    -- Id, FirstName, LastName, Email,                         Phone,              Role,      Department,   Status,     CreatedAt
    ( 1, 'Admin',    'System',  'admin@company.com',           '+91 98765 00001',  'Admin',   'Engineering','Active',   '2024-01-01'),
    ( 2, 'Priya',    'Sharma',  'priya.sharma@company.com',    '+91 98765 43210',  'Manager', 'HR',         'Active',   '2024-02-15'),
    ( 3, 'Rahul',    'Mehta',   'rahul.mehta@company.com',     '+91 87654 32109',  'User',    'Marketing',  'Active',   '2024-03-10'),
    ( 4, 'Anjali',   'Patel',   'anjali.patel@company.com',    '+91 76543 21098',  'Manager', 'Finance',    'Active',   '2024-03-20'),
    ( 5, 'Vikram',   'Singh',   'vikram.singh@company.com',    '+91 65432 10987',  'User',    'Engineering','Active',   '2024-04-05'),
    ( 6, 'Neha',     'Gupta',   'neha.gupta@company.com',      '+91 54321 09876',  'Viewer',  'Design',     'Active',   '2024-04-12'),
    ( 7, 'Arjun',    'Verma',   'arjun.verma@company.com',     '+91 43210 98765',  'User',    'Sales',      'Inactive', '2024-05-01'),
    ( 8, 'Sunita',   'Rao',     'sunita.rao@company.com',      '+91 32109 87654',  'Manager', 'Operations', 'Active',   '2024-05-18'),
    ( 9, 'Karan',    'Joshi',   'karan.joshi@company.com',     '+91 21098 76543',  'User',    'Engineering','Active',   '2024-06-03'),
    (10, 'Meera',    'Nair',    'meera.nair@company.com',      '+91 10987 65432',  'Viewer',  'Legal',      'Inactive', '2024-06-25'),
    (11, 'Deepak',   'Kumar',   'deepak.kumar@company.com',    '+91 99876 54321',  'User',    'Product',    'Active',   '2024-07-07'),
    (12, 'Pooja',    'Iyer',    'pooja.iyer@company.com',      '+91 88765 43210',  'Manager', 'Marketing',  'Active',   '2024-07-19'),
    (13, 'Rohan',    'Das',     'rohan.das@company.com',       '+91 77654 32109',  'User',    'Finance',    'Active',   '2024-08-02'),
    (14, 'Kavya',    'Menon',   'kavya.menon@company.com',     '+91 66543 21098',  'Admin',   'Engineering','Active',   '2024-08-14'),
    (15, 'Amit',     'Tiwari',  'amit.tiwari@company.com',     '+91 55432 10987',  'User',    'Sales',      'Active',   '2024-09-01')
)
AS source (Id, FirstName, LastName, Email, Phone, Role, Department, Status, CreatedAt)

ON target.Email = source.Email   -- match on email (natural key)

WHEN NOT MATCHED THEN
    INSERT (FirstName, LastName, Email, Phone, Role, Department, Status, CreatedAt)
    VALUES (source.FirstName, source.LastName, source.Email, source.Phone,
            source.Role, source.Department, source.Status, source.CreatedAt);

PRINT '  → ' + CAST(@@ROWCOUNT AS VARCHAR) + ' user(s) inserted.';
GO

-- ── Quick verification ────────────────────────────────────────────────────────
SELECT
    COUNT(*)          AS TotalUsers,
    SUM(CASE WHEN Status = 'Active'   THEN 1 ELSE 0 END) AS ActiveUsers,
    SUM(CASE WHEN Status = 'Inactive' THEN 1 ELSE 0 END) AS InactiveUsers,
    SUM(CASE WHEN Role   = 'Admin'    THEN 1 ELSE 0 END) AS Admins,
    SUM(CASE WHEN Role   = 'Manager'  THEN 1 ELSE 0 END) AS Managers
FROM app.Users;
GO

PRINT '✅ Done. Now run Script 04 to create stored procedures.';
GO
