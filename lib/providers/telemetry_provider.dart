import 'package:flutter/material.dart';
import '../models/crop_profile.dart';
import '../models/telemetry_models.dart';
import '../services/api_client.dart';

/// Real-hardware telemetry provider.
/// Displays 0 / Not Connected whenever no live backend or hardware sensor feed is connected.
class TelemetryProvider extends ChangeNotifier {
  final HydroSageApiClient _apiClient;

  TankTelemetrySnapshot _snapshot = const TankTelemetrySnapshot.disconnected();
  bool _isLoading = false;

  TelemetryProvider({HydroSageApiClient? apiClient})
      : _apiClient = apiClient ?? HydroSageApiClient();

  TankTelemetrySnapshot get snapshot => _snapshot;
  bool get isLoading => _isLoading;
  bool get isBackendLive => _snapshot.isConnected;

  Future<void> refreshTelemetry() async {
    _isLoading = true;
    notifyListeners();

    final remote = await _apiClient.fetchLatestTelemetry();
    if (remote != null && (remote['is_connected'] as bool? ?? false)) {
      _snapshot = TankTelemetrySnapshot.fromJson(remote);
    } else {
      _snapshot = const TankTelemetrySnapshot.disconnected();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Apply small immediate tank feedback only when live hardware telemetry is connected.
  void applySimulatedDoseEffect(String pumpApiKey, double volumeMl) {
    if (!_snapshot.isConnected) return;
    double newPh = _snapshot.ph;
    double newEc = _snapshot.ec;
    if (pumpApiKey == 'ph_up') {
      newPh = (_snapshot.ph + (volumeMl * 0.04)).clamp(4.5, 8.0);
    } else if (pumpApiKey == 'ph_down') {
      newPh = (_snapshot.ph - (volumeMl * 0.04)).clamp(4.5, 8.0);
    } else {
      newEc = (_snapshot.ec + (volumeMl * 0.015)).clamp(0.4, 3.2);
    }

    _snapshot = TankTelemetrySnapshot(
      isConnected: true,
      ph: double.parse(newPh.toStringAsFixed(2)),
      ec: double.parse(newEc.toStringAsFixed(2)),
      waterTempC: _snapshot.waterTempC,
      airTempC: _snapshot.airTempC,
      humidityPct: _snapshot.humidityPct,
      reservoirLevelPct: _snapshot.reservoirLevelPct,
      timestamp: DateTime.now(),
      history24h: _snapshot.history24h,
    );
    notifyListeners();
  }

  SensorHealthStatus evaluateRange(double value, double min, double max, {double softMargin = 0.25}) {
    if (!_snapshot.isConnected) {
      return SensorHealthStatus.notConnected;
    }
    if (value >= min && value <= max) {
      return SensorHealthStatus.optimal;
    }
    if (value >= (min - softMargin) && value <= (max + softMargin)) {
      return SensorHealthStatus.slightlyHigh;
    }
    return SensorHealthStatus.needsAttention;
  }

  SensorHealthStatus evaluateReservoir(double levelPct) {
    if (!_snapshot.isConnected) {
      return SensorHealthStatus.notConnected;
    }
    if (levelPct >= 50.0) return SensorHealthStatus.optimal;
    if (levelPct >= 25.0) return SensorHealthStatus.slightlyHigh;
    return SensorHealthStatus.needsAttention;
  }

  /// Overall tank summary label shown on the Home Progression screen.
  String overallTankStatusLabel(LeafyCropProfile activeCrop) {
    if (!_snapshot.isConnected) {
      return 'Sensors Not Connected';
    }
    final phStatus = evaluateRange(_snapshot.ph, activeCrop.phMin, activeCrop.phMax);
    final ecStatus = evaluateRange(_snapshot.ec, activeCrop.ecMin, activeCrop.ecMax);
    final tempStatus = evaluateRange(
      _snapshot.waterTempC,
      activeCrop.waterTempMin,
      activeCrop.waterTempMax,
      softMargin: 2.0,
    );
    final waterStatus = evaluateReservoir(_snapshot.reservoirLevelPct);

    final statuses = [phStatus, ecStatus, tempStatus, waterStatus];
    if (statuses.contains(SensorHealthStatus.needsAttention)) {
      return 'Tank Needs Attention';
    }
    if (statuses.contains(SensorHealthStatus.slightlyHigh)) {
      return 'Minor Tuning Suggested';
    }
    return 'All Systems Optimal';
  }
}
