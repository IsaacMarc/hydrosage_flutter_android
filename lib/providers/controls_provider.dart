import 'dart:async';
import 'package:flutter/material.dart';
import '../models/control_models.dart';
import '../services/api_client.dart';
import '../services/mqtt_service.dart';
import 'telemetry_provider.dart';

/// Manages Mamdani Fuzzy-PID Auto Mode, safety interlocks, manual dosing, and LED grow-light schedule.
class ControlsProvider extends ChangeNotifier {
  final HydroSageApiClient _apiClient;
  final MqttTelemetryService _mqttService;

  bool _fuzzyPidAutoEnabled = true;
  bool _ledManualOn = true;
  TimeOfDay _ledOnTime = const TimeOfDay(hour: 6, minute: 0);
  TimeOfDay _ledOffTime = const TimeOfDay(hour: 20, minute: 0);

  // Safety Interlocks
  final double _hourlyVolumeCapMl = 25.0;
  double _dosedLastHourMl = 4.0;
  int _mixingCountdownSec = 0;
  Timer? _mixingTimer;

  final List<DosingLogEntry> _recentLogs = [];

  ControlsProvider({
    HydroSageApiClient? apiClient,
    MqttTelemetryService? mqttService,
  })  : _apiClient = apiClient ?? HydroSageApiClient(),
        _mqttService = mqttService ?? MqttTelemetryService() {
    _recentLogs.add(DosingLogEntry(
      pump: DosingPumpType.nutrientA,
      volumeMl: 2.0,
      timestamp: DateTime.now().subtract(const Duration(minutes: 38)),
      source: 'Fuzzy-PID Auto',
    ));
    _recentLogs.add(DosingLogEntry(
      pump: DosingPumpType.nutrientB,
      volumeMl: 2.0,
      timestamp: DateTime.now().subtract(const Duration(minutes: 37)),
      source: 'Fuzzy-PID Auto',
    ));
  }

  bool get fuzzyPidAutoEnabled => _fuzzyPidAutoEnabled;
  bool get ledManualOn => _ledManualOn;
  TimeOfDay get ledOnTime => _ledOnTime;
  TimeOfDay get ledOffTime => _ledOffTime;
  double get hourlyVolumeCapMl => _hourlyVolumeCapMl;
  double get dosedLastHourMl => _dosedLastHourMl;
  double get remainingHourlyCapMl => (_hourlyVolumeCapMl - _dosedLastHourMl).clamp(0.0, _hourlyVolumeCapMl);
  int get mixingCountdownSec => _mixingCountdownSec;
  bool get isMixingLockActive => _mixingCountdownSec > 0;
  List<DosingLogEntry> get recentLogs => List.unmodifiable(_recentLogs);

  void toggleFuzzyPidAuto(bool enabled) {
    _fuzzyPidAutoEnabled = enabled;
    _mqttService.publishControlCommand(
      'hydrosage/controls/mode',
      '{"fuzzy_pid_auto": $enabled}',
    );
    notifyListeners();
  }

  void toggleLedPower(bool on) {
    _ledManualOn = on;
    _mqttService.publishControlCommand(
      'hydrosage/controls/led',
      '{"led_on": $on}',
    );
    notifyListeners();
  }

  void updateLedSchedule(TimeOfDay onTime, TimeOfDay offTime) {
    _ledOnTime = onTime;
    _ledOffTime = offTime;
    notifyListeners();
  }

  /// Executes a safety-checked manual pump dose (never coupled to camera vision).
  Future<String> triggerManualDose({
    required DosingPumpType pump,
    required double volumeMl,
    required TelemetryProvider telemetryProvider,
  }) async {
    if (telemetryProvider.snapshot.isConnected &&
        telemetryProvider.snapshot.reservoirLevelPct < 20.0) {
      return 'Blocked: Low-water cutoff active (reservoir below 20%). Refill tank first.';
    }
    if (isMixingLockActive) {
      return 'Blocked: Mixing delay active (${_mixingCountdownSec}s remaining) so sensors can stabilize.';
    }
    if (_dosedLastHourMl + volumeMl > _hourlyVolumeCapMl) {
      return 'Blocked: Exceeds ${_hourlyVolumeCapMl.toStringAsFixed(0)} mL hourly safety cap.';
    }

    await _apiClient.triggerManualDose(pumpType: pump.apiKey, volumeMl: volumeMl);
    _mqttService.publishControlCommand(
      'hydrosage/controls/pump',
      '{"pump": "${pump.apiKey}", "volume_ml": $volumeMl}',
    );

    _dosedLastHourMl += volumeMl;
    _recentLogs.insert(
      0,
      DosingLogEntry(
        pump: pump,
        volumeMl: volumeMl,
        timestamp: DateTime.now(),
        source: 'Manual Control',
      ),
    );

    telemetryProvider.applySimulatedDoseEffect(pump.apiKey, volumeMl);
    _startMixingCountdown(30);
    notifyListeners();
    return 'Dispensed ${volumeMl.toStringAsFixed(1)} mL of ${pump.label}. Mixing timer started (30s).';
  }

  void _startMixingCountdown(int seconds) {
    _mixingTimer?.cancel();
    _mixingCountdownSec = seconds;
    _mixingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_mixingCountdownSec <= 1) {
        _mixingCountdownSec = 0;
        timer.cancel();
      } else {
        _mixingCountdownSec -= 1;
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _mixingTimer?.cancel();
    super.dispose();
  }
}
