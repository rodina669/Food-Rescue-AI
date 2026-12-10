from typing import List, Optional, Dict
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field
from scoring import recommend

app = FastAPI(title="Food Rescue Donation Recommendation API", version="1.1.0")

class DonationIn(BaseModel):
    lat: float
    lng: float
    meals: int = Field(gt=0)
    time_left_min: float = Field(gt=0)
    food_category: Optional[str] = None

class CharityIn(BaseModel):
    charity_id: int
    name: str
    lat: float
    lng: float
    demand: int = Field(ge=0)
    capacity: int = Field(ge=0)
    accepted_categories: Optional[List[str]] = None

class RecommendRequest(BaseModel):
    donation: DonationIn
    charities: List[CharityIn]
    top_n: int = Field(default=3, ge=1, le=20)
    weights: Optional[Dict[str, float]] = None

@app.get("/health")
def health():
    return {"status": "ok", "service": "recommendation"}

@app.post("/api/recommend")
def recommend_endpoint(req: RecommendRequest):
    try:
        donation = req.donation.model_dump() if hasattr(req.donation, "model_dump") else req.donation.dict()
        charities = [c.model_dump() if hasattr(c, "model_dump") else c.dict() for c in req.charities]
        ranked, excluded = recommend(donation, charities, weights=req.weights, top_n=req.top_n)
        return {"recommendations": ranked, "excluded": excluded,
                "metadata": {"weights": req.weights or {"distance": .30, "demand": .30, "capacity": .20, "time": .20},
                             "travel_time": "estimated at 30 km/h; replace with route ETA when available",
                             "food_type_matching": "applied only when accepted_categories is supplied"}}
    except ValueError as exc:
        raise HTTPException(status_code=422, detail=str(exc))
