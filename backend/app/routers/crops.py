"""Crop profiles router serving presets for the 7 supported leafy greens."""

from __future__ import annotations

from fastapi import APIRouter

from app.data.crops_catalog import CROPS_CATALOG
from app.schemas import CropsListResponse

router = APIRouter(prefix="/api/v1/crops", tags=["Crops"])


@router.get("", response_model=CropsListResponse)
def list_crop_profiles() -> CropsListResponse:
    """Return optimal ranges and 4-stage lifecycle schedules for all 7 leafy greens."""
    return CropsListResponse(crops=CROPS_CATALOG)
