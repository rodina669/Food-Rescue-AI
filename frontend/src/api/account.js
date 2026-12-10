import api from "./client";
import { normalizeUser } from "./auth";

const unwrap = (data) => (Array.isArray(data) ? data : data?.items ?? []);

/* ---------------- Profile ---------------- */

export const getProfile = () => api.get("/users/profile").then((r) => normalizeUser(r.data));

// PUT /users/profile 
export const updateProfile = (user, changes = {}) => {
  const p = user.profile ?? {};
  return api
    .put("/users/profile", {
      name: user.name,
      phone: user.phone,
      businessName: p.businessName ?? null,
      city: p.city ?? null,
      address: p.address ?? null,
      latitude: p.latitude ?? null,
      longitude: p.longitude ?? null,
      sourceType: p.sourceType ?? null,
      capacity: p.capacity ?? null,
      currentDemand: p.currentDemand ?? null,
      vehicleType: p.vehicleType ?? null,
      isAvailable: p.isAvailable ?? null,
      ...changes,
    })
    .then((r) => normalizeUser(r.data));
};

export const changePassword = (data) => api.put("/users/change-password", data).then((r) => r.data);

export const updateLocation = ({ lat, lng }) =>
  api.put("/users/location", { latitude: lat, longitude: lng }).then((r) => r.data);

/* ---------------- Admin ---------------- */

export const getUsers = ({ role, page = 1, pageSize = 10 } = {}) =>
  api.get("/users", { params: { role: role || undefined, page, pageSize } }).then((r) => ({
    items: unwrap(r.data).map(normalizeUser),
    totalCount: r.data?.totalCount ?? 0,
    page: r.data?.page ?? page,
    pageSize: r.data?.pageSize ?? pageSize,
  }));

export const createResetToken = (id) => api.post(`/users/${id}/reset-token`).then((r) => r.data);

/* ---------------- Notifications ---------------- */

const toNotification = (n) => ({
  id: n.id,
  title: n.title ?? n.type ?? "Notification",
  message: n.message ?? n.body ?? n.content ?? "",
  read: n.isRead ?? n.read ?? false,
  createdAt: n.createdAt ?? n.date ?? null,
});

export const getNotifications = (unreadOnly = false) =>
  api.get("/notifications", { params: { unreadOnly } }).then((r) => unwrap(r.data).map(toNotification));

export const getUnreadCount = () =>
  api.get("/notifications/unread-count").then((r) =>
    typeof r.data === "number" ? r.data : r.data?.count ?? r.data?.unreadCount ?? 0
  );

export const markRead = (id) => api.put(`/notifications/${id}/read`).then((r) => r.data);
export const markAllRead = () => api.put("/notifications/read-all").then((r) => r.data);