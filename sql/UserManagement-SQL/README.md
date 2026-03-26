# UserManagement — SQL Server Scripts

Complete SQL scripts to set up the database for the UserManagement system.

---

## 🛠️ Tools You Need

- **SQL Server Management Studio (SSMS)**
  Download free: https://aka.ms/ssmsfullsetup
- **SQL Server** (any of these work):
  | Option | How to get it |
  |---|---|
  | **LocalDB** ✅ (recommended for dev) | Installed automatically with Visual Studio |
  | SQL Server Express | Free: https://www.microsoft.com/en-us/sql-server/sql-server-downloads |
  | Full SQL Server | Licensed product |

---

## 📋 Step-by-Step Instructions

### Step 1 — Open SSMS & Connect

1. Open **SQL Server Management Studio**
2. In the "Connect to Server" dialog:

   | Setting | Value |
   |---|---|
   | Server type | Database Engine |
   | Server name | `(localdb)\mssqllocaldb` ← if using LocalDB |
   | | `.\SQLEXPRESS` ← if using SQL Express |
   | | `localhost` ← if using full SQL Server |
   | Authentication | Windows Authentication |

3. Click **Connect**

---

### Step 2 — Run the scripts IN ORDER

For each script below:
1. Click **File → Open → File** (or press `Ctrl+O`)
2. Select the script file
3. Press **F5** (or click Execute ▶️)
4. Check the **Messages** tab at the bottom — you should see green success messages

---

| # | File | What it does |
|---|---|---|
| 1 | `01_CreateDatabase.sql` | Creates the `UserManagementDb` database |
| 2 | `02_CreateSchema_Tables.sql` | Creates `app` schema, `Users`, `Roles`, `Departments`, `UserAuditLog` tables + indexes |
| 3 | `03_SeedData.sql` | Inserts 15 sample users + lookup data |
| 4 | `04_StoredProcedures.sql` | Creates GetAll, GetById, Create, Update, Delete, CheckEmail procedures |
| 5 | `05_Views.sql` | Creates UserSummary, ActiveUsers, DepartmentStats, RoleStats views |
| 6 | `06_UsefulQueries.sql` | Sample queries to explore & test (read-only) |
| 7 | `07_Reset_Cleanup.sql` | ⚠️ Drops everything to start fresh (dev only) |

---

## 📁 Database Structure

```
UserManagementDb
└── app (schema)
    ├── Tables
    │   ├── Users           ← main table
    │   ├── Roles           ← lookup: Admin, Manager, User, Viewer
    │   ├── Departments     ← lookup: Engineering, HR, Marketing...
    │   └── UserAuditLog    ← tracks who changed what and when
    ├── Views
    │   ├── vw_UserSummary      ← all non-deleted users
    │   ├── vw_ActiveUsers      ← active users only
    │   ├── vw_DepartmentStats  ← users grouped by department
    │   └── vw_RoleStats        ← users grouped by role
    └── Stored Procedures
        ├── sp_GetAllUsers       ← search + filter + sort + paging
        ├── sp_GetUserById       ← single user lookup
        ├── sp_CreateUser        ← insert with duplicate email check
        ├── sp_UpdateUser        ← update with duplicate email check
        ├── sp_DeleteUser        ← soft delete (IsDeleted = 1)
        └── sp_CheckEmailExists  ← email uniqueness check
```

---

## 🔑 Key Design Decisions

- **Soft delete**: Users are never hard-deleted. `IsDeleted = 1` hides them. This preserves audit history.
- **UTC timestamps**: `CreatedAt` and `UpdatedAt` store UTC time (`SYSUTCDATETIME()`).
- **Email normalised**: Emails are lowercased on insert/update for consistent uniqueness checking.
- **`app` schema**: All objects live under the `app` schema — clean separation from system tables.
- **Idempotent scripts**: All scripts are safe to re-run. They use `IF NOT EXISTS` checks.

---

## 🔌 Connection String for .NET Core API

After running the scripts, the `appsettings.json` in the .NET project is already configured:

```json
"ConnectionStrings": {
  "DefaultConnection": "Server=(localdb)\\mssqllocaldb;Database=UserManagementDb;Trusted_Connection=True;TrustServerCertificate=True"
}
```

For SQL Server Express, change to:
```json
"DefaultConnection": "Server=.\\SQLEXPRESS;Database=UserManagementDb;Trusted_Connection=True;TrustServerCertificate=True"
```

---

## ❓ Common Problems

**"Cannot connect to LocalDB"**
→ Open a command prompt and run: `sqllocaldb start mssqllocaldb`

**"Login failed for user"**
→ Make sure you selected **Windows Authentication** (not SQL Server Authentication) in SSMS

**"Database already exists" error**
→ That's fine — the script checks before creating and skips if it already exists

**"Object already exists" error**
→ Scripts 02–05 use `IF NOT EXISTS` / `CREATE OR ALTER` — they're safe to re-run

**Want to start completely fresh?**
→ Run `07_Reset_Cleanup.sql` and then re-run scripts 02–05
