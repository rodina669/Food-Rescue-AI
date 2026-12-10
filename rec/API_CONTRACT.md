# Smart Donation Matching API — Person 3

Run from this folder: `uvicorn api:app --reload --port 8001`

## Endpoints
- `GET /health`
- `POST /api/recommend`

## Request example
```json
{
  "donation": {"lat": 30.04, "lng": 31.24, "meals": 50, "time_left_min": 360, "food_category": "Cooked Meals"},
  "charities": [
    {"charity_id": 2, "name": "Resala Cairo Branch", "lat": 30.052, "lng": 31.25, "demand": 90, "capacity": 120}
  ],
  "top_n": 3,
  "weights": null
}
```

## Database mapping
| API field | FoodRescueDB column |
|---|---|
| donation.lat / lng | Restaurants.Latitude / Longitude via Donations.RestaurantId |
| donation.meals | Donations.Quantity |
| donation.food_category | Donations.FoodCategory |
| donation.time_left_min | Remaining minutes until expiry; `ShelfLifeHours * 60` is a fallback |
| charity.charity_id / name | Charities.Id / Name |
| charity.lat / lng | Charities.Latitude / Longitude |
| charity.demand | Charities.CurrentDemand |
| charity.capacity | Charities.Capacity |

## Algorithm
1. Exclude charities with missing coordinates/data, zero demand, insufficient capacity for the full donation, distance over 50 km, or estimated arrival after expiry.
2. Calculate normalised factor scores (0..1): distance (closer is better), demand (need close to donation size is best), capacity (share of the charity's capacity the donation uses), time (spare shelf life after travel).
3. Calculate weighted score: `0.30*Distance + 0.30*Demand + 0.20*Capacity + 0.20*Time`.
4. Return the highest-scoring charities first.

Distance uses Haversine (straight-line distance). Travel time is an estimate using 30 km/h, not a road-route ETA. Replace it with Person 4's route ETA when integrated.

## Known data limitation
The current `FoodRescueDB_Final_Clean.sql` schema does not contain a charity accepted-food-types field. The API supports optional `accepted_categories`, and filters by it only when the backend supplies it. Until the database is extended, food-type compatibility cannot be guaranteed. Do not treat a missing field as proof that every food type is accepted.

## Important
The SQL file is the team's seed/test dataset. `run_on_db.py` produces ranking experiments and compares results with historical accepted charities; that comparison is descriptive, not a model-accuracy metric, because historical decisions are not ground-truth labels for this scoring algorithm.
