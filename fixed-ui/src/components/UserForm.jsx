import { useState, useEffect } from "react";
import styles from "./UserForm.module.css";

const ROLES = ["Admin", "Manager", "User", "Viewer"];
const DEPARTMENTS = [
  "Engineering",
  "Marketing",
  "HR",
  "Finance",
  "Operations",
  "Sales",
  "Design",
];
const STATUSES = ["Active", "Inactive"];

const empty = {
  firstName: "",
  lastName: "",
  email: "",
  phone: "",
  role: "User",
  department: "Engineering",
  status: "Active",
};

export default function UserForm({ onSubmit, onCancel, initialData, loading }) {
  const [form, setForm] = useState(empty);
  const [errors, setErrors] = useState({});
  const [touched, setTouched] = useState({});

  useEffect(() => {
    if (initialData) setForm({ ...empty, ...initialData });
    else setForm(empty);
    setErrors({});
    setTouched({});
  }, [initialData]);

  const validate = (data) => {
    const e = {};
    if (!data.firstName.trim()) e.firstName = "First name is required";
    if (!data.lastName.trim()) e.lastName = "Last name is required";
    if (!data.email.trim()) e.email = "Email is required";
    else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(data.email))
      e.email = "Invalid email address";
    if (data.phone && !/^[\d\s\+\-\(\)]{7,15}$/.test(data.phone))
      e.phone = "Invalid phone number";
    return e;
  };

  const handleChange = (field, value) => {
    const updated = { ...form, [field]: value };
    setForm(updated);
    if (touched[field]) {
      const e = validate(updated);
      setErrors((prev) => ({ ...prev, [field]: e[field] }));
    }
  };

  const handleBlur = (field) => {
    setTouched((prev) => ({ ...prev, [field]: true }));
    const e = validate(form);
    setErrors((prev) => ({ ...prev, [field]: e[field] }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    const allTouched = Object.keys(empty).reduce(
      (acc, k) => ({ ...acc, [k]: true }),
      {}
    );
    setTouched(allTouched);
    const e2 = validate(form);
    setErrors(e2);
    if (Object.keys(e2).filter((k) => e2[k]).length > 0) return;
    await onSubmit(form);
  };

  const isEditing = !!initialData;

  return (
    <form className={styles.form} onSubmit={handleSubmit} noValidate>
      <div className={styles.formHeader}>
        <div className={styles.formIcon}>{isEditing ? "✏️" : "👤"}</div>
        <div>
          <h2 className={styles.formTitle}>
            {isEditing ? "Edit User" : "Create New User"}
          </h2>
          <p className={styles.formSubtitle}>
            {isEditing
              ? "Update user information below"
              : "Fill in the details to add a new user"}
          </p>
        </div>
      </div>

      <div className={styles.row}>
        <Field
          label="First Name"
          required
          error={errors.firstName}
          touched={touched.firstName}
        >
          <input
            className={`${styles.input} ${touched.firstName && errors.firstName ? styles.inputError : ""}`}
            value={form.firstName}
            onChange={(e) => handleChange("firstName", e.target.value)}
            onBlur={() => handleBlur("firstName")}
            placeholder="e.g. Priya"
          />
        </Field>
        <Field
          label="Last Name"
          required
          error={errors.lastName}
          touched={touched.lastName}
        >
          <input
            className={`${styles.input} ${touched.lastName && errors.lastName ? styles.inputError : ""}`}
            value={form.lastName}
            onChange={(e) => handleChange("lastName", e.target.value)}
            onBlur={() => handleBlur("lastName")}
            placeholder="e.g. Sharma"
          />
        </Field>
      </div>

      <Field
        label="Email Address"
        required
        error={errors.email}
        touched={touched.email}
      >
        <input
          type="email"
          className={`${styles.input} ${touched.email && errors.email ? styles.inputError : ""}`}
          value={form.email}
          onChange={(e) => handleChange("email", e.target.value)}
          onBlur={() => handleBlur("email")}
          placeholder="priya@company.com"
        />
      </Field>

      <Field label="Phone Number" error={errors.phone} touched={touched.phone}>
        <input
          type="tel"
          className={`${styles.input} ${touched.phone && errors.phone ? styles.inputError : ""}`}
          value={form.phone}
          onChange={(e) => handleChange("phone", e.target.value)}
          onBlur={() => handleBlur("phone")}
          placeholder="+91 98765 43210"
        />
      </Field>

      <div className={styles.row}>
        <Field label="Role" required>
          <select
            className={styles.select}
            value={form.role}
            onChange={(e) => handleChange("role", e.target.value)}
          >
            {ROLES.map((r) => (
              <option key={r}>{r}</option>
            ))}
          </select>
        </Field>
        <Field label="Department" required>
          <select
            className={styles.select}
            value={form.department}
            onChange={(e) => handleChange("department", e.target.value)}
          >
            {DEPARTMENTS.map((d) => (
              <option key={d}>{d}</option>
            ))}
          </select>
        </Field>
      </div>

      <Field label="Status">
        <div className={styles.statusToggle}>
          {STATUSES.map((s) => (
            <button
              type="button"
              key={s}
              className={`${styles.statusBtn} ${form.status === s ? styles.statusActive : ""} ${s === "Active" ? styles.statusActiveGreen : styles.statusActiveRed}`}
              onClick={() => handleChange("status", s)}
            >
              <span
                className={`${styles.statusDot} ${s === "Active" ? styles.dotGreen : styles.dotRed}`}
              />
              {s}
            </button>
          ))}
        </div>
      </Field>

      <div className={styles.actions}>
        <button
          type="button"
          className={styles.cancelBtn}
          onClick={onCancel}
          disabled={loading}
        >
          Cancel
        </button>
        <button type="submit" className={styles.submitBtn} disabled={loading}>
          {loading ? (
            <span className={styles.spinner} />
          ) : isEditing ? (
            "Save Changes"
          ) : (
            "Create User"
          )}
        </button>
      </div>
    </form>
  );
}

function Field({ label, required, error, touched, children }) {
  return (
    <div className={styles.field}>
      <label className={styles.label}>
        {label}
        {required && <span className={styles.required}>*</span>}
      </label>
      {children}
      {touched && error && <span className={styles.errorMsg}>{error}</span>}
    </div>
  );
}
