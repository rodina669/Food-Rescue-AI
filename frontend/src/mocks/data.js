const hoursFromNow = (h) => new Date(Date.now() + h * 3600 * 1000).toISOString();
const daysFromNow = (d) => hoursFromNow(d * 24);

export const users = [
  { id: 1, name: "Green Fork Restaurant", email: "restaurant@demo.com", role: "restaurant" },
  { id: 2, name: "Egyptian Food Bank", email: "charity@demo.com", role: "charity" },
  { id: 3, name: "Omar Hassan", email: "volunteer@demo.com", role: "volunteer" },
];

export const restaurant = {
  id: users[0].id,
  name: users[0].name,
  email: users[0].email,
};

export const DEMO_PASSWORD = "demo1234";

export const charities = [
  { id: 1, name: "Egyptian Food Bank", distanceKm: 2.4, matchScore: 0.94, acceptsCategories: ["cooked", "bakery", "fresh"] },
  { id: 2, name: "Resala Charity", distanceKm: 3.8, matchScore: 0.89, acceptsCategories: ["cooked", "fresh"] },
  { id: 3, name: "Orman Association", distanceKm: 5.1, matchScore: 0.83, acceptsCategories: ["cooked", "bakery"] },
  { id: 4, name: "Hope Kitchen", distanceKm: 7.6, matchScore: 0.76, acceptsCategories: ["fresh", "bakery"] },
];

export const donations = [
  { id: 101, title: "Grilled chicken & rice", category: "cooked", quantity: 40, unit: "meals", status: "pending",
    expiryTime: hoursFromNow(6), createdAt: hoursFromNow(-1), charity: null, notes: "Packed in sealed trays." },
  { id: 102, title: "Fresh bread loaves", category: "bakery", quantity: 60, unit: "pieces", status: "accepted",
    expiryTime: hoursFromNow(10), createdAt: hoursFromNow(-3), charity: charities[0], notes: "Baked this morning." },
  { id: 103, title: "Vegetable soup", category: "cooked", quantity: 25, unit: "meals", status: "picked_up",
    expiryTime: hoursFromNow(4), createdAt: hoursFromNow(-5), charity: charities[1], notes: "" },
  { id: 104, title: "Pasta trays", category: "cooked", quantity: 30, unit: "meals", status: "completed",
    expiryTime: daysFromNow(-1), createdAt: daysFromNow(-1.2), charity: charities[2], notes: "" },
  { id: 105, title: "Mixed salads", category: "fresh", quantity: 20, unit: "meals", status: "completed",
    expiryTime: daysFromNow(-2), createdAt: daysFromNow(-2.3), charity: charities[0], notes: "" },
  { id: 106, title: "Falafel sandwiches", category: "cooked", quantity: 50, unit: "meals", status: "completed",
    expiryTime: daysFromNow(-3), createdAt: daysFromNow(-3.1), charity: charities[3], notes: "" },
  { id: 107, title: "Fruit platters", category: "fresh", quantity: 15, unit: "meals", status: "completed",
    expiryTime: daysFromNow(-4), createdAt: daysFromNow(-4.2), charity: charities[1], notes: "" },
  { id: 108, title: "Dessert boxes", category: "bakery", quantity: 35, unit: "meals", status: "completed",
    expiryTime: daysFromNow(-6), createdAt: daysFromNow(-6.1), charity: charities[2], notes: "" },
];

donations.find((d) => d.id === 101).suggestedCharity = charities[0];

donations.push({
  id: 109, title: "Mixed pastries", category: "bakery", quantity: 45, unit: "pieces",
  status: "pending", expiryTime: hoursFromNow(8), createdAt: hoursFromNow(-0.5),
  charity: null, suggestedCharity: null, notes: "Assorted sweet and savory pastries.",
});

donations.forEach((d) => {
  d.restaurant = { id: restaurant.id, name: restaurant.name };
});

const forecast = [38, 52, 45, 60, 41, 70, 55];
export const predictions = forecast.map((v, i) => ({
  date: daysFromNow(i + 1),
  expectedSurplusMeals: v,
  confidence: 0.9 - i * 0.03,
}));

export const tasks = [
  {
    id: 201, donationId: 102, title: "Fresh bread loaves", quantity: 60, unit: "pieces",
    status: "pending", volunteer: null, distanceKm: 3.4, estimatedMinutes: 15,
    restaurant: { name: "Green Fork Restaurant", address: "12 Nile St, Zamalek, Cairo", lat: 30.0626, lng: 31.2197 },
    charity: { name: "Egyptian Food Bank", address: "25 Tahrir St, Downtown, Cairo", lat: 30.0444, lng: 31.2357 },
  },
  {
    id: 202, title: "Falafel sandwiches", quantity: 50, unit: "meals",
    status: "pending", volunteer: null, distanceKm: 11.8, estimatedMinutes: 32,
    restaurant: { name: "Green Fork Restaurant", address: "12 Nile St, Zamalek, Cairo", lat: 30.0626, lng: 31.2197 },
    charity: { name: "Hope Kitchen", address: "9 Road 9, Maadi, Cairo", lat: 29.9602, lng: 31.2569 },
  },
  {
    id: 203, donationId: 103, title: "Vegetable soup", quantity: 25, unit: "meals",
    status: "picked_up", volunteer: { id: users[2].id, name: users[2].name }, distanceKm: 9.1, estimatedMinutes: 27,
    restaurant: { name: "Green Fork Restaurant", address: "12 Nile St, Zamalek, Cairo", lat: 30.0626, lng: 31.2197 },
    charity: { name: "Resala Charity", address: "40 Abbas El Akkad, Nasr City, Cairo", lat: 30.0561, lng: 31.3301 },
  },
];


const makePath = (from, to, bend, steps = 8) =>
  Array.from({ length: steps + 1 }, (_, i) => {
    const t = i / steps;
    const curve = Math.sin(Math.PI * t) * bend;
    return {
      lat: from.lat + (to.lat - from.lat) * t + curve,
      lng: from.lng + (to.lng - from.lng) * t - curve * 0.5,
    };
  });

const buildRoutes = (task) => {
  const path = makePath(task.restaurant, task.charity, 0.002);
  return [
    { algorithm: "astar", distanceKm: task.distanceKm, nodesExplored: 120, path },
    { algorithm: "ucs", distanceKm: task.distanceKm, nodesExplored: 540, path },
    {
      algorithm: "bfs",
      distanceKm: +(task.distanceKm * 1.18).toFixed(1),
      nodesExplored: 910,
      path: makePath(task.restaurant, task.charity, -0.006),
    },
  ];
};

export const taskRoutes = Object.fromEntries(tasks.map((t) => [t.id, buildRoutes(t)]));



const restaurantLocation = { address: "12 Nile St, Zamalek, Cairo", lat: 30.0626, lng: 31.2197 };
const charityLocations = {
  "Egyptian Food Bank": { address: "25 Tahrir St, Downtown, Cairo", lat: 30.0444, lng: 31.2357 },
  "Resala Charity": { address: "40 Abbas El Akkad, Nasr City, Cairo", lat: 30.0561, lng: 31.3301 },
  "Orman Association": { address: "7 Gamaa St, Giza", lat: 30.0131, lng: 31.2089 },
  "Hope Kitchen": { address: "9 Road 9, Maadi, Cairo", lat: 29.9602, lng: 31.2569 },
};

const toRad = (d) => (d * Math.PI) / 180;
const haversineKm = (a, b) => {
  const dLat = toRad(b.lat - a.lat);
  const dLng = toRad(b.lng - a.lng);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(a.lat)) * Math.cos(toRad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * 6371 * Math.asin(Math.sqrt(h));
};


export function createTaskForDonation(donation) {
  if (tasks.some((t) => t.donationId === donation.id)) return null;

  const from = { name: donation.restaurant?.name ?? restaurant.name, ...restaurantLocation };
  const to = {
    name: donation.charity.name,
    ...(charityLocations[donation.charity.name] ?? charityLocations["Egyptian Food Bank"]),
  };
  const km = +(haversineKm(from, to) * 1.3).toFixed(1); 

  const task = {
    id: Date.now(),
    donationId: donation.id,
    title: donation.title,
    quantity: donation.quantity,
    unit: donation.unit,
    status: "pending",
    volunteer: null,
    distanceKm: km,
    estimatedMinutes: Math.max(5, Math.round(km * 3.5)),
    restaurant: from,
    charity: to,
  };

  tasks.unshift(task);
  taskRoutes[task.id] = buildRoutes(task);
  return task;
}