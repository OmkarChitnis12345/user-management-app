-- ============================================================
--  SCRIPT 06 — Useful Queries & Examples
--  Run any of these individually to test / explore the data
--  No changes are made — all SELECT / EXEC only
-- ============================================================

USE UserManagementDb;
GO

-- ════════════════════════════════════════════════════════════
--  SECTION A — Basic SELECT queries
-- ════════════════════════════════════════════════════════════

-- A1: All users (clean view)
SELECT * FROM app.vw_UserSummary ORDER BY CreatedAt DESC;

-- A2: Active users only
SELECT * FROM app.vw_ActiveUsers ORDER BY LastName, FirstName;

-- A3: Users by department
SELECT * FROM app.vw_UserSummary WHERE Department = 'Engineering' ORDER BY LastName;

-- A4: Users by role
SELECT * FROM app.vw_UserSummary WHERE Role = 'Admin';

-- A5: Inactive users
SELECT Id, FirstName, LastName, Email, Role, Department
FROM app.vw_UserSummary
WHERE Status = 'Inactive';

-- A6: Search by name or email (like the search box in the UI)
DECLARE @Search NVARCHAR(255) = 'priya';
SELECT * FROM app.vw_UserSummary
WHERE FirstName  LIKE '%' + @Search + '%'
   OR LastName   LIKE '%' + @Search + '%'
   OR Email      LIKE '%' + @Search + '%'
   OR Department LIKE '%' + @Search + '%';

-- ════════════════════════════════════════════════════════════
--  SECTION B — Aggregates & Stats
-- ════════════════════════════════════════════════════════════

-- B1: Overall stats (matches the dashboard cards in the React app)
SELECT
    COUNT(*)                                                  AS TotalUsers,
    SUM(CASE WHEN Status = 'Active'   THEN 1 ELSE 0 END)     AS ActiveUsers,
    SUM(CASE WHEN Status = 'Inactive' THEN 1 ELSE 0 END)     AS InactiveUsers,
    SUM(CASE WHEN Role   = 'Admin'    THEN 1 ELSE 0 END)     AS Admins,
    COUNT(DISTINCT ISNULL(Department, ''))                    AS Departments
FROM app.Users WHERE IsDeleted = 0;

-- B2: Users per department
SELECT * FROM app.vw_DepartmentStats ORDER BY TotalUsers DESC;

-- B3: Users per role
SELECT * FROM app.vw_RoleStats ORDER BY TotalUsers DESC;

-- B4: Users created per month
SELECT
    FORMAT(CreatedAt, 'yyyy-MM') AS Month,
    COUNT(*)                     AS NewUsers
FROM app.Users
WHERE IsDeleted = 0
GROUP BY FORMAT(CreatedAt, 'yyyy-MM')
ORDER BY Month DESC;

-- ════════════════════════════════════════════════════════════
--  SECTION C — Stored Procedure Calls
-- ════════════════════════════════════════════════════════════

-- C1: Get all users (default — latest first)
EXEC app.sp_GetAllUsers;

-- C2: Search for a user
EXEC app.sp_GetAllUsers @Search = 'sharma';

-- C3: Filter by status
EXEC app.sp_GetAllUsers @Status = 'Active';

-- C4: Filter by role + sort
EXEC app.sp_GetAllUsers @Role = 'Manager', @SortBy = 'LastName', @SortDir = 'ASC';

-- C5: Get user by ID
EXEC app.sp_GetUserById @Id = 1;

-- C6: Check if an email already exists
EXEC app.sp_CheckEmailExists @Email = 'admin@company.com';
EXEC app.sp_CheckEmailExists @Email = 'new.user@company.com';

-- C7: Pagination — page 1, 5 per page
EXEC app.sp_GetAllUsers @Page = 1, @PageSize = 5;

-- C8: Pagination — page 2
EXEC app.sp_GetAllUsers @Page = 2, @PageSize = 5;

-- ════════════════════════════════════════════════════════════
--  SECTION D — CRUD Examples (safe to run)
-- ════════════════════════════════════════════════════════════

-- D1: Create a test user
EXEC app.sp_CreateUser
    @FirstName  = 'Test',
    @LastName   = 'User',
    @Email      = 'test.user@company.com',
    @Phone      = '+91 99999 00000',
    @Role       = 'User',
    @Department = 'Engineering',
    @Status     = 'Active',
    @CreatedBy  = 'script';

-- D2: Update the test user (change role and department)
-- First find their ID:
SELECT Id FROM app.Users WHERE Email = 'test.user@company.com';

-- Then update (replace 99 with the actual ID):
-- EXEC app.sp_UpdateUser
--     @Id         = 99,
--     @FirstName  = 'Test',
--     @LastName   = 'User Updated',
--     @Email      = 'test.user@company.com',
--     @Role       = 'Manager',
--     @Department = 'HR',
--     @Status     = 'Active',
--     @UpdatedBy  = 'script';

-- D3: Soft-delete the test user (safe — row is kept in DB, just hidden)
-- EXEC app.sp_DeleteUser @Id = 99, @DeletedBy = 'script';

-- D4: Verify soft-delete — row still exists with IsDeleted = 1
-- SELECT Id, FirstName, LastName, Email, IsDeleted, DeletedAt
-- FROM app.Users WHERE Email = 'test.user@company.com';

-- ════════════════════════════════════════════════════════════
--  SECTION E — Cleanup test data
-- ════════════════════════════════════════════════════════════

-- E1: Hard-delete the test user (permanent — use with care)
-- DELETE FROM app.Users WHERE Email = 'test.user@company.com';

PRINT '✅ Script 06 complete.';
GO
