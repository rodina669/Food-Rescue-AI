export const normalizeStatus = (s) =>
  String(s ?? "").toLowerCase().replace(/[\s_-]/g, "");


export const STATUS_META = {
  // Donnations
  available: { label: "Available", tone: "primary" },
  requested: { label: "Requested", tone: "accent" },
  accepted: { label: "Accepted", tone: "secondary" },
  cancelled: { label: "Cancelled", tone: "danger" },
  expired: { label: "Expired", tone: "muted" },
  delivered: { label: "Delivered", tone: "solid" },
  completed: { label: "Completed", tone: "solid" },

  // Orders
  pending: { label: "Pending", tone: "accent" },
  rejected: { label: "Declined", tone: "danger" },
  declined: { label: "Declined", tone: "danger" },

  // Delivery
  assigned: { label: "Waiting for a volunteer", tone: "accent" },
  claimed: { label: "Claimed", tone: "secondary" },
  pickedup: { label: "Picked up", tone: "primary" },
  intransit: { label: "On the way", tone: "primary" },
};

export const statusKey = normalizeStatus;