from math import radians, sin, cos, asin, sqrt

DEFAULT_WEIGHTS = {"distance": 0.30, "demand": 0.30, "capacity": 0.20, "time": 0.20}
MAX_DISTANCE_KM = 20.0
MAX_RADIUS_KM = 50.0
AVG_SPEED_KMH = 30.0


def haversine_km(lat1, lng1, lat2, lng2):
    lat1, lng1, lat2, lng2 = map(radians, (lat1, lng1, lat2, lng2))
    a = sin((lat2-lat1)/2)**2 + cos(lat1)*cos(lat2)*sin((lng2-lng1)/2)**2
    return 2 * 6371 * asin(sqrt(a))


def distance_score(distance_km):
    return max(0.0, 1.0 - distance_km / MAX_DISTANCE_KM)


def demand_score(demand, meals):
    demand, meals = max(float(demand), 0.0), max(float(meals), 1.0)
    return min(demand, meals) / max(demand, meals)


def capacity_score(capacity, meals):
    return min(max(float(meals), 1.0) / max(float(capacity), 1.0), 1.0)


def time_score(travel_min, time_left_min):
    if time_left_min <= 0:
        return 0.0
    return max(0.0, min(1.0, 1.0 - travel_min / time_left_min))


def _normalise_weights(weights):
    weights = weights or DEFAULT_WEIGHTS
    unknown = set(weights) - set(DEFAULT_WEIGHTS)
    if unknown:
        raise ValueError(f"Unknown weight keys: {sorted(unknown)}")
    cleaned = {k: float(v) for k, v in weights.items()}
    if any(v < 0 for v in cleaned.values()) or sum(cleaned.values()) <= 0:
        raise ValueError("Weights must be non-negative and at least one must be positive")
    total = sum(cleaned.values())
    return {k: v / total for k, v in cleaned.items() if v > 0}


def recommend(donation, charities, weights=None, top_n=3):
    if top_n < 1:
        raise ValueError("top_n must be at least 1")
    w = _normalise_weights(weights)
    meals = int(donation["meals"])
    time_left = float(donation["time_left_min"])
    if meals <= 0 or time_left <= 0:
        raise ValueError("Donation meals and time_left_min must be positive")

    ranked, excluded = [], []
    for c in charities:
        reason = None
        required = ("charity_id", "name", "lat", "lng", "demand", "capacity")
        missing = [key for key in required if c.get(key) is None]
        if missing:
            reason = "missing charity fields: " + ", ".join(missing)
        elif c["capacity"] < meals:
            reason = "insufficient capacity for the full donation"
        elif c["demand"] <= 0:
            reason = "no current demand"
        else:
            accepted = c.get("accepted_categories")
            if accepted and donation.get("food_category") and donation["food_category"] not in accepted:
                reason = "food category not accepted"

        if reason:
            excluded.append({"charity_id": c.get("charity_id"), "name": c.get("name", "Unknown"), "reason": reason})
            continue

        distance = haversine_km(donation["lat"], donation["lng"], c["lat"], c["lng"])
        travel = distance / AVG_SPEED_KMH * 60
        if distance > MAX_RADIUS_KM:
            reason = f"farther than {MAX_RADIUS_KM:.0f} km"
        elif travel >= time_left:
            reason = "not enough shelf life for estimated travel time"
        if reason:
            excluded.append({"charity_id": c["charity_id"], "name": c["name"], "reason": reason})
            continue

        factors = {
            "distance": distance_score(distance),
            "demand": demand_score(c["demand"], meals),
            "capacity": capacity_score(c["capacity"], meals),
            "time": time_score(travel, time_left),
        }
        score = sum(w[key] * factors[key] for key in w)
        ranked.append({"charity_id": int(c["charity_id"]), "name": c["name"],
                       "score": round(score, 4), "distance_km": round(distance, 2),
                       "travel_min_estimated": round(travel, 1),
                       "factors": {k: round(v, 3) for k, v in factors.items()}})

    ranked.sort(key=lambda item: (-item["score"], item["distance_km"]))
    for rank, item in enumerate(ranked, 1):
        item["rank"] = rank
    return ranked[:top_n], excluded
