"""Manual pump actuation router with explicit safety interlocks.

IMPORTANT: Never import or couple visual diagnostic output into this module.
"""

from __future__ import annotations

from fastapi import APIRouter, HTTPException

from app.schemas import ManualDoseRequest, ManualDoseResponse

router = APIRouter(prefix="/api/v1/controls", tags=["Controls"])

# Simple in-memory Phase 1 interlock tracker
_HOURLY_CAP_ML = 25.0
_dosed_this_hour_ml = 4.0
_RESERVOIR_LEVEL_PCT = 84.0


@router.post("/manual-dose", response_model=ManualDoseResponse)
def trigger_manual_dose(payload: ManualDoseRequest) -> ManualDoseResponse:
    """Validate safety interlocks and dispatch manual peristaltic dosing command."""
    global _dosed_this_hour_ml

    if _RESERVOIR_LEVEL_PCT < 20.0:
        raise HTTPException(
            status_code=409,
            detail="Low-water safety cutoff active: reservoir level is below 20%.",
        )

    if _dosed_this_hour_ml + payload.volume_ml > _HOURLY_CAP_ML:
        raise HTTPException(
            status_code=409,
            detail=f"Hourly dosing cap ({_HOURLY_CAP_ML} mL) would be exceeded.",
        )

    _dosed_this_hour_ml += payload.volume_ml
    remaining = max(0.0, _HOURLY_CAP_ML - _dosed_this_hour_ml)

    return ManualDoseResponse(
        accepted=True,
        pump_type=payload.pump_type,
        dispensed_ml=payload.volume_ml,
        remaining_hourly_cap_ml=round(remaining, 1),
        mixing_delay_seconds=30,
        message=f"Dispensed {payload.volume_ml:.1f} mL via {payload.pump_type}. 30s mixing lock active.",
    )
