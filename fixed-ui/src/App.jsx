import { useState, useMemo } from "react";
import UserForm from "./components/UserForm";
import UserTable from "./components/UserTable";
import Modal from "./components/Modal";
import ConfirmDialog from "./components/ConfirmDialog";
import { ToastContainer, useToast } from "./components/Toast";
import { useUsers } from "./hooks/useUsers";
import styles from "./App.module.css";

export default function App() {
  const { users, loading, createUser, updateUser, deleteUser } = useUsers();
  const { toasts, addToast } = useToast();

  const [showCreateModal, setShowCreateModal] = useState(false);
  const [editingUser, setEditingUser] = useState(null);
  const [deletingUser, setDeletingUser] = useState(null);
  const [actionLoading, setActionLoading] = useState(false);
  const [search, setSearch] = useState("");
  const [filterStatus, setFilterStatus] = useState("All");
  const [filterRole, setFilterRole] = useState("All");

  const filtered = useMemo(() => {
    return users.filter((u) => {
      const q = search.toLowerCase();
      const matchSearch =
        !q ||
        `${u.firstName} ${u.lastName}`.toLowerCase().includes(q) ||
        u.email.toLowerCase().includes(q) ||
        (u.department ?? "").toLowerCase().includes(q);
      const matchStatus = filterStatus === "All" || u.status === filterStatus;
      const matchRole = filterRole === "All" || u.role === filterRole;
      return matchSearch && matchStatus && matchRole;
    });
  }, [users, search, filterStatus, filterRole]);

  const stats = useMemo(() => ({
    total: users.length,
    active: users.filter((u) => u.status === "Active").length,
    admins: users.filter((u) => u.role === "Admin").length,
    departments: new Set(users.map((u) => u.department).filter(Boolean)).size,
  }), [users]);

  const handleCreate = async (data) => {
    setActionLoading(true);
    try {
      await createUser(data);
      setShowCreateModal(false);
      addToast(`${data.firstName} ${data.lastName} created successfully!`);
    } catch (e) {
      addToast(e.message, "error");
    } finally {
      setActionLoading(false);
    }
  };

  const handleEdit = async (data) => {
    setActionLoading(true);
    try {
      await updateUser(editingUser.id, data);
      setEditingUser(null);
      addToast("User updated successfully!");
    } catch (e) {
      addToast(e.message, "error");
    } finally {
      setActionLoading(false);
    }
  };

  const handleDelete = async () => {
    setActionLoading(true);
    try {
      await deleteUser(deletingUser.id);
      addToast(`${deletingUser.firstName} ${deletingUser.lastName} deleted.`, "info");
      setDeletingUser(null);
    } catch (e) {
      addToast(e.message, "error");
    } finally {
      setActionLoading(false);
    }
  };

  return (
    <div className={styles.app}>
      <header className={styles.header}>
        <div className={styles.headerInner}>
          <div className={styles.brand}>
            <div className={styles.brandIcon}>⚡</div>
            <div>
              <h1 className={styles.brandName}>UserHub</h1>
              <span className={styles.brandTag}>User Management System</span>
            </div>
          </div>
          <div className={styles.headerRight}>
            <span className={styles.apiTag}>
              <span className={styles.apiDot} style={{ background: "#22c55e" }} />
              .NET API Connected
            </span>
            <button
              className={styles.createBtn}
              onClick={() => setShowCreateModal(true)}
            >
              <span>＋</span> New User
            </button>
          </div>
        </div>
      </header>

      <main className={styles.main}>
        <div className={styles.statsGrid}>
          {[
            { label: "Total Users", value: stats.total, icon: "👥" },
            { label: "Active", value: stats.active, icon: "✅" },
            { label: "Admins", value: stats.admins, icon: "🔑" },
            { label: "Departments", value: stats.departments, icon: "🏢" },
          ].map((s) => (
            <div key={s.label} className={styles.statCard}>
              <span className={styles.statIcon}>{s.icon}</span>
              <div>
                <div className={styles.statValue}>{s.value}</div>
                <div className={styles.statLabel}>{s.label}</div>
              </div>
            </div>
          ))}
        </div>

        <div className={styles.toolbar}>
          <div className={styles.searchWrap}>
            <span className={styles.searchIcon}>🔍</span>
            <input
              className={styles.searchInput}
              placeholder="Search by name, email, department…"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
            />
            {search && (
              <button className={styles.clearSearch} onClick={() => setSearch("")}>✕</button>
            )}
          </div>
          <div className={styles.filters}>
            <select
              className={styles.filterSelect}
              value={filterStatus}
              onChange={(e) => setFilterStatus(e.target.value)}
            >
              {["All", "Active", "Inactive"].map((s) => (
                <option key={s}>{s}</option>
              ))}
            </select>
            <select
              className={styles.filterSelect}
              value={filterRole}
              onChange={(e) => setFilterRole(e.target.value)}
            >
              {["All", "Admin", "Manager", "User", "Viewer"].map((r) => (
                <option key={r}>{r}</option>
              ))}
            </select>
          </div>
        </div>

        <div className={styles.resultsBar}>
          <span className={styles.resultsCount}>
            {filtered.length} user{filtered.length !== 1 ? "s" : ""}
            {search || filterStatus !== "All" || filterRole !== "All" ? " found" : " total"}
          </span>
        </div>

        <UserTable
          users={filtered}
          loading={loading}
          onEdit={setEditingUser}
          onDelete={setDeletingUser}
        />
      </main>

      <Modal open={showCreateModal} onClose={() => setShowCreateModal(false)}>
        <UserForm
          onSubmit={handleCreate}
          onCancel={() => setShowCreateModal(false)}
          loading={actionLoading}
        />
      </Modal>

      <Modal open={!!editingUser} onClose={() => setEditingUser(null)}>
        <UserForm
          initialData={editingUser}
          onSubmit={handleEdit}
          onCancel={() => setEditingUser(null)}
          loading={actionLoading}
        />
      </Modal>

      <Modal open={!!deletingUser} onClose={() => setDeletingUser(null)}>
        <ConfirmDialog
          user={deletingUser}
          onConfirm={handleDelete}
          onCancel={() => setDeletingUser(null)}
          loading={actionLoading}
        />
      </Modal>

      <ToastContainer toasts={toasts} />
    </div>
  );
}
