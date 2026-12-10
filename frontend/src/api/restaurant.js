import api from "./client";
import { getRestaurantId } from "../utils/session";

export const getStats = async () => {
  const s = await api.get(`/donations/stats/${getRestaurantId()}`).then((r) => r.data);
  return {
    totalDonations: s.totalDonations,
    totalMeals: s.totalMealsDonated,
    activeDonations: s.activeDonations,
    deliveredDonations: s.deliveredDonations,
    cancelledOrExpired: s.cancelledOrExpired,
  };
};

const unwrap = (data) => (Array.isArray(data) ? data : data?.items ?? []);
const firstNumber = (...values) => values.find((v) => typeof v === "number") ?? null;


export const toUiPrediction = (p) => {
  if (typeof p === "number") return { id: null, date: new Date().toISOString(), surplus: p };
  return {
    id: p.id ?? p.predictionId ?? null,
    date: p.createdAt ?? p.predictedAt ?? p.date ?? new Date().toISOString(),
    surplus: firstNumber(
      p.predictedSurplus, p.predicted_surplus, p.predictedSurplusQuantity, p.predictedQuantity,
      p.surplus, p.prediction, p.expectedSurplusMeals
    ),
    quantityProduced: p.quantityProduced ?? null,
    sourceType: p.sourceType ?? null,
    category: p.category ?? null,
    shelfLifeHours: p.shelfLifeHours ?? null,
    temperature: p.temperature ?? null,
    month: p.month ?? null,
  };
};


export const getPredictions = async () => {
  const data = await api.get(`/predictions/restaurant/${getRestaurantId()}`).then((r) => r.data);
  return unwrap(data)
    .map(toUiPrediction)
    .sort((a, b) => new Date(a.date) - new Date(b.date));
};

export const predictSurplus = async (input) => {
  const data = await api
    .post("/predictions", { restaurantId: getRestaurantId(), ...input })
    .then((r) => r.data);
  return { ...toUiPrediction(data), ...pickInput(input) };
};

const pickInput = (i) => ({
  quantityProduced: i.quantityProduced,
  sourceType: i.sourceType,
  category: i.category,
  shelfLifeHours: i.shelfLifeHours,
  temperature: i.temperature,
  month: i.month,
});