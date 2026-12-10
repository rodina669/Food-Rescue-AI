from typing import Optional
import joblib
import pandas as pd
from fastapi import FastAPI
from pydantic import BaseModel, Field

model = joblib.load("surplus_model.joblib")
app = FastAPI(title="Food Surplus Prediction API")


class SurplusRequest(BaseModel):
    quantity_produced: float = Field(..., gt=0, description="Meals prepared")
    source_type: str = Field(..., description="Restaurant | Bakery | Supermarket")
    category: str = Field(..., description="Food category, e.g. Rice Bowl")
    shelf_life_hours: int = Field(..., gt=0)
    temperature: float
    month: int = Field(..., ge=1, le=12)
    checkout_price: float = 300.0
    emailer_for_promotion: int = 0
    homepage_featured: int = 0
    weather: Optional[str] = None


def weather_from_temp(t):
    return "Cool" if t <= 22 else ("Mild" if t <= 33 else "Hot")


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/predict")
def predict(req: SurplusRequest):
    data = req.model_dump() if hasattr(req, "model_dump") else req.dict()
    if not data.get("weather"):
        data["weather"] = weather_from_temp(data["temperature"])
    pred = float(model.predict(pd.DataFrame([data]))[0])
    pred = max(0.0, min(pred, data["quantity_produced"]))
    return {"predicted_surplus": int(round(pred)),
            "surplus_rate": round(pred / data["quantity_produced"], 4)}
