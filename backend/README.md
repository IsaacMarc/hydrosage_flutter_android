# HydroSage FastAPI Backend

Modular FastAPI service providing:
- `GET /api/v1/telemetry/latest` — NFT hydroponic tank sensor snapshot + 24h series
- `GET /api/v1/crops` — 7 leafy green presets (Lettuce, Bok Choy, Spinach, Kale, Swiss Chard, Arugula, Mustard Greens)
- `GET /api/v1/forecast/{crop_id}` — XGBoost GDD yield forecast & harvest window
- `POST /api/v1/controls/manual-dose` — Safety-interlocked manual dosing endpoint
- `POST /api/v1/diagnose` — 6-stage OpenCV + YOLOv11s-ECA-seg + RBF-SVM advisory scaffold (zero automatic pump actuation)

## Run Locally
```bash
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```
