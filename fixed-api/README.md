# UserManagement API — .NET Core 8 Backend

REST API for user management, built with ASP.NET Core 8, Entity Framework Core, and SQL Server.
Designed to pair with the React UserHub frontend.

---

## ✅ Prerequisites

- [Visual Studio 2022](https://visualstudio.microsoft.com/) (Community edition is free)
  - Workload: **ASP.NET and web development**
- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8)
- SQL Server (any of the below work):
  - **LocalDB** — installed automatically with Visual Studio ✅ (recommended for dev)
  - SQL Server Express (free)
  - Full SQL Server

---

## 🚀 How to Run in Visual Studio

### Step 1 — Open the project
1. Unzip the downloaded file
2. Open Visual Studio 2022
3. Click **"Open a project or solution"**
4. Select `UserManagement.sln`

### Step 2 — Restore NuGet packages
Visual Studio does this automatically on first open.
If not, right-click the project → **Restore NuGet Packages**

### Step 3 — Check the connection string
Open `appsettings.json`. The default uses **LocalDB** which comes with Visual Studio:
```json
"DefaultConnection": "Server=(localdb)\\mssqllocaldb;Database=UserManagementDb;Trusted_Connection=True;..."
```
If you're using SQL Server Express, change it to:
```json
"DefaultConnection": "Server=.\\SQLEXPRESS;Database=UserManagementDb;Trusted_Connection=True;TrustServerCertificate=True"
```

### Step 4 — Run the project
Press **F5** or click the green ▶️ **https** button.

The app will:
1. ✅ Auto-create the database (via `db.Database.Migrate()` in Program.cs)
2. ✅ Apply the migration and create the `Users` table
3. ✅ Seed 3 sample users
4. ✅ Open Swagger UI at **https://localhost:7001**

---

## 📡 API Endpoints

| Method | URL                | Description             |
|--------|--------------------|-------------------------|
| GET    | /api/users         | Get all users (+ filter)|
| GET    | /api/users/{id}    | Get user by ID          |
| POST   | /api/users         | Create a new user       |
| PUT    | /api/users/{id}    | Update a user           |
| DELETE | /api/users/{id}    | Delete a user           |

### Query Parameters (GET /api/users)
| Param      | Example           | Description              |
|------------|-------------------|--------------------------|
| search     | ?search=priya     | Search name/email/dept   |
| status     | ?status=Active    | Filter by status         |
| role       | ?role=Admin       | Filter by role           |
| department | ?department=HR    | Filter by department     |
| page       | ?page=1           | Page number              |
| pageSize   | ?pageSize=20      | Items per page (max 100) |
| sortBy     | ?sortBy=firstName | Sort field               |
| sortDir    | ?sortDir=asc      | asc or desc              |

---

## 🔌 Connecting the React Frontend

In your React app's `.env` file, set:
```
VITE_API_URL=https://localhost:7001/api
```

Then in `src/hooks/useUsers.js`, replace the mock functions with real API calls:

```js
import { userService } from "../services/api";

// Replace createUser mock with:
const newUser = await userService.create(userData);

// Replace getAllUsers mock with:
const result = await userService.getAll();
const users = result.data.items;
```

---

## 🗄️ Project Structure

```
UserManagement.API/
├── Controllers/
│   └── UsersController.cs      # CRUD endpoints
├── Data/
│   └── AppDbContext.cs         # EF Core DbContext + seed data
├── DTOs/
│   └── UserDtos.cs             # Request/Response DTOs + validation
├── Middleware/
│   └── ExceptionMiddleware.cs  # Global error handling
├── Migrations/                 # EF Core migrations (pre-generated)
├── Models/
│   ├── User.cs                 # User entity
│   └── ApiResponse.cs          # Wrapper for all responses
├── Properties/
│   └── launchSettings.json     # VS launch config (port 7001)
├── Services/
│   ├── IUserService.cs         # Service interface
│   └── UserService.cs          # Business logic
├── appsettings.json            # Config + connection string
└── Program.cs                  # App startup + DI registration
```

---

## 🔧 Common Issues

**"Cannot connect to database"**
→ Make sure LocalDB is installed. In Visual Studio: Tools → Get Tools and Features → Individual Components → search "LocalDB"

**"Port 7001 already in use"**
→ Change the port in `Properties/launchSettings.json`

**"Migration already applied" error**
→ The app calls `db.Database.Migrate()` on startup — this is safe to run multiple times. It only applies pending migrations.

**CORS error from React**
→ Make sure React is running on `http://localhost:5173` or `http://localhost:3000`. Both are whitelisted in `Program.cs`. If using a different port, add it to the `WithOrigins(...)` call.
