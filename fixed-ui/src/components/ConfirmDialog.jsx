import styles from "./ConfirmDialog.module.css";

export default function ConfirmDialog({ user, onConfirm, onCancel, loading }) {
  if (!user) return null;
  return (
    <div className={styles.wrap}>
      <div className={styles.icon}>⚠️</div>
      <h3 className={styles.title}>Delete User?</h3>
      <p className={styles.msg}>
        Are you sure you want to delete{" "}
        <strong>{user.firstName} {user.lastName}</strong>? This action cannot be undone.
      </p>
      <div className={styles.actions}>
        <button className={styles.cancelBtn} onClick={onCancel} disabled={loading}>
          Cancel
        </button>
        <button className={styles.deleteBtn} onClick={onConfirm} disabled={loading}>
          {loading ? <span className={styles.spinner} /> : "Delete User"}
        </button>
      </div>
    </div>
  );
}
