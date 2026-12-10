import api from "./client";
import { CATEGORIES, categoryKeyFromApi } from "../utils/constants";
import { normalizeStatus } from "../utils/statuses";
import { getVolunteerId } from "../utils/session";
import { haversineKm } from "../utils/geo";

const unwrap = (data) => (Array.isArray(data) ? data : data?.items ?? []);


const toUiStatus = (status) => {
  const k = normalizeStatus(status);
  if (["assigned", "pending", "available"].includes(k)) return "pending";
  if (["pickedup", "intransit"].includes(k)) return "picked_up";
  if (["delivered", "completed"].includes(k)) return "completed";
  if (["cancelled", "failed", "rejected"].includes(k)) return k;
  return "accepted"; // Claimed / Accepted ...
};


const API_STATUS = {
  picked_up: "Picked Up",
  completed: "Delivered",
};

const toUiTask = (d) => {
  const category = categoryKeyFromApi(d.foodCategory);
  const from = { lat: d.restaurantLatitude, lng: d.restaurantLongitude };
  const to = { lat: d.charityLatitude, lng: d.charityLongitude };
  const hasCoords = [from.lat, from.lng, to.lat, to.lng].every((v) => typeof v === "number");

  const km = hasCoords ? +(haversineKm(from, to) * 1.3).toFixed(1) : null;

  return {
    id: d.id,
    donationId: d.donationId,
    title: CATEGORIES[category].label,
    quantity: d.quantity,
    unit: "meals",
    status: toUiStatus(d.status),
    apiStatus: d.status,
    volunteer: d.volunteerId ? { id: d.volunteerId, name: d.volunteerName } : null,
    isMine:d.volunteerId != null && String(d.volunteerId) === String(getVolunteerId()),
    distanceKm: km,
    estimatedMinutes: km != null ? Math.max(5, Math.round(km * 3.5)) : null,
    restaurant: { name: d.restaurantName, address: d.restaurantAddress, ...from },
    charity: { name: d.charityName, address: d.charityAddress, ...to },
  };
};


export const getTasks = async () => {
  const [available, mine] = await Promise.all([
    api.get("/deliveries/available").then((r) => unwrap(r.data)),
    api
      .get("/deliveries", { params: { VolunteerId: getVolunteerId(), PageSize: 100 } })
      .then((r) => unwrap(r.data))
      .catch(() => []),
  ]);
  const all = new Map();
  [...available, ...mine].forEach((d) => all.set(d.id, d));
  return [...all.values()].map(toUiTask);
};

export const getTask = (id) => api.get(`/deliveries/${id}`).then((r) => toUiTask(r.data));

export const acceptTask = (id) => api.put(`/deliveries/${id}/claim`).then((r) => r.data);

export const updateTaskStatus = (id, status) =>
  api.put(`/deliveries/${id}/status`, { status: API_STATUS[status] ?? status }).then((r) => r.data);

/* ---------------- Route ---------------- */

const toPoint = (p) =>
  Array.isArray(p)
    ? { lat: p[0], lng: p[1] }
    : { lat: p.lat ?? p.latitude, lng: p.lng ?? p.lon ?? p.longitude };

const toAlgorithm = (value) => {
  const v = String(value ?? "").toLowerCase();
  if (v.includes("bfs") || v.includes("breadth")) return "bfs";
  if (v.includes("ucs") || v.includes("uniform")) return "ucs";
  return "astar";
};

const toRoute = (r) => ({
  algorithm: toAlgorithm(r.algorithm ?? r.algo ?? r.name),
  distanceKm:
    r.distanceKm ?? r.distance ?? (r.distanceMeters != null ? +(r.distanceMeters / 1000).toFixed(2) : null),
  nodesExplored: r.nodesExplored ?? r.nodes_explored ?? r.explored ?? null,
  path: (r.path ?? r.coordinates ?? r.points ?? r.nodes ?? []).map(toPoint),
});


export const getTaskRoutes = async (id) => {
  const data = await api.get(`/deliveries/${id}/route`).then((r) => r.data);
  let list;
  if (Array.isArray(data)) list = data;
  else if (Array.isArray(data?.routes)) list = data.routes;
  else if (data?.astar || data?.bfs || data?.ucs) {
    list = Object.entries(data)
      .filter(([, v]) => v && typeof v === "object")
      .map(([k, v]) => ({ algorithm: k, ...v }));
  } else list = [data];
  return list.map(toRoute);
};