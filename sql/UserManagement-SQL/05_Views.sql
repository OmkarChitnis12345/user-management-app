-- ============================================================
--  SCRIPT 05 — Views
--  Run this AFTER Script 04
-- ============================================================

USE UserManagementDb;
GO

-- ── vw_ActiveUsers ────────────────────────────────────────────────────────────
-- Quick view of all non-deleted, active users
CREATE OR ALTER VIEW app.vw_ActiveUsers AS
SELECT
    Id,
    FirstName,
    LastName,
    FirstName + ' ' + LastName   AS FullName,
    Email,
    Phone,
    Role,
    Department,
    CONVERT(VARCHAR(10), CreatedAt, 23) AS CreatedAt
FROM app.Users
WHERE Status    = 'Active'
  AND IsDeleted = 0;
GO

PRINT 'View [app.vw_ActiveUsers] created.';

-- ── vw_UserSummary ────────────────────────────────────────────────────────────
-- Full user list (excluding deleted), formatted for the API / front-end
CREATE OR ALTER VIEW app.vw_UserSummary AS
SELECT
    Id,
    FirstName,
    LastName,
    FirstName + ' ' + LastName   AS FullName,
    Email,
    Phone,
    Role,
    Department,
    Status,
    CONVERT(VARCHAR(10), CreatedAt, 23) AS CreatedAt,
    CONVERT(VARCHAR(10), UpdatedAt, 23) AS UpdatedAt
FROM app.Users
WHERE IsDeleted = 0;
GO

PRINT 'View [app.vw_UserSummary] created.';

-- ── vw_DepartmentStats ────────────────────────────────────────────────────────
-- Useful for a dashboard — users per department
CREATE OR ALTER VIEW app.vw_DepartmentStats AS
SELECT
    ISNULL(Department, '(No Department)') AS Department,
    COUNT(*)                               AS TotalUsers,
    SUM(CASE WHEN Status = 'Active'   THEN 1 ELSE 0 END) AS ActiveUsers,
    SUM(CASE WHEN Status = 'Inactive' THEN 1 ELSE 0 END) AS InactiveUsers,
    STRING_AGG(Role, ', ')                 AS RolesPresent
FROM app.Users
WHERE IsDeleted = 0
GROUP BY Department;
GO

PRINT 'View [app.vw_DepartmentStats] created.';

-- ── vw_RoleStats ──────────────────────────────────────────────────────────────
CREATE OR ALTER VIEW app.vw_RoleStats AS
SELECT
    Role,
    COUNT(*)                               AS TotalUsers,
    SUM(CASE WHEN Status = 'Active'   THEN 1 ELSE 0 END) AS ActiveUsers,
    SUM(CASE WHEN Status = 'Inactive' THEN 1 ELSE 0 END) AS InactiveUsers
FROM app.Users
WHERE IsDeleted = 0
GROUP BY Role;
GO

PRINT 'View [app.vw_RoleStats] created.';
GO

-- ── Quick test — view all active users ────────────────────────────────────────
SELECT * FROM app.vw_UserSummary ORDER BY CreatedAt DESC;
GO

PRINT '✅ Views created. Now run Script 06 for useful query examples.';
GO
