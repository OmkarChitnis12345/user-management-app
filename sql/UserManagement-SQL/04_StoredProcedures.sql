-- ============================================================
--  SCRIPT 04 — Stored Procedures
--  Run this AFTER Script 03
-- ============================================================

USE UserManagementDb;
GO

-- ── sp_GetAllUsers ────────────────────────────────────────────────────────────
-- Supports search, filter by status/role/department, sorting, pagination
CREATE OR ALTER PROCEDURE app.sp_GetAllUsers
    @Search      NVARCHAR(255) = NULL,
    @Status      NVARCHAR(20)  = NULL,
    @Role        NVARCHAR(50)  = NULL,
    @Department  NVARCHAR(100) = NULL,
    @SortBy      NVARCHAR(50)  = 'CreatedAt',
    @SortDir     NVARCHAR(4)   = 'DESC',
    @Page        INT           = 1,
    @PageSize    INT           = 50
AS
BEGIN
    SET NOCOUNT ON;

    -- Clamp page size to avoid abuse
    IF @PageSize > 100 SET @PageSize = 100;
    IF @Page     < 1   SET @Page     = 1;

    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    -- Total count for pagination metadata
    SELECT COUNT(*) AS TotalCount
    FROM app.Users
    WHERE IsDeleted = 0
      AND (@Search     IS NULL OR (
              FirstName  LIKE '%' + @Search + '%' OR
              LastName   LIKE '%' + @Search + '%' OR
              Email      LIKE '%' + @Search + '%' OR
              Department LIKE '%' + @Search + '%'
          ))
      AND (@Status     IS NULL OR Status     = @Status)
      AND (@Role       IS NULL OR Role       = @Role)
      AND (@Department IS NULL OR Department = @Department);

    -- Paged result set
    SELECT
        Id, FirstName, LastName, Email, Phone,
        Role, Department, Status,
        CONVERT(VARCHAR(10), CreatedAt, 23) AS CreatedAt,
        CONVERT(VARCHAR(10), UpdatedAt, 23) AS UpdatedAt
    FROM app.Users
    WHERE IsDeleted = 0
      AND (@Search     IS NULL OR (
              FirstName  LIKE '%' + @Search + '%' OR
              LastName   LIKE '%' + @Search + '%' OR
              Email      LIKE '%' + @Search + '%' OR
              Department LIKE '%' + @Search + '%'
          ))
      AND (@Status     IS NULL OR Status     = @Status)
      AND (@Role       IS NULL OR Role       = @Role)
      AND (@Department IS NULL OR Department = @Department)
    ORDER BY
        CASE WHEN @SortBy = 'FirstName'  AND @SortDir = 'ASC'  THEN FirstName  END ASC,
        CASE WHEN @SortBy = 'FirstName'  AND @SortDir = 'DESC' THEN FirstName  END DESC,
        CASE WHEN @SortBy = 'LastName'   AND @SortDir = 'ASC'  THEN LastName   END ASC,
        CASE WHEN @SortBy = 'LastName'   AND @SortDir = 'DESC' THEN LastName   END DESC,
        CASE WHEN @SortBy = 'Email'      AND @SortDir = 'ASC'  THEN Email      END ASC,
        CASE WHEN @SortBy = 'Email'      AND @SortDir = 'DESC' THEN Email      END DESC,
        CASE WHEN @SortBy = 'Department' AND @SortDir = 'ASC'  THEN Department END ASC,
        CASE WHEN @SortBy = 'Department' AND @SortDir = 'DESC' THEN Department END DESC,
        CASE WHEN @SortBy = 'Status'     AND @SortDir = 'ASC'  THEN Status     END ASC,
        CASE WHEN @SortBy = 'Status'     AND @SortDir = 'DESC' THEN Status     END DESC,
        CASE WHEN @SortDir = 'ASC'  THEN CreatedAt END ASC,
        CASE WHEN @SortDir = 'DESC' THEN CreatedAt END DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END;
GO

PRINT 'Procedure [app.sp_GetAllUsers] created.';

-- ── sp_GetUserById ────────────────────────────────────────────────────────────
CREATE OR ALTER PROCEDURE app.sp_GetUserById
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        Id, FirstName, LastName, Email, Phone,
        Role, Department, Status,
        CONVERT(VARCHAR(10), CreatedAt, 23) AS CreatedAt,
        CONVERT(VARCHAR(10), UpdatedAt, 23) AS UpdatedAt
    FROM app.Users
    WHERE Id = @Id AND IsDeleted = 0;
END;
GO

PRINT 'Procedure [app.sp_GetUserById] created.';

-- ── sp_CreateUser ─────────────────────────────────────────────────────────────
CREATE OR ALTER PROCEDURE app.sp_CreateUser
    @FirstName   NVARCHAR(100),
    @LastName    NVARCHAR(100),
    @Email       NVARCHAR(255),
    @Phone       NVARCHAR(20)  = NULL,
    @Role        NVARCHAR(50)  = 'User',
    @Department  NVARCHAR(100) = NULL,
    @Status      NVARCHAR(20)  = 'Active',
    @CreatedBy   NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Check for duplicate email
    IF EXISTS (SELECT 1 FROM app.Users WHERE Email = LOWER(@Email) AND IsDeleted = 0)
    BEGIN
        RAISERROR('Email address is already registered.', 16, 1);
        RETURN;
    END

    INSERT INTO app.Users (FirstName, LastName, Email, Phone, Role, Department, Status, CreatedBy)
    VALUES (
        @FirstName,
        @LastName,
        LOWER(LTRIM(RTRIM(@Email))),
        NULLIF(LTRIM(RTRIM(@Phone)), ''),
        @Role,
        NULLIF(LTRIM(RTRIM(@Department)), ''),
        @Status,
        @CreatedBy
    );

    -- Return the newly created user
    SELECT
        Id, FirstName, LastName, Email, Phone,
        Role, Department, Status,
        CONVERT(VARCHAR(10), CreatedAt, 23) AS CreatedAt
    FROM app.Users
    WHERE Id = SCOPE_IDENTITY();
END;
GO

PRINT 'Procedure [app.sp_CreateUser] created.';

-- ── sp_UpdateUser ─────────────────────────────────────────────────────────────
CREATE OR ALTER PROCEDURE app.sp_UpdateUser
    @Id          INT,
    @FirstName   NVARCHAR(100),
    @LastName    NVARCHAR(100),
    @Email       NVARCHAR(255),
    @Phone       NVARCHAR(20)  = NULL,
    @Role        NVARCHAR(50),
    @Department  NVARCHAR(100) = NULL,
    @Status      NVARCHAR(20),
    @UpdatedBy   NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Check user exists
    IF NOT EXISTS (SELECT 1 FROM app.Users WHERE Id = @Id AND IsDeleted = 0)
    BEGIN
        RAISERROR('User not found.', 16, 1);
        RETURN;
    END

    -- Check email not taken by another user
    IF EXISTS (SELECT 1 FROM app.Users WHERE Email = LOWER(@Email) AND Id <> @Id AND IsDeleted = 0)
    BEGIN
        RAISERROR('Email address is already in use by another user.', 16, 1);
        RETURN;
    END

    UPDATE app.Users SET
        FirstName  = @FirstName,
        LastName   = @LastName,
        Email      = LOWER(LTRIM(RTRIM(@Email))),
        Phone      = NULLIF(LTRIM(RTRIM(@Phone)), ''),
        Role       = @Role,
        Department = NULLIF(LTRIM(RTRIM(@Department)), ''),
        Status     = @Status,
        UpdatedAt  = SYSUTCDATETIME(),
        UpdatedBy  = @UpdatedBy
    WHERE Id = @Id;

    -- Return updated user
    SELECT
        Id, FirstName, LastName, Email, Phone,
        Role, Department, Status,
        CONVERT(VARCHAR(10), CreatedAt, 23) AS CreatedAt,
        CONVERT(VARCHAR(10), UpdatedAt, 23) AS UpdatedAt
    FROM app.Users
    WHERE Id = @Id;
END;
GO

PRINT 'Procedure [app.sp_UpdateUser] created.';

-- ── sp_DeleteUser (soft delete) ────────────────────────────────────────────────
CREATE OR ALTER PROCEDURE app.sp_DeleteUser
    @Id        INT,
    @DeletedBy NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM app.Users WHERE Id = @Id AND IsDeleted = 0)
    BEGIN
        RAISERROR('User not found or already deleted.', 16, 1);
        RETURN;
    END

    UPDATE app.Users SET
        IsDeleted = 1,
        DeletedAt = SYSUTCDATETIME(),
        UpdatedBy = @DeletedBy
    WHERE Id = @Id;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO

PRINT 'Procedure [app.sp_DeleteUser] created.';

-- ── sp_CheckEmailExists ────────────────────────────────────────────────────────
CREATE OR ALTER PROCEDURE app.sp_CheckEmailExists
    @Email     NVARCHAR(255),
    @ExcludeId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT CAST(
        CASE WHEN EXISTS (
            SELECT 1 FROM app.Users
            WHERE Email = LOWER(@Email)
              AND IsDeleted = 0
              AND (@ExcludeId IS NULL OR Id <> @ExcludeId)
        ) THEN 1 ELSE 0 END
    AS BIT) AS EmailExists;
END;
GO

PRINT 'Procedure [app.sp_CheckEmailExists] created.';
GO

PRINT '✅ All stored procedures created. Now run Script 05 to create views.';
GO
