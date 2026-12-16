/// Plain-English status tier for tank sensors.
enum SensorHealthStatus { notConnected, optimal, slightlyHigh, needsAttention }

extension SensorHealthStatusX on SensorHealthStatus {
  String get label {
    switch (this) {
      case SensorHealthStatus.notConnected:
        return 'Not Connected';
      case SensorHealthStatus.optimal:
        return 'Optimal';
      case SensorHealthStatus.slightlyHigh:
        return 'Slightly Off';
      case SensorHealthStatus.needsAttention:
        return 'Needs Attention';
    }
  }
}

/// Live telemetry snapshot for the NFT hydroponics tank and grow tent.
class TankTelemetrySnapshot {
  final bool isConnected;
  final double ph;
  final double ec;
  final double waterTempC;
  final double airTempC;
  final double humidityPct;
  final double reservoirLevelPct;
  final DateTime? timestamp;
  final List<HourlyTelemetryPoint> history24h;

  const TankTelemetrySnapshot({
    required this.isConnected,
    required this.ph,
    required this.ec,
    required this.waterTempC,
    required this.airTempC,
    required this.humidityPct,
    required this.reservoirLevelPct,
    this.timestamp,
    required this.history24h,
  });

  const TankTelemetrySnapshot.disconnected()
      : isConnected = false,
        ph = 0.0,
        ec = 0.0,
        waterTempC = 0.0,
        airTempC = 0.0,
        humidityPct = 0.0,
        reservoirLevelPct = 0.0,
        timestamp = null,
        history24h = const [];

  factory TankTelemetrySnapshot.fromJson(Map<String, dynamic> json) {
    final bool connected = json['is_connected'] as bool? ?? false;
    if (!connected) {
      return const TankTelemetrySnapshot.disconnected();
    }
    final histList = (json['history_24h'] as List<dynamic>? ?? [])
        .map((item) => HourlyTelemetryPoint.fromJson(item as Map<String, dynamic>))
        .toList();
    return TankTelemetrySnapshot(
      isConnected: true,
      ph: (json['ph'] as num?)?.toDouble() ?? 0.0,
      ec: (json['ec'] as num?)?.toDouble() ?? 0.0,
      waterTempC: (json['water_temp_c'] as num?)?.toDouble() ?? 0.0,
      airTempC: (json['air_temp_c'] as num?)?.toDouble() ?? 0.0,
      humidityPct: (json['humidity_pct'] as num?)?.toDouble() ?? 0.0,
      reservoirLevelPct: (json['reservoir_level_pct'] as num?)?.toDouble() ?? 0.0,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String)
          : null,
      history24h: histList,
    );
  }
}

/// Single hourly point for the 24-hour sensor trend chart.
class HourlyTelemetryPoint {
  final int hourOffset;
  final double ph;
  final double ec;
  final double waterTempC;
  final double airTempC;
  final double humidityPct;

  const HourlyTelemetryPoint({
    required this.hourOffset,
    required this.ph,
    required this.ec,
    required this.waterTempC,
    required this.airTempC,
    required this.humidityPct,
  });

  factory HourlyTelemetryPoint.fromJson(Map<String, dynamic> json) {
    return HourlyTelemetryPoint(
      hourOffset: (json['hour_offset'] as num?)?.toInt() ?? 0,
      ph: (json['ph'] as num?)?.toDouble() ?? 0.0,
      ec: (json['ec'] as num?)?.toDouble() ?? 0.0,
      waterTempC: (json['water_temp_c'] as num?)?.toDouble() ?? 0.0,
      airTempC: (json['air_temp_c'] as num?)?.toDouble() ?? 0.0,
      humidityPct: (json['humidity_pct'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
