import styles from "./UserTable.module.css";

const roleColors = {
  Admin: { bg: "#ede9fe", color: "#7c3aed" },
  Manager: { bg: "#dbeafe", color: "#1d4ed8" },
  User: { bg: "#d1fae5", color: "#065f46" },
  Viewer: { bg: "#fef9c3", color: "#854d0e" },
};

function Avatar({ user }) {
  const initials = `${user.firstName[0]}${user.lastName[0]}`.toUpperCase();
  const colors = [
    "#6366f1","#8b5cf6","#ec4899","#f59e0b","#10b981","#3b82f6","#ef4444","#14b8a6"
  ];
  const bg = colors[(user.id || 0) % colors.length];
  return (
    <div className={styles.avatar} style={{ background: bg }}>
      {initials}
    </div>
  );
}

export default function UserTable({ users, onEdit, onDelete, loading }) {
  if (loading) {
    return (
      <div className={styles.emptyState}>
        <div className={styles.loadingDots}>
          <span /><span /><span />
        </div>
        <p>Loading users...</p>
      </div>
    );
  }

  if (users.length === 0) {
    return (
      <div className={styles.emptyState}>
        <div className={styles.emptyIcon}>👥</div>
        <h3>No users found</h3>
        <p>Create your first user to get started</p>
      </div>
    );
  }

  return (
    <div className={styles.tableWrap}>
      <table className={styles.table}>
        <thead>
          <tr>
            <th>User</th>
            <th>Contact</th>
            <th>Role</th>
            <th>Department</th>
            <th>Status</th>
            <th>Created</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
          {users.map((user, i) => {
            const roleStyle = roleColors[user.role] || { bg: "#f3f4f6", color: "#374151" };
            return (
              <tr key={user.id} style={{ animationDelay: `${i * 40}ms` }}>
                <td>
                  <div className={styles.userCell}>
                    <Avatar user={user} />
                    <div>
                      <div className={styles.userName}>
                        {user.firstName} {user.lastName}
                      </div>
                    </div>
                  </div>
                </td>
                <td>
                  <div className={styles.contactCell}>
                    <span className={styles.email}>{user.email}</span>
                    {user.phone && <span className={styles.phone}>{user.phone}</span>}
                  </div>
                </td>
                <td>
                  <span
                    className={styles.badge}
                    style={{ background: roleStyle.bg, color: roleStyle.color }}
                  >
                    {user.role}
                  </span>
                </td>
                <td className={styles.dept}>{user.department}</td>
                <td>
                  <span className={`${styles.statusPill} ${user.status === "Active" ? styles.active : styles.inactive}`}>
                    <span className={styles.statusDot} />
                    {user.status}
                  </span>
                </td>
                <td className={styles.date}>{user.createdAt}</td>
                <td>
                  <div className={styles.actions}>
                    <button
                      className={styles.editBtn}
                      onClick={() => onEdit(user)}
                      title="Edit user"
                    >
                      ✏️
                    </button>
                    <button
                      className={styles.deleteBtn}
                      onClick={() => onDelete(user)}
                      title="Delete user"
                    >
                      🗑️
                    </button>
                  </div>
                </td>
              </tr>
            );
          })}
        </tbody>
      </table>
    </div>
  );
}
