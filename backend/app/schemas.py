"""Pydantic v2 request and response schemas for HydroSage API v1."""

from __future__ import annotations

from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel, Field


class HourlyTelemetryPointSchema(BaseModel):
    hour_offset: int
    ph: float
    ec: float
    water_temp_c: float
    air_temp_c: float
    humidity_pct: float


class TelemetryLatestResponse(BaseModel):
    is_connected: bool = False
    ph: float = 0.0
    ec: float = 0.0
    water_temp_c: float = 0.0
    air_temp_c: float = 0.0
    humidity_pct: float = 0.0
    reservoir_level_pct: float = 0.0
    timestamp: Optional[datetime] = None
    history_24h: List[HourlyTelemetryPointSchema] = []


class TelemetryIngestRequest(BaseModel):
    ph: float
    ec: float
    water_temp_c: float
    air_temp_c: float
    humidity_pct: float
    reservoir_level_pct: float


class CropStageSchema(BaseModel):
    title: str
    day_range: str
    start_day: int
    end_day: int
    target_summary: str
    care_tip: str


class CropProfileSchema(BaseModel):
    id: str
    common_name: str
    botanical_name: str
    summary: str
    ph_min: float
    ph_max: float
    ec_min: float
    ec_max: float
    water_temp_min: float
    water_temp_max: float
    air_temp_min: float
    air_temp_max: float
    humidity_min: float
    humidity_max: float
    cycle_days: int
    base_temp_c: float
    target_gdd: float
    target_harvest_grams: float
    light_hours_per_day: float
    stages: List[CropStageSchema]


class CropsListResponse(BaseModel):
    crops: List[CropProfileSchema]


class ForecastCurvePointSchema(BaseModel):
    day: int
    predicted_grams: float
    cumulative_gdd: float


class ForecastResponse(BaseModel):
    crop_id: str
    current_day: int
    current_predicted_grams: float
    target_harvest_grams: float
    current_gdd: float
    target_gdd: float
    estimated_harvest_date: str
    model_source: str
    curve: List[ForecastCurvePointSchema]


class ManualDoseRequest(BaseModel):
    pump_type: str = Field(..., pattern="^(ph_up|ph_down|nutrient_a|nutrient_b)$")
    volume_ml: float = Field(..., gt=0.0, le=15.0)


class ManualDoseResponse(BaseModel):
    accepted: bool
    pump_type: str
    dispensed_ml: float
    remaining_hourly_cap_ml: float
    mixing_delay_seconds: int
    message: str


class SegmentationMaskSchema(BaseModel):
    label: str
    is_baseline_leaf: bool
    hex_color: str
    polygon: List[List[float]]


class DiagnoseResponse(BaseModel):
    condition_label: str
    confidence_pct: float
    affected_leaf_area_pct: float
    is_healthy: bool
    advisory_only: bool = True
    pumps_triggered: bool = False
    why_it_happened: str
    how_to_fix: str
    pipeline_note: str
    masks: List[SegmentationMaskSchema]
    laplacian_variance: Optional[float] = None
