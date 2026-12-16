import 'package:flutter/material.dart';

/// Represents one physical hydroponic growth container / NFT channel holding a planted batch.
class GrowthContainerBatch {
  final String id;
  final String batchName;
  final String channelLabel;
  final String cropId;
  final int currentDay;
  final int plantCount;

  const GrowthContainerBatch({
    required this.id,
    required this.batchName,
    required this.channelLabel,
    required this.cropId,
    required this.currentDay,
    required this.plantCount,
  });

  GrowthContainerBatch copyWith({
    String? batchName,
    String? channelLabel,
    String? cropId,
    int? currentDay,
    int? plantCount,
  }) {
    return GrowthContainerBatch(
      id: id,
      batchName: batchName ?? this.batchName,
      channelLabel: channelLabel ?? this.channelLabel,
      cropId: cropId ?? this.cropId,
      currentDay: currentDay ?? this.currentDay,
      plantCount: plantCount ?? this.plantCount,
    );
  }
}

/// Biological stage metadata for the Home Plant Progression Map.
class BiologicalStage {
  final int index;
  final String title;
  final String dayRangeLabel;
  final int startDay;
  final int endDay;
  final String targetSummary;
  final String careTip;

  const BiologicalStage({
    required this.index,
    required this.title,
    required this.dayRangeLabel,
    required this.startDay,
    required this.endDay,
    required this.targetSummary,
    required this.careTip,
  });
}

/// Complete preset profile for one of the 7 supported leafy greens.
class LeafyCropProfile {
  final String id;
  final String commonName;
  final String botanicalName;
  final String summary;
  final double phMin;
  final double phMax;
  final double ecMin;
  final double ecMax;
  final double waterTempMin;
  final double waterTempMax;
  final double airTempMin;
  final double airTempMax;
  final double humidityMin;
  final double humidityMax;
  final int cycleDays;
  final double baseTempC;
  final double targetGdd;
  final double targetHarvestGrams;
  final double lightHoursPerDay;
  final IconData icon;
  final List<BiologicalStage> stages;

  const LeafyCropProfile({
    required this.id,
    required this.commonName,
    required this.botanicalName,
    required this.summary,
    required this.phMin,
    required this.phMax,
    required this.ecMin,
    required this.ecMax,
    required this.waterTempMin,
    required this.waterTempMax,
    required this.airTempMin,
    required this.airTempMax,
    required this.humidityMin,
    required this.humidityMax,
    required this.cycleDays,
    required this.baseTempC,
    required this.targetGdd,
    required this.targetHarvestGrams,
    required this.lightHoursPerDay,
    required this.icon,
    required this.stages,
  });

  String get phRangeLabel => '${phMin.toStringAsFixed(1)} – ${phMax.toStringAsFixed(1)}';
  String get ecRangeLabel => '${ecMin.toStringAsFixed(1)} – ${ecMax.toStringAsFixed(1)} mS/cm';
  String get waterTempRangeLabel => '${waterTempMin.toStringAsFixed(0)} – ${waterTempMax.toStringAsFixed(0)} °C';
  String get airTempRangeLabel => '${airTempMin.toStringAsFixed(0)} – ${airTempMax.toStringAsFixed(0)} °C';

  factory LeafyCropProfile.fromJson(Map<String, dynamic> json) {
    final stagesRaw = (json['stages'] as List<dynamic>? ?? []);
    return LeafyCropProfile(
      id: json['id'] as String? ?? 'bok_choy',
      commonName: json['common_name'] as String? ?? 'Bok Choy',
      botanicalName: json['botanical_name'] as String? ?? 'Brassica rapa',
      summary: json['summary'] as String? ?? '',
      phMin: (json['ph_min'] as num?)?.toDouble() ?? 6.0,
      phMax: (json['ph_max'] as num?)?.toDouble() ?? 6.5,
      ecMin: (json['ec_min'] as num?)?.toDouble() ?? 1.5,
      ecMax: (json['ec_max'] as num?)?.toDouble() ?? 2.0,
      waterTempMin: (json['water_temp_min'] as num?)?.toDouble() ?? 18.0,
      waterTempMax: (json['water_temp_max'] as num?)?.toDouble() ?? 22.0,
      airTempMin: (json['air_temp_min'] as num?)?.toDouble() ?? 18.0,
      airTempMax: (json['air_temp_max'] as num?)?.toDouble() ?? 24.0,
      humidityMin: (json['humidity_min'] as num?)?.toDouble() ?? 55.0,
      humidityMax: (json['humidity_max'] as num?)?.toDouble() ?? 70.0,
      cycleDays: (json['cycle_days'] as num?)?.toInt() ?? 30,
      baseTempC: (json['base_temp_c'] as num?)?.toDouble() ?? 7.0,
      targetGdd: (json['target_gdd'] as num?)?.toDouble() ?? 420.0,
      targetHarvestGrams: (json['target_harvest_grams'] as num?)?.toDouble() ?? 220.0,
      lightHoursPerDay: (json['light_hours_per_day'] as num?)?.toDouble() ?? 14.0,
      icon: Icons.eco_rounded,
      stages: stagesRaw
          .asMap()
          .entries
          .map((e) => BiologicalStage(
                index: e.key + 1,
                title: (e.value['title'] as String?) ?? 'Stage ${e.key + 1}',
                dayRangeLabel: (e.value['day_range'] as String?) ?? '',
                startDay: (e.value['start_day'] as num?)?.toInt() ?? 1,
                endDay: (e.value['end_day'] as num?)?.toInt() ?? 7,
                targetSummary: (e.value['target_summary'] as String?) ?? '',
                careTip: (e.value['care_tip'] as String?) ?? '',
              ))
          .toList(),
    );
  }
}

/// One day on the GDD biomass forecast curve.
class ForecastCurvePoint {
  final int day;
  final double predictedGrams;
  final double cumulativeGdd;

  const ForecastCurvePoint({
    required this.day,
    required this.predictedGrams,
    required this.cumulativeGdd,
  });
}

/// Harvest forecast snapshot for the selected crop.
class CropHarvestForecast {
  final String cropId;
  final int currentDay;
  final double currentPredictedGrams;
  final double targetHarvestGrams;
  final double currentGdd;
  final double targetGdd;
  final DateTime estimatedHarvestDate;
  final List<ForecastCurvePoint> curve;

  const CropHarvestForecast({
    required this.cropId,
    required this.currentDay,
    required this.currentPredictedGrams,
    required this.targetHarvestGrams,
    required this.currentGdd,
    required this.targetGdd,
    required this.estimatedHarvestDate,
    required this.curve,
  });

  double get gddProgress => (currentGdd / targetGdd).clamp(0.0, 1.0);
  int get daysRemaining => (curve.length - currentDay).clamp(0, 60);
}
