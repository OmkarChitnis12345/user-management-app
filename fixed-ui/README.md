# UserHub — React User Management App

A production-ready React frontend for user management, built with Vite.
Ready to connect to a .NET Core Web API + SQL Server backend.

---

## 🚀 How to Run

### Prerequisites
- Node.js v18+ (https://nodejs.org)
- npm v8+

### Steps

1. **Install dependencies**
   ```bash
   npm install
   ```

2. **Start development server**
   ```bash
   npm run dev
   ```
   Opens at: http://localhost:5173

3. **Build for production**
   ```bash
   npm run build
   npm run preview   # preview the production build
   ```

---

## 🔌 Connecting to .NET Core API

1. Copy `.env.example` to `.env`:
   ```bash
   cp .env.example .env
   ```

2. Update `VITE_API_URL` in `.env` to your API base URL:
   ```
   VITE_API_URL=https://localhost:7001/api
   ```

3. In `src/hooks/useUsers.js`, switch from mock data to real API calls:
   - Replace the mock functions with calls from `src/services/api.js`
   - Example: `const users = await userService.getAll()`

---

## 📁 Project Structure

```
src/
├── components/
│   ├── UserForm.jsx        # Create/Edit user form with validation
│   ├── UserTable.jsx       # Users list table
│   ├── Modal.jsx           # Reusable modal dialog
│   ├── ConfirmDialog.jsx   # Delete confirmation dialog
│   └── Toast.jsx           # Toast notifications
├── hooks/
│   └── useUsers.js         # Mock data hook (swap for real API)
├── services/
│   └── api.js              # Axios client — ready for .NET Core API
└── App.jsx                 # Main application
```

---

## 🏗️ Expected .NET Core API Endpoints

| Method | Endpoint       | Description     |
|--------|---------------|-----------------|
| GET    | /api/users    | Get all users   |
| GET    | /api/users/1  | Get user by ID  |
| POST   | /api/users    | Create user     |
| PUT    | /api/users/1  | Update user     |
| DELETE | /api/users/1  | Delete user     |

### Expected User JSON shape:
```json
{
  "id": 1,
  "firstName": "Priya",
  "lastName": "Sharma",
  "email": "priya@example.com",
  "phone": "+91 98765 43210",
  "role": "Admin",
  "department": "Engineering",
  "status": "Active",
  "createdAt": "2024-01-15"
}
```

---

## 🗄️ SQL Server Table (suggested schema)

```sql
CREATE TABLE Users (
    Id          INT PRIMARY KEY IDENTITY(1,1),
    FirstName   NVARCHAR(100) NOT NULL,
    LastName    NVARCHAR(100) NOT NULL,
    Email       NVARCHAR(255) NOT NULL UNIQUE,
    Phone       NVARCHAR(20),
    Role        NVARCHAR(50) NOT NULL DEFAULT 'User',
    Department  NVARCHAR(100),
    Status      NVARCHAR(20) NOT NULL DEFAULT 'Active',
    CreatedAt   DATETIME2 NOT NULL DEFAULT GETUTCDATE()
);
```
