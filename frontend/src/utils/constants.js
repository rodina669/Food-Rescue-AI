import { Soup, Croissant, Milk, Salad, CakeSlice, CupSoda, Drumstick } from "lucide-react";

export const CATEGORIES = {
  cooked: { label: "Cooked Meals", api: "Cooked Meals", icon: Soup },
  bakery: { label: "Bakery", api: "Bakery", icon: Croissant },
  dairy: { label: "Dairy", api: "Dairy", icon: Milk },
  produce: { label: "Fruits & Vegetables", api: "Fruits & Vegetables", icon: Salad },
  desserts: { label: "Desserts", api: "Desserts", icon: CakeSlice },
  beverages: { label: "Beverages", api: "Beverages", icon: CupSoda },
  meat: { label: "Meat & Poultry", api: "Meat & Poultry", icon: Drumstick },
};

export const STATUSES = [
  { key: "available", label: "Available" },
  { key: "requested", label: "Requested" },
  { key: "accepted", label: "Accepted" },
  { key: "delivered", label: "Delivered" },
  { key: "cancelled", label: "Cancelled" },
  { key: "expired", label: "Expired" },
];


export const DONATION_FLOW = [
  { key: "available", label: "Available" },
  { key: "requested", label: "Requested" },
  { key: "accepted", label: "Accepted" },
  { key: "delivered", label: "Delivered" },
];



export const CATEGORY_TO_API = Object.fromEntries(
  Object.entries(CATEGORIES).map(([key, c]) => [key, c.api])
);

const norm = (s) => String(s ?? "").toLowerCase().replace(/[^a-z]/g, "");

export const categoryKeyFromApi = (value) =>
  Object.keys(CATEGORIES).find((k) => norm(CATEGORIES[k].api) === norm(value)) ?? "cooked";