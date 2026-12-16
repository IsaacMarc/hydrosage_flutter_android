"""Telemetry router serving live hardware sensor readings (0 / not connected until ingested)."""

from __future__ import annotations

from datetime import datetime, timezone
from typing import List, Optional

from fastapi import APIRouter

from app.schemas import (
    HourlyTelemetryPointSchema,
    TelemetryIngestRequest,
    TelemetryLatestResponse,
)

router = APIRouter(prefix="/api/v1/telemetry", tags=["Telemetry"])

_latest_reading: Optional[TelemetryIngestRequest] = None
_latest_timestamp: Optional[datetime] = None
_history_24h: List[HourlyTelemetryPointSchema] = []


@router.get("/latest", response_model=TelemetryLatestResponse)
def get_latest_telemetry() -> TelemetryLatestResponse:
    """Return real sensor readings when connected, or 0 / is_connected=False otherwise."""
    if _latest_reading is None:
        return TelemetryLatestResponse(is_connected=False)

    return TelemetryLatestResponse(
        is_connected=True,
        ph=_latest_reading.ph,
        ec=_latest_reading.ec,
        water_temp_c=_latest_reading.water_temp_c,
        air_temp_c=_latest_reading.air_temp_c,
        humidity_pct=_latest_reading.humidity_pct,
        reservoir_level_pct=_latest_reading.reservoir_level_pct,
        timestamp=_latest_timestamp,
        history_24h=_history_24h,
    )


@router.post("/ingest", response_model=TelemetryLatestResponse)
def ingest_hardware_telemetry(payload: TelemetryIngestRequest) -> TelemetryLatestResponse:
    """Receive live sensor telemetry from ESP32 / MQTT bridge."""
    global _latest_reading, _latest_timestamp
    _latest_reading = payload
    _latest_timestamp = datetime.now(timezone.utc)
    _history_24h.append(
        HourlyTelemetryPointSchema(
            hour_offset=0,
            ph=payload.ph,
            ec=payload.ec,
            water_temp_c=payload.water_temp_c,
            air_temp_c=payload.air_temp_c,
            humidity_pct=payload.humidity_pct,
        )
    )
    if len(_history_24h) > 24:
        _history_24h.pop(0)
    return get_latest_telemetry()
