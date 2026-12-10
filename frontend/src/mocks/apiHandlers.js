import { http, HttpResponse, delay } from "msw";
import { apiCharities, apiDonations, apiRequests, apiDeliveries, makeRequest, makeDelivery } from "./apiData";

const API = import.meta.env.VITE_API_URL ?? "/api";

const paged = (items, page = 1, pageSize = 20) => ({
  page,
  pageSize,
  totalCount: items.length,
  items: items.slice((page - 1) * pageSize, page * pageSize),
});

const same = (a, b) => String(a ?? "").toLowerCase() === String(b ?? "").toLowerCase();

const predictionHistory = Array.from({ length: 7 }, (_, i) => ({
  id: i + 1,
  restaurantId: 1,
  quantityProduced: 80 + i * 6,
  sourceType: "Restaurant",
  category: "Cooked Meals",
  shelfLifeHours: 6,
  temperature: 24,
  month: new Date().getMonth() + 1,
  predictedSurplus: [14, 18, 11, 22, 16, 25, 19][i],
  createdAt: new Date(Date.now() - (7 - i) * 24 * 3600 * 1000).toISOString(),
}));

/* ---------------- Auth ---------------- */

const profile = (extra) => ({
  businessName: null, city: "Cairo", address: null, latitude: null, longitude: null,
  sourceType: null, capacity: null, currentDemand: null, vehicleType: null, isAvailable: null,
  ...extra,
});

const demoUsers = [
  {
    id: 1, name: "Green Fork Restaurant", email: "restaurant@demo.com", phone: "01000000001",
    role: "Restaurant", createdAt: new Date().toISOString(),
    profile: profile({ id: 1, businessName: "Green Fork Restaurant", address: "12 Nile St, Zamalek", latitude: 30.0626, longitude: 31.2197, sourceType: "Restaurant" }),
  },
  {
    id: 2, name: "Egyptian Food Bank", email: "charity@demo.com", phone: "01000000002",
    role: "Charity", createdAt: new Date().toISOString(),
    profile: profile({ id: 1, businessName: "Egyptian Food Bank", address: "25 Tahrir St, Downtown", latitude: 30.0444, longitude: 31.2357, capacity: 500, currentDemand: 120 }),
  },
  {
    id: 3, name: "Omar Hassan", email: "volunteer@demo.com", phone: "01000000003",
    role: "Volunteer", createdAt: new Date().toISOString(),
    profile: profile({ id: 1, vehicleType: "Motorbike", isAvailable: true }),
  },
  {
    id: 4, name: "System Admin", email: "admin@demo.com", phone: "01000000004",
    role: "Admin", createdAt: new Date().toISOString(), profile: null,
  },
];
const registered = [];

const authResponse = (user) => ({
  token: `mock-jwt-${user.id}`,
  expiresAt: new Date(Date.now() + 24 * 3600 * 1000).toISOString(),
  user,
});

//VITE_MOCK_AUTH=false
export const authHandlers =
  import.meta.env.VITE_MOCK_AUTH === "false"
    ? []
    : [
        http.post(`${API}/auth/login`, async ({ request }) => {
          const { email } = await request.json();
          await delay(500);
          const key = String(email ?? "").trim().toLowerCase();
          const user = [...demoUsers, ...registered].find((u) => u.email === key);
          if (!user) {
            return HttpResponse.json({ message: "Invalid email or password" }, { status: 401 });
          }
          return HttpResponse.json(authResponse(user));
        }),

        http.post(`${API}/auth/register`, async ({ request }) => {
          const body = await request.json();
          await delay(600);
          const key = String(body.email ?? "").trim().toLowerCase();
          if ([...demoUsers, ...registered].some((u) => u.email === key)) {
            return HttpResponse.json({ message: "Email already registered" }, { status: 409 });
          }
          const id = Date.now();
          const isVolunteer = same(body.role, "volunteer");
          const user = {
            id, name: body.name, email: key, phone: body.phone, role: body.role,
            createdAt: new Date().toISOString(),
            profile: profile({
              id,
              businessName: isVolunteer ? null : body.name,
              city: body.city ?? null,
              address: body.address ?? null,
              latitude: body.latitude ?? null,
              longitude: body.longitude ?? null,
              sourceType: body.sourceType ?? null,
              capacity: body.capacity ?? null,
              currentDemand: body.currentDemand ?? null,
              vehicleType: body.vehicleType ?? null,
              isAvailable: isVolunteer ? true : null,
            }),
          };
          registered.push(user);
          return HttpResponse.json(authResponse(user));
        }),

        http.post(`${API}/auth/reset-password`, async ({ request }) => {
          const { token } = await request.json();
          await delay(600);
          // for test : demo-token
          if (token !== "demo-token") {
            return HttpResponse.json({ message: "This token is invalid or has expired." }, { status: 400 });
          }
          return HttpResponse.json({ message: "Password updated successfully." });
        }),
      ];


const withDonationStatus = (r) => ({
  ...r,
  donationStatus: apiDonations.find((d) => d.id === r.donationId)?.status ?? r.donationStatus,
});


/* ---------------- Restaurant: donations ---------------- */

export const restaurantHandlers = [
  http.get(`${API}/donations`, async ({ request }) => {
    await delay(400);
    const q = new URL(request.url).searchParams;
    const status = q.get("Status");
    const category = q.get("FoodCategory");
    const restaurantId = q.get("RestaurantId");

    const list = apiDonations
      .filter(
        (d) =>
          (!status || same(d.status, status)) &&
          (!category || same(d.foodCategory, category)) &&
          (!restaurantId || d.restaurantId === Number(restaurantId))
      )
      .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));

    return HttpResponse.json(paged(list, Number(q.get("Page") ?? 1), Number(q.get("PageSize") ?? 20)));
  }),

  http.get(`${API}/donations/stats/:restaurantId`, async ({ params }) => {
    await delay(300);
    const mine = apiDonations.filter((d) => d.restaurantId === Number(params.restaurantId));
    const count = (...statuses) => mine.filter((d) => statuses.some((s) => same(d.status, s))).length;
    return HttpResponse.json({
      restaurantId: Number(params.restaurantId),
      totalDonations: mine.length,
      totalMealsDonated: mine
        .filter((d) => !same(d.status, "Cancelled") && !same(d.status, "Expired"))
        .reduce((sum, d) => sum + d.quantity, 0),
      activeDonations: count("Available", "Requested", "Accepted"),
      deliveredDonations: count("Delivered"),
      cancelledOrExpired: count("Cancelled", "Expired"),
    });
  }),

  http.get(`${API}/donations/:id/recommended-charities`, async () => {
    await delay(800);
    
    const distance = [2.4, 3.8, 5.1, 7.6];
    const score = [0.94, 0.89, 0.83, 0.76];
    return HttpResponse.json(
      apiCharities.map((c, i) => ({
        id: c.id, name: c.name, city: c.city,
        distanceKm: distance[i] ?? 10, matchScore: score[i] ?? 0.5,
      }))
    );
  }),

  http.get(`${API}/donations/:id`, async ({ params }) => {
    await delay(300);
    const d = apiDonations.find((x) => x.id === Number(params.id));
    return d
      ? HttpResponse.json(d)
      : HttpResponse.json({ message: "Donation not found" }, { status: 404 });
  }),

  http.post(`${API}/donations`, async ({ request }) => {
    const body = await request.json();
    await delay(700);
    const donation = {
      id: Date.now(),
      restaurantId: 1,
      restaurantName: "Green Fork Restaurant",
      city: "Cairo",
      latitude: 30.0626,
      longitude: 31.2197,
      foodCategory: body.foodCategory,
      quantity: body.quantity,
      shelfLifeHours: body.shelfLifeHours,
      expiryTime: new Date(Date.now() + body.shelfLifeHours * 3600 * 1000).toISOString(),
      status: "Available",
      createdAt: new Date().toISOString(),
    };
    apiDonations.unshift(donation);
    return HttpResponse.json(donation);
  }),

  http.put(`${API}/donations/:id/offer`, async ({ params, request }) => {
    const { charityId } = await request.json();
    await delay(600);
    const donation = apiDonations.find((d) => d.id === Number(params.id));
    const charity = apiCharities.find((c) => c.id === Number(charityId));
    if (!donation || !charity) {
      return HttpResponse.json({ message: "Donation or charity not found" }, { status: 404 });
    }
    if (!same(donation.status, "Available")) {
      return HttpResponse.json({ message: "Only available donations can be offered" }, { status: 409 });
    }
    if (apiRequests.some((r) => r.donationId === donation.id && r.charityId === charity.id)) {
      return HttpResponse.json({ message: "This charity already responded to this donation" }, { status: 409 });
    }
    donation.status = "Requested";
    apiRequests.unshift(makeRequest(donation, charity, "Pending"));
    return HttpResponse.json({ message: "Donation offered" });
  }),

  http.get(`${API}/requests`, async ({ request }) => {
    await delay(300);
    const q = new URL(request.url).searchParams;
    const num = (k) => (q.get(k) ? Number(q.get(k)) : null);
    const list = apiRequests
      .filter(
        (r) =>
          (num("RestaurantId") == null || r.restaurantId === num("RestaurantId")) &&
          (num("CharityId") == null || r.charityId === num("CharityId")) &&
          (num("DonationId") == null || r.donationId === num("DonationId")) &&
          (!q.get("Status") || same(r.status, q.get("Status")))
      )
      .map(withDonationStatus);
    return HttpResponse.json(paged(list, Number(q.get("Page") ?? 1), Number(q.get("PageSize") ?? 20)));
  }),
    http.get(`${API}/predictions/restaurant/:restaurantId`, async () => {
    await delay(500);
    return HttpResponse.json(predictionHistory);
  }),

  http.post(`${API}/predictions`, async ({ request }) => {
    const body = await request.json();
    await delay(900);
    const base = body.quantityProduced * 0.18;
    const heat = Math.max(0, (body.temperature - 20) * 0.4);
    const life = Math.max(0, (12 - body.shelfLifeHours) * 0.5);
    const result = {
      id: Date.now(),
      restaurantId: body.restaurantId,
      ...body,
      predictedSurplus: Math.round(base + heat + life),
      createdAt: new Date().toISOString(),
    };
    predictionHistory.push(result);
    return HttpResponse.json(result);
  }),
];

/* ---------------- Charity: requests & deliveries ---------------- */

//mock-jwt-<userId>
const currentUser = (request) => {
  const id = Number(String(request.headers.get("Authorization") ?? "").replace("Bearer mock-jwt-", ""));
  return [...demoUsers, ...registered].find((u) => u.id === id) ?? null;
};

const currentCharity = (request) => {
  const u = currentUser(request);
  if (!u) return apiCharities[0];
  return (
    apiCharities.find((c) => c.id === u.profile?.id) ?? {
      id: u.profile?.id ?? u.id,
      name: u.name,
      address: u.profile?.address ?? null,
      latitude: u.profile?.latitude ?? null,
      longitude: u.profile?.longitude ?? null,
    }
  );
};


const acceptRequest = (req, donation, charity) => {
  req.status = "Accepted";
  donation.status = "Accepted";
  apiRequests
    .filter((r) => r.donationId === donation.id && r.id !== req.id && same(r.status, "Pending"))
    .forEach((r) => (r.status = "Rejected"));
  const delivery = makeDelivery(donation, charity, "Assigned", Date.now() + 1, req.id);
  apiDeliveries.unshift(delivery);
  req.deliveryId = delivery.id;
};


const closeRequest = (req, donation, status) => {
  req.status = status;
  const stillPending = apiRequests.some(
    (r) => r.donationId === donation.id && r.id !== req.id && same(r.status, "Pending")
  );
  if (!stillPending && same(donation.status, "Requested")) donation.status = "Available";
};

const isExpired = (d) => new Date(d.expiryTime) < new Date();

export const charityHandlers = [
 
  http.post(`${API}/requests`, async ({ request }) => {
    const { donationId } = await request.json();
    await delay(600);
    const charity = currentCharity(request);
    const donation = apiDonations.find((d) => d.id === Number(donationId));
    if (!donation) return HttpResponse.json({ message: "Donation not found" }, { status: 404 });
    if (!same(donation.status, "Available") || isExpired(donation)) {
      return HttpResponse.json({ message: "This donation is no longer available" }, { status: 409 });
    }
    if (apiRequests.some((r) => r.donationId === donation.id && r.charityId === charity.id)) {
      return HttpResponse.json({ message: "You already responded to this donation" }, { status: 409 });
    }
    const req = makeRequest(donation, charity, "Pending", Date.now());
    apiRequests.unshift(req);
    acceptRequest(req, donation, charity);
    return HttpResponse.json(req);
  }),

  http.put(`${API}/requests/:id/approve`, async ({ params, request }) => {
    await delay(600);
    const req = apiRequests.find((r) => r.id === Number(params.id));
    if (!req) return HttpResponse.json({ message: "Request not found" }, { status: 404 });
    const donation = apiDonations.find((d) => d.id === req.donationId);
    if (!same(req.status, "Pending") || !donation || isExpired(donation)) {
      return HttpResponse.json({ message: "This offer is no longer available" }, { status: 409 });
    }
    acceptRequest(req, donation, currentCharity(request));
    return HttpResponse.json({ message: "Request approved" });
  }),

  http.put(`${API}/requests/:id/decline`, async ({ params }) => {
    await delay(500);
    const req = apiRequests.find((r) => r.id === Number(params.id));
    if (!req) return HttpResponse.json({ message: "Request not found" }, { status: 404 });
    if (!same(req.status, "Pending")) {
      return HttpResponse.json({ message: "Only pending requests can be declined" }, { status: 409 });
    }
    closeRequest(req, apiDonations.find((d) => d.id === req.donationId), "Rejected");
    return HttpResponse.json({ message: "Request declined" });
  }),

  http.put(`${API}/requests/:id/cancel`, async ({ params }) => {
    await delay(500);
    const req = apiRequests.find((r) => r.id === Number(params.id));
    if (!req) return HttpResponse.json({ message: "Request not found" }, { status: 404 });
    if (!same(req.status, "Pending")) {
      return HttpResponse.json({ message: "Only pending requests can be cancelled" }, { status: 409 });
    }
    closeRequest(req, apiDonations.find((d) => d.id === req.donationId), "Cancelled");
    return HttpResponse.json({ message: "Request cancelled" });
  }),

  http.get(`${API}/deliveries`, async ({ request }) => {
    await delay(300);
    const q = new URL(request.url).searchParams;
    const num = (k) => (q.get(k) ? Number(q.get(k)) : null);
    const list = apiDeliveries.filter(
      (d) =>
        (!q.get("Status") || same(d.status, q.get("Status"))) &&
        (num("VolunteerId") == null || d.volunteerId === num("VolunteerId")) &&
        (num("CharityId") == null || d.charityId === num("CharityId")) &&
        (num("RestaurantId") == null || d.restaurantId === num("RestaurantId"))
    );
    return HttpResponse.json(paged(list, Number(q.get("Page") ?? 1), Number(q.get("PageSize") ?? 20)));
  }),
];


/* ---------------- Volunteer: deliveries ---------------- */

const makePath = (from, to, bend, steps = 8) =>
  Array.from({ length: steps + 1 }, (_, i) => {
    const t = i / steps;
    const curve = Math.sin(Math.PI * t) * bend;
    return {
      lat: from.lat + (to.lat - from.lat) * t + curve,
      lng: from.lng + (to.lng - from.lng) * t - curve * 0.5,
    };
  });

//
const buildRoutes = (d) => {
  const from = { lat: d.restaurantLatitude, lng: d.restaurantLongitude };
  const to = { lat: d.charityLatitude, lng: d.charityLongitude };
  const km = +(Math.hypot((to.lat - from.lat) * 111, (to.lng - from.lng) * 96) * 1.3).toFixed(1);
  return [
    { algorithm: "astar", distanceKm: km, nodesExplored: 120, path: makePath(from, to, 0.002) },
    { algorithm: "ucs", distanceKm: km, nodesExplored: 540, path: makePath(from, to, 0.002) },
    { algorithm: "bfs", distanceKm: +(km * 1.18).toFixed(1), nodesExplored: 910, path: makePath(from, to, -0.006) },
  ];
};

const myVolunteerId = (request) => {
  const u = currentUser(request);
  return u?.profile?.id ?? u?.id ?? null;
};

export const volunteerHandlers = [
  // /deliveries/:id
  http.get(`${API}/deliveries/available`, async () => {
    await delay(400);
    return HttpResponse.json(apiDeliveries.filter((d) => same(d.status, "Assigned") && !d.volunteerId));
  }),

  http.get(`${API}/deliveries/:id/route`, async ({ params }) => {
    await delay(900);
    const d = apiDeliveries.find((x) => x.id === Number(params.id));
    return d
      ? HttpResponse.json(buildRoutes(d))
      : HttpResponse.json({ message: "Delivery not found" }, { status: 404 });
  }),

  http.get(`${API}/deliveries/:id`, async ({ params }) => {
    await delay(300);
    const d = apiDeliveries.find((x) => x.id === Number(params.id));
    return d
      ? HttpResponse.json(d)
      : HttpResponse.json({ message: "Delivery not found" }, { status: 404 });
  }),

  http.put(`${API}/deliveries/:id/claim`, async ({ params, request }) => {
    await delay(600);
    const d = apiDeliveries.find((x) => x.id === Number(params.id));
    if (!d) return HttpResponse.json({ message: "Delivery not found" }, { status: 404 });
    if (!same(d.status, "Assigned") || d.volunteerId) {
      return HttpResponse.json({ message: "This delivery was already taken" }, { status: 409 });
    }
    d.volunteerId = myVolunteerId(request);
    d.volunteerName = currentUser(request)?.name ?? "Volunteer";
    d.status = "Claimed";
    return HttpResponse.json({ message: "Delivery claimed" });
  }),

  http.put(`${API}/deliveries/:id/status`, async ({ params, request }) => {
    const { status } = await request.json();
    await delay(500);
    const d = apiDeliveries.find((x) => x.id === Number(params.id));
    if (!d) return HttpResponse.json({ message: "Delivery not found" }, { status: 404 });
    if (d.volunteerId !== myVolunteerId(request)) {
      return HttpResponse.json({ message: "This delivery belongs to another volunteer" }, { status: 403 });
    }
    const next = { Claimed: "PickedUp", PickedUp: "Delivered" };
    if (next[d.status] !== status) {
      return HttpResponse.json({ message: "Invalid status change" }, { status: 409 });
    }
    d.status = status;
    if (status === "PickedUp") d.pickupTime = new Date().toISOString();
    if (status === "Delivered") {
      d.deliveryTime = new Date().toISOString();
      const donation = apiDonations.find((x) => x.id === d.donationId);
      if (donation) donation.status = "Delivered";
    }
    return HttpResponse.json({ message: "Status updated" });
  }),
];

/* ---------------- Account: profile, users, notifications ---------------- */

const hoursAgo = (h) => new Date(Date.now() - h * 3600 * 1000).toISOString();

const notifications = [
  { id: 1, title: "Donation accepted", message: "Egyptian Food Bank accepted your Bakery donation.", isRead: false, createdAt: hoursAgo(0.5) },
  { id: 2, title: "New delivery available", message: "A new delivery is waiting for a volunteer.", isRead: false, createdAt: hoursAgo(2) },
  { id: 3, title: "Welcome to FoodShare", message: "Thanks for joining the fight against food waste.", isRead: true, createdAt: hoursAgo(30) },
];

const unauthorized = () => HttpResponse.json({ message: "Unauthorized" }, { status: 401 });

export const accountHandlers = [
  http.get(`${API}/users/profile`, async ({ request }) => {
    await delay(300);
    const user = currentUser(request);
    return user ? HttpResponse.json(user) : unauthorized();
  }),

  http.put(`${API}/users/profile`, async ({ request }) => {
    const { name, phone, ...rest } = await request.json();
    await delay(500);
    const user = currentUser(request);
    if (!user) return unauthorized();
    user.name = name;
    user.phone = phone;
    if (user.profile) Object.assign(user.profile, rest);
    return HttpResponse.json(user);
  }),

  http.put(`${API}/users/change-password`, async ({ request }) => {
    const { currentPassword } = await request.json();
    await delay(500);
    if (currentPassword === "wrong") {
      return HttpResponse.json({ message: "Current password is incorrect." }, { status: 400 });
    }
    return HttpResponse.json({ message: "Password changed" });
  }),

  http.put(`${API}/users/location`, async ({ request }) => {
    const { latitude, longitude } = await request.json();
    await delay(400);
    const user = currentUser(request);
    if (!user?.profile) return unauthorized();
    user.profile.latitude = latitude;
    user.profile.longitude = longitude;
    return HttpResponse.json(user);
  }),

  http.get(`${API}/users`, async ({ request }) => {
    await delay(400);
    const q = new URL(request.url).searchParams;
    const role = q.get("role");
    const list = [...demoUsers, ...registered].filter((u) => !role || same(u.role, role));
    return HttpResponse.json(paged(list, Number(q.get("page") ?? 1), Number(q.get("pageSize") ?? 10)));
  }),

  http.post(`${API}/users/:id/reset-token`, async () => {
    await delay(500);
    //Reset Password
    return HttpResponse.json({
      token: "demo-token",
      expiresAt: new Date(Date.now() + 30 * 60 * 1000).toISOString(),
    });
  }),

  http.get(`${API}/notifications/unread-count`, async () => {
    return HttpResponse.json(notifications.filter((n) => !n.isRead).length);
  }),

  http.get(`${API}/notifications`, async ({ request }) => {
    await delay(300);
    const unreadOnly = new URL(request.url).searchParams.get("unreadOnly") === "true";
    return HttpResponse.json(notifications.filter((n) => !unreadOnly || !n.isRead));
  }),

  http.put(`${API}/notifications/read-all`, async () => {
    notifications.forEach((n) => (n.isRead = true));
    return HttpResponse.json({ message: "All read" });
  }),

  http.put(`${API}/notifications/:id/read`, async ({ params }) => {
    const n = notifications.find((x) => x.id === Number(params.id));
    if (n) n.isRead = true;
    return HttpResponse.json({ message: "Read" });
  }),
];