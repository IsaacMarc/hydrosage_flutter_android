"""FastAPI application entrypoint for HydroSage smart NFT hydroponics backend."""

from __future__ import annotations

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.routers import controls, crops, diagnose, forecast, telemetry

app = FastAPI(
    title="HydroSage API",
    description="Smart NFT Hydroponics Telemetry, GDD Yield Forecasting & Advisory Vision Backend",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(telemetry.router)
app.include_router(crops.router)
app.include_router(forecast.router)
app.include_router(controls.router)
app.include_router(diagnose.router)


@app.get("/health")
def health_check() -> dict:
    return {"status": "ok", "service": "hydrosage-backend"}
