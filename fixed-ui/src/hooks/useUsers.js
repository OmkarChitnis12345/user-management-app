import { useState, useCallback, useEffect } from "react";
import { userService } from "../services/api";

export function useUsers() {
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  // ── Fetch all users from API ───────────────────────────────────────────
  const fetchUsers = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      // GET /api/users returns: { success, data: { items, totalCount, page, pageSize } }
      const response = await userService.getAll();
      const items = response?.data?.items ?? [];
      setUsers(items);
    } catch (e) {
      setError(e.message);
    } finally {
      setLoading(false);
    }
  }, []);

  // Load on mount
  useEffect(() => {
    fetchUsers();
  }, [fetchUsers]);

  // ── Create ─────────────────────────────────────────────────────────────
  const createUser = useCallback(async (userData) => {
    setLoading(true);
    setError(null);
    try {
      // POST /api/users returns: { success, data: UserDto }
      const response = await userService.create(userData);
      const newUser = response?.data;
      setUsers((prev) => [newUser, ...prev]);
      return newUser;
    } catch (e) {
      setError(e.message);
      throw e;
    } finally {
      setLoading(false);
    }
  }, []);

  // ── Update ─────────────────────────────────────────────────────────────
  const updateUser = useCallback(async (id, userData) => {
    setLoading(true);
    setError(null);
    try {
      // PUT /api/users/{id} returns: { success, data: UserDto }
      const response = await userService.update(id, userData);
      const updatedUser = response?.data;
      setUsers((prev) =>
        prev.map((u) => (u.id === id ? updatedUser : u))
      );
      return updatedUser;
    } catch (e) {
      setError(e.message);
      throw e;
    } finally {
      setLoading(false);
    }
  }, []);

  // ── Delete ─────────────────────────────────────────────────────────────
  const deleteUser = useCallback(async (id) => {
    setLoading(true);
    setError(null);
    try {
      // DELETE /api/users/{id} — soft deletes on server side
      await userService.delete(id);
      setUsers((prev) => prev.filter((u) => u.id !== id));
    } catch (e) {
      setError(e.message);
      throw e;
    } finally {
      setLoading(false);
    }
  }, []);

  return { users, loading, error, createUser, updateUser, deleteUser, refetch: fetchUsers };
}
