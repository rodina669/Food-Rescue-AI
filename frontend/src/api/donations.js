import api from "./client";
import { CATEGORIES, CATEGORY_TO_API, categoryKeyFromApi } from "../utils/constants";
import { normalizeStatus } from "../utils/statuses";
import { getRestaurantId } from "../utils/session";


const unwrap = (data) => (Array.isArray(data) ? data : data?.items ?? []);


const pickRequest = (requests) =>
  requests.find((r) => normalizeStatus(r.status) === "accepted") ??
  requests.find((r) => normalizeStatus(r.status) === "pending") ??
  null;


const toUiDonation = (d, request) => {
  const category = categoryKeyFromApi(d.foodCategory);
  return {
    id: d.id,
    title: CATEGORIES[category].label, 
    category,
    quantity: d.quantity,
    unit: "meals",
    notes: "",
    shelfLifeHours: d.shelfLifeHours,
    expiryTime: d.expiryTime,
    createdAt: d.createdAt,
    status: d.status,
    restaurantName: d.restaurantName,
    charity: request
      ? { id: request.charityId, name: request.charityName, requestStatus: request.status }
      : null,
  };
};

export const getDonations = async (params = {}) => {
  const restaurantId = getRestaurantId();
  const [donations, requests] = await Promise.all([
    api
      .get("/donations", { params: { RestaurantId: restaurantId, PageSize: 100, ...params } })
      .then((r) => unwrap(r.data)),
    api
      .get("/requests", { params: { RestaurantId: restaurantId, PageSize: 100 } })
      .then((r) => unwrap(r.data))
      .catch(() => []),
  ]);
  return donations.map((d) =>
    toUiDonation(d, pickRequest(requests.filter((r) => r.donationId === d.id)))
  );
};

export const getDonation = async (id) => {
  const [donation, requests] = await Promise.all([
    api.get(`/donations/${id}`).then((r) => r.data),
    api
      .get("/requests", { params: { DonationId: id, PageSize: 50 } })
      .then((r) => unwrap(r.data))
      .catch(() => []),
  ]);
  return toUiDonation(donation, pickRequest(requests));
};


export const createDonation = async (payload) => {
  const hoursLeft = Math.ceil((new Date(payload.expiryTime) - Date.now()) / 3.6e6);
  const shelfLifeHours = payload.shelfLifeHours ?? Math.min(168, Math.max(1, hoursLeft));

  const res = await api
    .post("/donations", {
      foodCategory: CATEGORY_TO_API[payload.category] ?? payload.category,
      quantity: payload.quantity,
      shelfLifeHours,
    })
    .then((r) => r.data);


  const id = res?.id ?? res?.donationId;
  return id ? getDonation(id) : res;
};

export const getSuggestedCharities = ({ donationId }) =>
  api.get(`/donations/${donationId}/recommended-charities`).then((r) =>
    unwrap(r.data).map((c) => ({
      id: c.id ?? c.charityId,
      name: c.name ?? c.charityName,
      distanceKm: c.distanceKm ?? c.distance ?? null,
      matchScore: c.matchScore ?? c.score ?? 0,
    }))
  );


export const assignCharity = async (id, charityId) => {
  await api.put(`/donations/${id}/offer`, { charityId });
  return getDonation(id);
};


