import api from "./client";
import { CATEGORIES, categoryKeyFromApi } from "../utils/constants";
import { normalizeStatus } from "../utils/statuses";
import { getCharityId } from "../utils/session";

const unwrap = (data) => (Array.isArray(data) ? data : data?.items ?? []);

//(accepted / picked_up / completed)
const PROGRESS = {
  assigned: "accepted",
  claimed: "accepted",
  pickedup: "picked_up",
  intransit: "picked_up",
  delivered: "completed",
};

const baseFields = (category, quantity) => ({
  category,
  title: CATEGORIES[category].label, 
  quantity,
  unit: "meals",
});

// RequestDto 
const toUiRequest = (r, delivery) => {
  const category = categoryKeyFromApi(r.foodCategory);
  const pending = normalizeStatus(r.status) === "pending";
  const delivered = normalizeStatus(r.donationStatus) === "delivered";
  const deliveryStatus = delivery?.status ?? null;
  return {
    id: r.id,
    donationId: r.donationId,
    ...baseFields(category, r.quantity),
    expiryTime: r.expiryTime,
    createdAt: r.requestedAt,
    requestStatus: r.status,
    donationStatus: r.donationStatus,
    deliveryStatus,
    // StatusBadge
    status: pending ? r.status : deliveryStatus ?? r.donationStatus ?? r.status,
    progress: delivered ? "completed" : PROGRESS[normalizeStatus(deliveryStatus)] ?? "accepted",
    restaurant: { name: r.restaurantName, city: r.restaurantCity },
  };
};

const toUiDonation = (d) => {
  const category = categoryKeyFromApi(d.foodCategory);
  return {
    id: d.id,
    ...baseFields(category, d.quantity),
    shelfLifeHours: d.shelfLifeHours,
    expiryTime: d.expiryTime,
    createdAt: d.createdAt,
    status: d.status,
    restaurant: { name: d.restaurantName, city: d.city },
  };
};

const getRequests = (params) =>
  api.get("/requests", { params: { PageSize: 100, ...params } }).then((r) => unwrap(r.data));


export const getMyRequests = async () => {
  const CharityId = getCharityId();
  const [requests, deliveries] = await Promise.all([
    getRequests({ CharityId }),
    api
      .get("/deliveries", { params: { CharityId, PageSize: 100 } })
      .then((r) => unwrap(r.data))
      .catch(() => []),
  ]);
  const byDonation = new Map(deliveries.map((d) => [d.donationId, d]));
  return requests
    .map((r) => toUiRequest(r, byDonation.get(r.donationId)))
    .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
};


export const getAvailableDonations = async () => {
  const [donations, mine] = await Promise.all([
    api
      .get("/donations", { params: { Status: "Available", PageSize: 100 } })
      .then((r) => unwrap(r.data)),
    getRequests({ CharityId: getCharityId() }),
  ]);
  const taken = new Set(mine.map((r) => r.donationId));
  return donations
    .filter((d) => !taken.has(d.id) && new Date(d.expiryTime) > new Date())
    .map(toUiDonation);
};


export const getCharityDonation = async (id) => {
  const [donation, mine] = await Promise.all([
    api.get(`/donations/${id}`).then((r) => r.data),
    getRequests({ CharityId: getCharityId(), DonationId: id }),
  ]);
  return { ...toUiDonation(donation), myRequest: mine[0] ? toUiRequest(mine[0], null) : null };
};

export const requestDonation = (donationId) =>
  api.post("/requests", { donationId: Number(donationId) }).then((r) => r.data);

export const approveRequest = (requestId) => api.put(`/requests/${requestId}/approve`).then((r) => r.data);
export const declineRequest = (requestId) => api.put(`/requests/${requestId}/decline`).then((r) => r.data);