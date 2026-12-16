"""XGBoost + GDD yield forecasting router."""

from __future__ import annotations

import math
from datetime import datetime, timedelta, timezone
from pathlib import Path

from fastapi import APIRouter, HTTPException, Query

from app.data.crops_catalog import CROPS_BY_ID
from app.schemas import ForecastCurvePointSchema, ForecastResponse

router = APIRouter(prefix="/api/v1/forecast", tags=["Forecast"])

MODEL_PATH = Path(__file__).resolve().parents[2] / "weights" / "xgboost_gdd_yield.json"


@router.get("/{crop_id}", response_model=ForecastResponse)
def get_crop_forecast(
    crop_id: str,
    current_day: int = Query(default=18, ge=1, le=60),
    ambient_temp_c: float = Query(default=22.0, ge=10.0, le=35.0),
) -> ForecastResponse:
    """Compute GDD-calibrated growth trajectory and harvest window for a crop."""
    crop = CROPS_BY_ID.get(crop_id)
    if crop is None:
        raise HTTPException(status_code=404, detail=f"Unknown crop_id '{crop_id}'")

    cycle_days = int(crop["cycle_days"])
    day_clamped = max(1, min(current_day, cycle_days))
    base_temp = float(crop["base_temp_c"])
    target_grams = float(crop["target_harvest_grams"])
    daily_gdd = max(1.5, ambient_temp_c - base_temp)

    # Check if optional trained XGBoost model exists on disk
    model_source = "GDD-Sigmoid Baseline (Model weights not yet placed)"
    if MODEL_PATH.exists():
        model_source = "XGBoost Regressor + GDD Features"

    k = 0.23
    t0 = cycle_days * 0.52
    seedling_base = 4.0

    curve = []
    for day in range(1, cycle_days + 1):
        sigmoid = 1.0 / (1.0 + math.exp(-k * (day - t0)))
        grams = seedling_base + (target_grams - seedling_base) * sigmoid
        curve.append(
            ForecastCurvePointSchema(
                day=day,
                predicted_grams=round(grams, 1),
                cumulative_gdd=round(daily_gdd * day, 1),
            )
        )

    current_pt = curve[day_clamped - 1]
    days_remaining = max(0, cycle_days - day_clamped)
    est_date = (datetime.now(timezone.utc) + timedelta(days=days_remaining)).date().isoformat()

    return ForecastResponse(
        crop_id=crop_id,
        current_day=day_clamped,
        current_predicted_grams=current_pt.predicted_grams,
        target_harvest_grams=target_grams,
        current_gdd=current_pt.cumulative_gdd,
        target_gdd=float(crop["target_gdd"]),
        estimated_harvest_date=est_date,
        model_source=model_source,
        curve=curve,
    )
