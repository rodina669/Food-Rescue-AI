export const ROLES = {
  restaurant: "restaurant",
  charity: "charity",
  volunteer: "volunteer",
  admin: "admin",
};

export const HOME = {
  restaurant: "/restaurant/dashboard",
  charity: "/charity/dashboard",
  volunteer: "/volunteer/tasks",
  admin: "/admin/users",
};

export const homeFor = (role) => HOME[role] ?? "/login";
