import api from "./client";

const ROLE_TO_API = {
  restaurant: "Restaurant",
  charity: "Charity",
  volunteer: "Volunteer",
};

export const normalizeUser = (u) => ({
  id: u.id,
  name: u.name,
  email: u.email,
  phone: u.phone,
  role: String(u.role ?? "").toLowerCase(),
  createdAt: u.createdAt,
  profile: u.profile ?? null,
  isAvailable: u.profile?.isAvailable ?? null,
  address: u.profile?.address ?? null,
  location:
    u.profile?.latitude != null && u.profile?.longitude != null
      ? { lat: u.profile.latitude, lng: u.profile.longitude }
      : null,
});

const normalizeAuth = (data) => ({ ...data, user: normalizeUser(data.user) });

export const login = (data) =>
  api.post("/auth/login", data).then((r) => normalizeAuth(r.data));

export const register = ({ location, role, ...rest }) =>
  api
    .post("/auth/register", {
      ...rest, // name, email, password, phone, address
      role: ROLE_TO_API[role] ?? role,
      latitude: location?.lat ?? null,
      longitude: location?.lng ?? null,
    })
    .then((r) => normalizeAuth(r.data));

export const resetPassword = (data) =>
  api.post("/auth/reset-password", data).then((r) => r.data);