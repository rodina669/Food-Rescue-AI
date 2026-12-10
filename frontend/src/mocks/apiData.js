const hoursFromNow = (h) => new Date(Date.now() + h * 3600 * 1000).toISOString();

export const apiCharities = [
  { id: 1, name: "Egyptian Food Bank", city: "Cairo", address: "25 Tahrir St, Downtown", latitude: 30.0444, longitude: 31.2357, capacity: 500, currentDemand: 120 },
  { id: 2, name: "Resala Charity", city: "Cairo", address: "40 Abbas El Akkad, Nasr City", latitude: 30.0561, longitude: 31.3301, capacity: 300, currentDemand: 90 },
  { id: 3, name: "Orman Association", city: "Giza", address: "7 Gamaa St, Giza", latitude: 30.0131, longitude: 31.2089, capacity: 250, currentDemand: 60 },
  { id: 4, name: "Hope Kitchen", city: "Cairo", address: "9 Road 9, Maadi", latitude: 29.9602, longitude: 31.2569, capacity: 150, currentDemand: 40 },
];

const restaurant = {
  restaurantId: 1,
  restaurantName: "Green Fork Restaurant",
  city: "Cairo",
  latitude: 30.0626,
  longitude: 31.2197,
};

// DonationDto
export const apiDonations = [
  { id: 101, ...restaurant, foodCategory: "Cooked Meals", quantity: 40, shelfLifeHours: 6, expiryTime: hoursFromNow(6), status: "Available", createdAt: hoursFromNow(-1) },
  { id: 102, ...restaurant, foodCategory: "Bakery", quantity: 60, shelfLifeHours: 12, expiryTime: hoursFromNow(10), status: "Accepted", createdAt: hoursFromNow(-3) },
  { id: 103, ...restaurant, foodCategory: "Cooked Meals", quantity: 25, shelfLifeHours: 8, expiryTime: hoursFromNow(4), status: "Requested", createdAt: hoursFromNow(-5) },
  { id: 104, ...restaurant, foodCategory: "Fresh", quantity: 20, shelfLifeHours: 10, expiryTime: hoursFromNow(-24), status: "Delivered", createdAt: hoursFromNow(-30) },
  { id: 105, ...restaurant, foodCategory: "Cooked Meals", quantity: 50, shelfLifeHours: 6, expiryTime: hoursFromNow(-40), status: "Cancelled", createdAt: hoursFromNow(-46) },
];

// RequestDto
export const makeRequest = (donation, charity, status, id = Date.now()) => ({
  id,
  donationId: donation.id,
  restaurantId: donation.restaurantId,
  restaurantName: donation.restaurantName,
  charityId: charity.id,
  charityName: charity.name,
  foodCategory: donation.foodCategory,
  quantity: donation.quantity,
  donationStatus: donation.status,
  status,
  requestedAt: new Date().toISOString(),
  deliveryId: null,
  expiryTime: donation.expiryTime,
  restaurantCity: donation.city,
  restaurantLatitude: donation.latitude,
  restaurantLongitude: donation.longitude,
});

// DeliveryDto
export const makeDelivery = (donation, charity, status = "Assigned", id = Date.now(), requestId = null) => ({
  id,
  donationRequestId: requestId,
  donationId: donation.id,
  status,
  volunteerId: null,
  volunteerName: null,
  pickupTime: null,
  deliveryTime: null,
  foodCategory: donation.foodCategory,
  quantity: donation.quantity,
  restaurantId: donation.restaurantId,
  restaurantName: donation.restaurantName,
  restaurantAddress: "12 Nile St, Zamalek",
  restaurantLatitude: donation.latitude,
  restaurantLongitude: donation.longitude,
  charityId: charity.id,
  charityName: charity.name,
  charityAddress: charity.address,
  charityLatitude: charity.latitude,
  charityLongitude: charity.longitude,
});

// (Egyptian Food Bank =  charity@demo.com)
export const apiRequests = [
  makeRequest(apiDonations[1], apiCharities[0], "Accepted", 1), // تبرع 102 قيد التوصيل
  makeRequest(apiDonations[2], apiCharities[0], "Pending", 2),  // تبرع 103 مقترح عليها
  makeRequest(apiDonations[3], apiCharities[0], "Accepted", 3), // تبرع 104 اتسلّم
];

export const apiDeliveries = [
  makeDelivery(apiDonations[1], apiCharities[0], "Assigned", 1, 1),
  makeDelivery(apiDonations[3], apiCharities[0], "Delivered", 2, 3),
];
apiRequests[0].deliveryId = 1;
apiRequests[2].deliveryId = 2;