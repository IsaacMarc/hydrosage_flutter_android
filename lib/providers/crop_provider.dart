import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/crop_profile.dart';
import '../services/api_client.dart';

/// Holds the 7 preset Leafy Green profiles, planted container batches,
/// active day tracker, and detailed GDD harvest forecast.
class CropProvider extends ChangeNotifier {
  final HydroSageApiClient _apiClient;

  late List<LeafyCropProfile> _crops;
  late List<GrowthContainerBatch> _batches;
  String _activeBatchId = 'batch_1';
  bool _isSyncing = false;

  CropProvider({HydroSageApiClient? apiClient})
      : _apiClient = apiClient ?? HydroSageApiClient() {
    _crops = _defaultSeedCrops();
    _batches = List<GrowthContainerBatch>.from(_defaultBatches());
  }

  List<LeafyCropProfile> get crops => List.unmodifiable(_crops);
  List<GrowthContainerBatch> get batches => List.unmodifiable(_batches);
  bool get isSyncing => _isSyncing;

  GrowthContainerBatch get activeBatch => _batches.firstWhere(
        (b) => b.id == _activeBatchId,
        orElse: () => _batches.first,
      );

  int get currentDay => activeBatch.currentDay;

  LeafyCropProfile get activeCrop => cropById(activeBatch.cropId);

  LeafyCropProfile cropById(String cropId) => _crops.firstWhere(
        (c) => c.id == cropId,
        orElse: () => _crops.first,
      );

  BiologicalStage stageForBatch(GrowthContainerBatch batch) {
    final crop = cropById(batch.cropId);
    for (final stage in crop.stages) {
      if (batch.currentDay >= stage.startDay && batch.currentDay <= stage.endDay) {
        return stage;
      }
    }
    return crop.stages.last;
  }

  /// Identifies the current biological stage (1..4) for the active batch.
  BiologicalStage get currentStage => stageForBatch(activeBatch);

  void selectBatch(String batchId) {
    _activeBatchId = batchId;
    notifyListeners();
  }

  void addBatch({
    required String batchName,
    required String channelLabel,
    required String cropId,
    int currentDay = 1,
    int plantCount = 12,
  }) {
    final crop = cropById(cropId);
    final newBatch = GrowthContainerBatch(
      id: 'batch_${DateTime.now().millisecondsSinceEpoch}',
      batchName: batchName.trim().isEmpty ? 'Batch ${_batches.length + 1}' : batchName.trim(),
      channelLabel: channelLabel.trim().isEmpty ? 'Channel ${String.fromCharCode(65 + _batches.length)}' : channelLabel.trim(),
      cropId: crop.id,
      currentDay: currentDay.clamp(1, crop.cycleDays),
      plantCount: plantCount.clamp(1, 120),
    );
    _batches.add(newBatch);
    _activeBatchId = newBatch.id;
    notifyListeners();
  }

  void updateBatch({
    required String batchId,
    required String batchName,
    required String channelLabel,
    required String cropId,
    required int currentDay,
    required int plantCount,
  }) {
    final idx = _batches.indexWhere((b) => b.id == batchId);
    if (idx == -1) return;
    final crop = cropById(cropId);
    _batches[idx] = _batches[idx].copyWith(
      batchName: batchName.trim().isEmpty ? _batches[idx].batchName : batchName.trim(),
      channelLabel: channelLabel.trim().isEmpty ? _batches[idx].channelLabel : channelLabel.trim(),
      cropId: crop.id,
      currentDay: currentDay.clamp(1, crop.cycleDays),
      plantCount: plantCount.clamp(1, 120),
    );
    notifyListeners();
  }

  void selectActiveCrop(String cropId, {int? resetDay}) {
    final profile = cropById(cropId);
    final int newDay = (resetDay ?? (profile.cycleDays * 0.6).round()).clamp(1, profile.cycleDays);
    final idx = _batches.indexWhere((b) => b.id == _activeBatchId);
    if (idx != -1) {
      _batches[idx] = _batches[idx].copyWith(cropId: cropId, currentDay: newDay);
    }
    notifyListeners();
  }

  void setCurrentDay(int day) {
    final idx = _batches.indexWhere((b) => b.id == _activeBatchId);
    if (idx == -1) return;
    final crop = activeCrop;
    _batches[idx] = _batches[idx].copyWith(currentDay: day.clamp(1, crop.cycleDays));
    notifyListeners();
  }

  Future<void> syncFromBackend() async {
    _isSyncing = true;
    notifyListeners();
    try {
      final remote = await _apiClient.fetchCrops();
      if (remote != null && remote.isNotEmpty) {
        final parsed = remote
            .map((e) => LeafyCropProfile.fromJson(e as Map<String, dynamic>))
            .toList();
        if (parsed.length >= 7) {
          _crops = parsed;
        }
      }
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  /// Generates the GDD-driven S-curve harvest forecast for any crop or batch.
  CropHarvestForecast buildForecastFor(
    LeafyCropProfile crop, {
    int? overrideDay,
    double ambientTempC = 22.0,
  }) {
    final int dayNow = (overrideDay ??
            (crop.id == activeCrop.id ? currentDay : (crop.cycleDays * 0.55).round()))
        .clamp(1, crop.cycleDays);

    // Use crop ideal ambient midpoint when no live air temp sensor is connected (0.0)
    final double effectiveTemp = ambientTempC > 1.0
        ? ambientTempC
        : (crop.airTempMin + crop.airTempMax) / 2.0;
    final double dailyGdd = math.max(1.5, effectiveTemp - crop.baseTempC);
    const double k = 0.23;
    final double t0 = crop.cycleDays * 0.52;
    const double seedlingBase = 4.0;

    final List<ForecastCurvePoint> points = [];
    for (int d = 1; d <= crop.cycleDays; d++) {
      final double sigmoid = 1.0 / (1.0 + math.exp(-k * (d - t0)));
      final double grams = seedlingBase + (crop.targetHarvestGrams - seedlingBase) * sigmoid;
      points.add(ForecastCurvePoint(
        day: d,
        predictedGrams: double.parse(grams.toStringAsFixed(1)),
        cumulativeGdd: double.parse((dailyGdd * d).toStringAsFixed(1)),
      ));
    }

    final currentPoint = points[dayNow - 1];
    final daysRemaining = math.max(0, crop.cycleDays - dayNow);

    return CropHarvestForecast(
      cropId: crop.id,
      currentDay: dayNow,
      currentPredictedGrams: currentPoint.predictedGrams,
      targetHarvestGrams: crop.targetHarvestGrams,
      currentGdd: currentPoint.cumulativeGdd,
      targetGdd: crop.targetGdd,
      estimatedHarvestDate: DateTime.now().add(Duration(days: daysRemaining)),
      curve: points,
    );
  }

  static List<GrowthContainerBatch> _defaultBatches() {
    return [
      const GrowthContainerBatch(
        id: 'batch_1',
        batchName: 'Batch 1',
        channelLabel: 'NFT Channel A',
        cropId: 'bok_choy',
        currentDay: 18,
        plantCount: 12,
      ),
      const GrowthContainerBatch(
        id: 'batch_2',
        batchName: 'Batch 2',
        channelLabel: 'NFT Channel B',
        cropId: 'lettuce',
        currentDay: 11,
        plantCount: 16,
      ),
      const GrowthContainerBatch(
        id: 'batch_3',
        batchName: 'Batch 3',
        channelLabel: 'NFT Channel C',
        cropId: 'spinach',
        currentDay: 22,
        plantCount: 18,
      ),
    ];
  }

  static List<BiologicalStage> _buildStandardStages(int cycleDays, String cropName, String ecRange, String phRange) {
    final int d1 = (cycleDays * 0.24).round().clamp(4, 9);
    final int d2 = (cycleDays * 0.54).round().clamp(d1 + 4, cycleDays - 10);
    final int d3 = (cycleDays * 0.80).round().clamp(d2 + 4, cycleDays - 4);

    return [
      BiologicalStage(
        index: 1,
        title: 'Seedling & Root Establishment',
        dayRangeLabel: 'Days 1–$d1',
        startDay: 1,
        endDay: d1,
        targetSummary: 'Target pH $phRange • Gentle EC 0.8–1.1 mS/cm',
        careTip: 'Keep net cups moist while white taproots reach into the NFT water stream.',
      ),
      BiologicalStage(
        index: 2,
        title: 'Early Vegetative Leaf Growth',
        dayRangeLabel: 'Days ${d1 + 1}–$d2',
        startDay: d1 + 1,
        endDay: d2,
        targetSummary: 'Target pH $phRange • Steady EC $ecRange',
        careTip: 'True leaves are unfurling rapidly. Keep LED schedule consistent and check pump flow.',
      ),
      BiologicalStage(
        index: 3,
        title: 'Active Canopy Expansion',
        dayRangeLabel: 'Days ${d2 + 1}–$d3',
        startDay: d2 + 1,
        endDay: d3,
        targetSummary: 'Target pH $phRange • Full EC $ecRange',
        careTip: 'Peak $cropName leaf expansion! Keep air moving gently across leaves to prevent tipburn and top off water if reservoir drops below 70%.',
      ),
      BiologicalStage(
        index: 4,
        title: 'Pre-Harvest Maturation & Harvest Window',
        dayRangeLabel: 'Days ${d3 + 1}–$cycleDays',
        startDay: d3 + 1,
        endDay: cycleDays,
        targetSummary: 'Harvest Window • Crisp full canopy',
        careTip: 'Harvest in the morning when leaves are crispest. Trim outer leaves or harvest the full head.',
      ),
    ];
  }

  static List<LeafyCropProfile> _defaultSeedCrops() {
    return [
      LeafyCropProfile(
        id: 'lettuce',
        commonName: 'Lettuce',
        botanicalName: 'Lactuca sativa',
        summary: 'Fast, beginner-friendly crisp leafy heads suited for cool NFT channels.',
        phMin: 5.8,
        phMax: 6.2,
        ecMin: 1.2,
        ecMax: 1.6,
        waterTempMin: 18.0,
        waterTempMax: 21.0,
        airTempMin: 17.0,
        airTempMax: 22.0,
        humidityMin: 55.0,
        humidityMax: 70.0,
        cycleDays: 28,
        baseTempC: 4.0,
        targetGdd: 440.0,
        targetHarvestGrams: 185.0,
        lightHoursPerDay: 16.0,
        icon: Icons.spa_rounded,
        stages: _buildStandardStages(28, 'Lettuce', '1.2–1.6 mS/cm', '5.8–6.2'),
      ),
      LeafyCropProfile(
        id: 'bok_choy',
        commonName: 'Bok Choy',
        botanicalName: 'Brassica rapa subsp. chinensis',
        summary: 'Juicy crunchy stems and dark green leaves with high nutrient responsiveness.',
        phMin: 6.0,
        phMax: 6.5,
        ecMin: 1.5,
        ecMax: 2.0,
        waterTempMin: 18.0,
        waterTempMax: 22.0,
        airTempMin: 18.0,
        airTempMax: 24.0,
        humidityMin: 55.0,
        humidityMax: 70.0,
        cycleDays: 30,
        baseTempC: 7.0,
        targetGdd: 430.0,
        targetHarvestGrams: 225.0,
        lightHoursPerDay: 14.0,
        icon: Icons.eco_rounded,
        stages: _buildStandardStages(30, 'Bok Choy', '1.5–2.0 mS/cm', '6.0–6.5'),
      ),
      LeafyCropProfile(
        id: 'spinach',
        commonName: 'Spinach',
        botanicalName: 'Spinacia oleracea',
        summary: 'Iron-rich tender leaves that thrive in cooler oxygenated water.',
        phMin: 6.0,
        phMax: 6.6,
        ecMin: 1.4,
        ecMax: 1.8,
        waterTempMin: 16.0,
        waterTempMax: 20.0,
        airTempMin: 15.0,
        airTempMax: 20.0,
        humidityMin: 50.0,
        humidityMax: 65.0,
        cycleDays: 26,
        baseTempC: 2.0,
        targetGdd: 410.0,
        targetHarvestGrams: 150.0,
        lightHoursPerDay: 13.0,
        icon: Icons.grass_rounded,
        stages: _buildStandardStages(26, 'Spinach', '1.4–1.8 mS/cm', '6.0–6.6'),
      ),
      LeafyCropProfile(
        id: 'kale',
        commonName: 'Kale',
        botanicalName: 'Brassica oleracea var. sabellica',
        summary: 'Hardy, nutrient-dense curly greens suitable for continuous leaf harvesting.',
        phMin: 5.8,
        phMax: 6.4,
        ecMin: 1.6,
        ecMax: 2.2,
        waterTempMin: 18.0,
        waterTempMax: 21.0,
        airTempMin: 16.0,
        airTempMax: 22.0,
        humidityMin: 50.0,
        humidityMax: 70.0,
        cycleDays: 35,
        baseTempC: 5.0,
        targetGdd: 520.0,
        targetHarvestGrams: 240.0,
        lightHoursPerDay: 15.0,
        icon: Icons.park_rounded,
        stages: _buildStandardStages(35, 'Kale', '1.6–2.2 mS/cm', '5.8–6.4'),
      ),
      LeafyCropProfile(
        id: 'swiss_chard',
        commonName: 'Swiss Chard',
        botanicalName: 'Beta vulgaris subsp. vulgaris',
        summary: 'Vibrant colorful stems and broad leaves tolerant of slightly warmer rooms.',
        phMin: 6.0,
        phMax: 6.5,
        ecMin: 1.6,
        ecMax: 2.1,
        waterTempMin: 18.0,
        waterTempMax: 22.0,
        airTempMin: 18.0,
        airTempMax: 24.0,
        humidityMin: 50.0,
        humidityMax: 68.0,
        cycleDays: 34,
        baseTempC: 5.0,
        targetGdd: 510.0,
        targetHarvestGrams: 210.0,
        lightHoursPerDay: 14.0,
        icon: Icons.local_florist_rounded,
        stages: _buildStandardStages(34, 'Swiss Chard', '1.6–2.1 mS/cm', '6.0–6.5'),
      ),
      LeafyCropProfile(
        id: 'arugula',
        commonName: 'Arugula',
        botanicalName: 'Eruca vesicaria',
        summary: 'Peppery salad green with one of the fastest seed-to-harvest turnarounds.',
        phMin: 6.0,
        phMax: 6.5,
        ecMin: 1.2,
        ecMax: 1.6,
        waterTempMin: 17.0,
        waterTempMax: 21.0,
        airTempMin: 16.0,
        airTempMax: 21.0,
        humidityMin: 50.0,
        humidityMax: 65.0,
        cycleDays: 22,
        baseTempC: 4.5,
        targetGdd: 340.0,
        targetHarvestGrams: 120.0,
        lightHoursPerDay: 14.0,
        icon: Icons.energy_savings_leaf_rounded,
        stages: _buildStandardStages(22, 'Arugula', '1.2–1.6 mS/cm', '6.0–6.5'),
      ),
      LeafyCropProfile(
        id: 'mustard_greens',
        commonName: 'Mustard Greens',
        botanicalName: 'Brassica juncea',
        summary: 'Zesty, rapid-growing broadleaf greens that flourish in bright NFT trays.',
        phMin: 6.0,
        phMax: 6.5,
        ecMin: 1.4,
        ecMax: 1.9,
        waterTempMin: 18.0,
        waterTempMax: 22.0,
        airTempMin: 18.0,
        airTempMax: 24.0,
        humidityMin: 55.0,
        humidityMax: 70.0,
        cycleDays: 28,
        baseTempC: 6.0,
        targetGdd: 415.0,
        targetHarvestGrams: 195.0,
        lightHoursPerDay: 14.0,
        icon: Icons.nature_rounded,
        stages: _buildStandardStages(28, 'Mustard Greens', '1.4–1.9 mS/cm', '6.0–6.5'),
      ),
    ];
  }
}
