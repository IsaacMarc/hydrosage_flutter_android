# HydroSage Engineering Guidelines (`AGENTS.md`)

## 1. Repository Structure
- Root Flutter Android App (`lib/`, `android/`, `assets/`, `pubspec.yaml`):
  - `lib/theme/app_theme.dart` & `lib/providers/theme_provider.dart`: Persistent Dark (`#0B160E` / `#132419`) & Light (`#F4FBF6` / `#FFFFFF`) palettes.
  - `lib/providers/`: `ThemeProvider`, `CropProvider`, `TelemetryProvider`, `ControlsProvider`, `DiagnosticsProvider`.
  - `lib/screens/`:
    - `home_progression_screen.dart` — Plant Progression Map (Stages 1–4) + Tank Health Summary CTA.
    - `plant_health_check_screen.dart` — Segmentation-ready visual diagnostic shell (Original / LAB CLAHE / Segmented Diagnosis).
    - `tank_stats_screen.dart` — Live tank metrics + 24h `fl_chart` trends.
    - `system_controls_screen.dart` — Fuzzy-PID Auto Mode, Safety Interlocks, Manual Dosing, LED Schedule.
    - `crop_profiles_screen.dart` — 7 Leafy Greens library & GDD harvest forecast curve.
  - `lib/algorithms/`: Legacy TFLite/OpenCV diagnostic pipeline preserved intact as reference while segmentation weights are trained.
- `backend/`: Python FastAPI service (`uvicorn`):
  - `app/main.py`
  - `app/schemas.py`
  - `app/data/crops_catalog.py`
  - `app/routers/{telemetry,crops,forecast,controls,diagnose}.py`

## 2. Run & Verification Commands
- **Flutter Analysis & Tests (repo root):**
  ```powershell
  flutter pub get
  flutter analyze
  flutter test
  ```
- **Backend Server (`backend/`):**
  ```powershell
  cd backend
  uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
  ```

## 3. UI & Design Rules
- **Font Family:** Enforce **Quicksand** (`GoogleFonts.quicksandTextTheme`) across all headings, labels, and body text in both Dark and Light themes.
- **No Gamification:** Do NOT add streaks, points, gems, XP, leaderboards, or cartoon mascots. Keep copy beginner-friendly, plain-English, and clear.

## 4. Advisory-Only Vision Safety Constraint
- **NEVER couple visual diagnostics to automatic pump actuation.**
- `/api/v1/diagnose` and `PlantHealthCheckScreen` are strictly **Advisory Only** (`advisory_only: true`, `pumps_triggered: false`).
- All physical pump actuations (`pH Up`, `pH Down`, `Nutrient A`, `Nutrient B`) must go through `ControlsProvider` / `/api/v1/controls/manual-dose` or the Fuzzy-PID telemetry loop with explicit safety interlocks (hourly volume caps, mixing delay countdown, low-water cutoff).
