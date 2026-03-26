-- ============================================================
--  SCRIPT 02 — Create Schema & Tables
--  Run this AFTER Script 01
-- ============================================================

USE UserManagementDb;
GO

-- ── Create Schema ────────────────────────────────────────────────────────────
-- A schema acts like a namespace/folder to organise tables
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'app')
BEGIN
    EXEC('CREATE SCHEMA app');
    PRINT 'Schema [app] created.';
END
ELSE
    PRINT 'Schema [app] already exists — skipping.';
GO

-- ── Lookup / Reference Tables ────────────────────────────────────────────────

-- Roles lookup table
IF OBJECT_ID('app.Roles', 'U') IS NULL
BEGIN
    CREATE TABLE app.Roles (
        Id      INT           NOT NULL IDENTITY(1,1),
        Name    NVARCHAR(50)  NOT NULL,
        CONSTRAINT PK_Roles        PRIMARY KEY (Id),
        CONSTRAINT UQ_Roles_Name   UNIQUE      (Name)
    );
    PRINT 'Table [app.Roles] created.';
END
ELSE
    PRINT 'Table [app.Roles] already exists — skipping.';
GO

-- Departments lookup table
IF OBJECT_ID('app.Departments', 'U') IS NULL
BEGIN
    CREATE TABLE app.Departments (
        Id      INT           NOT NULL IDENTITY(1,1),
        Name    NVARCHAR(100) NOT NULL,
        CONSTRAINT PK_Departments       PRIMARY KEY (Id),
        CONSTRAINT UQ_Departments_Name  UNIQUE      (Name)
    );
    PRINT 'Table [app.Departments] created.';
END
ELSE
    PRINT 'Table [app.Departments] already exists — skipping.';
GO

-- ── Main Users Table ─────────────────────────────────────────────────────────
IF OBJECT_ID('app.Users', 'U') IS NULL
BEGIN
    CREATE TABLE app.Users (
        -- Primary key
        Id              INT             NOT NULL IDENTITY(1,1),

        -- Personal info
        FirstName       NVARCHAR(100)   NOT NULL,
        LastName        NVARCHAR(100)   NOT NULL,
        Email           NVARCHAR(255)   NOT NULL,
        Phone           NVARCHAR(20)    NULL,

        -- Role & department (stored as strings for simplicity;
        -- FK versions are in the advanced section below)
        Role            NVARCHAR(50)    NOT NULL CONSTRAINT DF_Users_Role   DEFAULT 'User',
        Department      NVARCHAR(100)   NULL,

        -- Status
        Status          NVARCHAR(20)    NOT NULL CONSTRAINT DF_Users_Status DEFAULT 'Active',

        -- Audit fields
        CreatedAt       DATETIME2(0)    NOT NULL CONSTRAINT DF_Users_CreatedAt DEFAULT SYSUTCDATETIME(),
        UpdatedAt       DATETIME2(0)    NULL,
        CreatedBy       NVARCHAR(100)   NULL,
        UpdatedBy       NVARCHAR(100)   NULL,

        -- Soft-delete support (optional — set to 1 instead of deleting the row)
        IsDeleted       BIT             NOT NULL CONSTRAINT DF_Users_IsDeleted DEFAULT 0,
        DeletedAt       DATETIME2(0)    NULL,

        -- Constraints
        CONSTRAINT PK_Users         PRIMARY KEY (Id),
        CONSTRAINT UQ_Users_Email   UNIQUE      (Email),
        CONSTRAINT CK_Users_Status  CHECK       (Status  IN ('Active', 'Inactive')),
        CONSTRAINT CK_Users_Role    CHECK       (Role    IN ('Admin', 'Manager', 'User', 'Viewer'))
    );

    PRINT 'Table [app.Users] created.';
END
ELSE
    PRINT 'Table [app.Users] already exists — skipping.';
GO

-- ── Indexes ──────────────────────────────────────────────────────────────────
-- Speed up common query patterns

-- Search by name
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Users_LastName_FirstName' AND object_id = OBJECT_ID('app.Users'))
    CREATE NONCLUSTERED INDEX IX_Users_LastName_FirstName ON app.Users (LastName, FirstName);

-- Filter by status
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Users_Status' AND object_id = OBJECT_ID('app.Users'))
    CREATE NONCLUSTERED INDEX IX_Users_Status ON app.Users (Status) WHERE IsDeleted = 0;

-- Filter by role
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Users_Role' AND object_id = OBJECT_ID('app.Users'))
    CREATE NONCLUSTERED INDEX IX_Users_Role ON app.Users (Role) WHERE IsDeleted = 0;

-- Filter by department
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Users_Department' AND object_id = OBJECT_ID('app.Users'))
    CREATE NONCLUSTERED INDEX IX_Users_Department ON app.Users (Department) WHERE IsDeleted = 0;

PRINT '✅ Indexes created.';
GO

-- ── Audit Log Table (optional but useful) ────────────────────────────────────
IF OBJECT_ID('app.UserAuditLog', 'U') IS NULL
BEGIN
    CREATE TABLE app.UserAuditLog (
        Id          INT             NOT NULL IDENTITY(1,1),
        UserId      INT             NOT NULL,
        Action      NVARCHAR(10)    NOT NULL,   -- INSERT / UPDATE / DELETE
        ChangedBy   NVARCHAR(100)   NULL,
        ChangedAt   DATETIME2(0)    NOT NULL CONSTRAINT DF_AuditLog_ChangedAt DEFAULT SYSUTCDATETIME(),
        OldValues   NVARCHAR(MAX)   NULL,       -- JSON snapshot of old row
        NewValues   NVARCHAR(MAX)   NULL,       -- JSON snapshot of new row

        CONSTRAINT PK_UserAuditLog  PRIMARY KEY (Id),
        CONSTRAINT CK_AuditLog_Action CHECK (Action IN ('INSERT', 'UPDATE', 'DELETE'))
    );
    PRINT 'Table [app.UserAuditLog] created.';
END
ELSE
    PRINT 'Table [app.UserAuditLog] already exists — skipping.';
GO

PRINT '✅ Done. Now run Script 03 to insert seed data.';
GO
