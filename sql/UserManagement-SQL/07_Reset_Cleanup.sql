-- ============================================================
--  SCRIPT 07 — Reset / Cleanup  ⚠️ DESTRUCTIVE ⚠️
--
--  Use this to start fresh during development.
--  This drops all objects and re-creates from scratch.
--  DO NOT run in production.
-- ============================================================

USE UserManagementDb;
GO

PRINT '⚠️  Starting reset — dropping all app schema objects...';

-- Drop procedures
DROP PROCEDURE IF EXISTS app.sp_GetAllUsers;
DROP PROCEDURE IF EXISTS app.sp_GetUserById;
DROP PROCEDURE IF EXISTS app.sp_CreateUser;
DROP PROCEDURE IF EXISTS app.sp_UpdateUser;
DROP PROCEDURE IF EXISTS app.sp_DeleteUser;
DROP PROCEDURE IF EXISTS app.sp_CheckEmailExists;

-- Drop views
DROP VIEW IF EXISTS app.vw_ActiveUsers;
DROP VIEW IF EXISTS app.vw_UserSummary;
DROP VIEW IF EXISTS app.vw_DepartmentStats;
DROP VIEW IF EXISTS app.vw_RoleStats;

-- Drop tables (order matters due to any FK relationships)
DROP TABLE IF EXISTS app.UserAuditLog;
DROP TABLE IF EXISTS app.Users;
DROP TABLE IF EXISTS app.Departments;
DROP TABLE IF EXISTS app.Roles;

-- Drop schema
DROP SCHEMA IF EXISTS app;

PRINT '✅ All app objects dropped.';
PRINT 'Now re-run scripts 02 → 05 to recreate everything fresh.';
GO

-- ── Option: Drop entire database ──────────────────────────────────────────────
-- Uncomment only if you want to completely remove the database:
--
-- USE master;
-- GO
-- IF EXISTS (SELECT name FROM sys.databases WHERE name = N'UserManagementDb')
-- BEGIN
--     ALTER DATABASE UserManagementDb SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
--     DROP DATABASE UserManagementDb;
--     PRINT 'Database dropped.';
-- END
-- GO
