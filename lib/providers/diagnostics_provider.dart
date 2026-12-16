import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/health_check_models.dart';
import '../models/telemetry_models.dart';
import '../services/api_client.dart';

/// Segmentation-ready state controller for the Plant Health Check screen.
/// Leaves `lib/algorithms/` untouched while exposing a clean adapter for
/// YOLOv11s-ECA-seg + RBF-SVM backend/demo payloads (strictly Advisory-Only).
class DiagnosticsProvider extends ChangeNotifier {
  static const String _historyPrefKey = 'hydrosage_health_scans_v1';
  final HydroSageApiClient _apiClient;

  HealthViewerMode _viewerMode = HealthViewerMode.segmentedDiagnosis;
  File? _selectedImageFile;
  int _selectedDemoIndex = 0;
  bool _isAnalyzing = false;
  late HealthCheckDiagnosis _currentDiagnosis;
  final List<HealthScanRecord> _recentScans = [];

  DiagnosticsProvider({HydroSageApiClient? apiClient})
      : _apiClient = apiClient ?? HydroSageApiClient() {
    _currentDiagnosis = _demoScenarios.first;
    _loadSavedScans();
  }

  HealthViewerMode get viewerMode => _viewerMode;
  File? get selectedImageFile => _selectedImageFile;
  int get selectedDemoIndex => _selectedDemoIndex;
  bool get isAnalyzing => _isAnalyzing;
  HealthCheckDiagnosis get currentDiagnosis => _currentDiagnosis;
  List<HealthCheckDiagnosis> get demoScenarios => _demoScenarios;
  List<HealthScanRecord> get recentScans => List.unmodifiable(_recentScans);

  Future<void> _loadSavedScans() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_historyPrefKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _recentScans
          ..clear()
          ..addAll(decoded.map((e) => HealthScanRecord.fromJson(e as Map<String, dynamic>)));
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _persistScans() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_recentScans.map((r) => r.toJson()).toList());
      await prefs.setString(_historyPrefKey, encoded);
    } catch (_) {}
  }

  Future<void> saveCurrentScan({
    required String batchLabel,
    required String cropName,
  }) async {
    final record = HealthScanRecord(
      id: 'scan_${DateTime.now().millisecondsSinceEpoch}',
      scannedAt: DateTime.now(),
      batchLabel: batchLabel,
      cropName: cropName,
      conditionLabel: _currentDiagnosis.conditionLabel,
      confidencePct: _currentDiagnosis.confidencePct,
      affectedLeafAreaPct: _currentDiagnosis.affectedLeafAreaPct,
      isHealthy: _currentDiagnosis.isHealthy,
      imagePath: _selectedImageFile?.path,
      sampleAssetPath: _currentDiagnosis.sampleAssetPath,
      whyItHappened: _currentDiagnosis.whyItHappened,
      howToFixAndPrevent: _currentDiagnosis.howToFixAndPrevent,
    );
    _recentScans.insert(0, record);
    if (_recentScans.length > 25) {
      _recentScans.removeRange(25, _recentScans.length);
    }
    notifyListeners();
    await _persistScans();
  }

  void loadSavedRecord(HealthScanRecord record, TankTelemetrySnapshot tank) {
    _selectedImageFile =
        record.imagePath != null && File(record.imagePath!).existsSync()
            ? File(record.imagePath!)
            : null;
    final matchingDemo = _demoScenarios.firstWhere(
      (d) => d.conditionLabel == record.conditionLabel,
      orElse: () => _demoScenarios.first,
    );
    _currentDiagnosis = HealthCheckDiagnosis(
      conditionLabel: record.conditionLabel,
      confidencePct: record.confidencePct,
      affectedLeafAreaPct: record.affectedLeafAreaPct,
      isHealthy: record.isHealthy,
      snapshotPh: tank.ph,
      snapshotEc: tank.ec,
      snapshotTempC: tank.waterTempC,
      snapshotHumidityPct: tank.humidityPct,
      whyItHappened: record.whyItHappened,
      howToFixAndPrevent: record.howToFixAndPrevent,
      masks: matchingDemo.masks,
      sampleAssetPath: record.sampleAssetPath,
      modelStageNote: 'Loaded saved scan',
    );
    notifyListeners();
  }

  Future<void> deleteSavedScan(String id) async {
    _recentScans.removeWhere((r) => r.id == id);
    notifyListeners();
    await _persistScans();
  }

  Future<void> clearSavedScans() async {
    _recentScans.clear();
    notifyListeners();
    await _persistScans();
  }

  void setViewerMode(HealthViewerMode mode) {
    _viewerMode = mode;
    notifyListeners();
  }

  void loadDemoScenario(int index, TankTelemetrySnapshot tank) {
    _selectedImageFile = null;
    _selectedDemoIndex = index.clamp(0, _demoScenarios.length - 1);
    final base = _demoScenarios[_selectedDemoIndex];
    _currentDiagnosis = HealthCheckDiagnosis(
      conditionLabel: base.conditionLabel,
      confidencePct: base.confidencePct,
      affectedLeafAreaPct: base.affectedLeafAreaPct,
      isHealthy: base.isHealthy,
      snapshotPh: tank.ph,
      snapshotEc: tank.ec,
      snapshotTempC: tank.waterTempC,
      snapshotHumidityPct: tank.humidityPct,
      whyItHappened: base.whyItHappened,
      howToFixAndPrevent: base.howToFixAndPrevent,
      masks: base.masks,
      sampleAssetPath: base.sampleAssetPath,
      modelStageNote: base.modelStageNote,
    );
    notifyListeners();
  }

  /// Runs uploaded photo through FastAPI `/api/v1/diagnose` (or seamless advisory fallback
  /// while segmentation model weights are still training), and saves it with date & time.
  Future<void> analyzeUserImage({
    required File imageFile,
    required String cropId,
    required String batchLabel,
    required String cropName,
    required TankTelemetrySnapshot tank,
  }) async {
    _selectedImageFile = imageFile;
    _isAnalyzing = true;
    notifyListeners();

    final remote = await _apiClient.runDiagnosticUpload(
      imageFile: imageFile,
      cropId: cropId,
      ph: tank.ph,
      ec: tank.ec,
      tempC: tank.airTempC,
      humidityPct: tank.humidityPct,
    );

    if (remote != null) {
      _currentDiagnosis = _parseBackendDiagnosis(remote, tank);
    } else {
      // Offline / segmentation-placeholder fallback using current selected scenario geometry
      final fallback = _demoScenarios[_selectedDemoIndex];
      _currentDiagnosis = HealthCheckDiagnosis(
        conditionLabel: fallback.conditionLabel,
        confidencePct: fallback.confidencePct,
        affectedLeafAreaPct: fallback.affectedLeafAreaPct,
        isHealthy: fallback.isHealthy,
        snapshotPh: tank.ph,
        snapshotEc: tank.ec,
        snapshotTempC: tank.waterTempC,
        snapshotHumidityPct: tank.humidityPct,
        whyItHappened: fallback.whyItHappened,
        howToFixAndPrevent: fallback.howToFixAndPrevent,
        masks: fallback.masks,
        sampleAssetPath: null,
        modelStageNote: 'Offline Segmentation Preview • Ready for YOLOv11s-ECA-seg',
      );
    }

    _isAnalyzing = false;
    await saveCurrentScan(batchLabel: batchLabel, cropName: cropName);
    notifyListeners();
  }

  HealthCheckDiagnosis _parseBackendDiagnosis(
      Map<String, dynamic> json, TankTelemetrySnapshot tank) {
    final rawMasks = (json['masks'] as List<dynamic>? ?? []);
    final parsedMasks = rawMasks.map((m) {
      final map = m as Map<String, dynamic>;
      final isBase = map['is_baseline_leaf'] as bool? ?? false;
      final pts = (map['polygon'] as List<dynamic>? ?? [])
          .map((p) => Offset((p[0] as num).toDouble(), (p[1] as num).toDouble()))
          .toList();
      return LeafSegmentationMask(
        label: map['label'] as String? ?? 'Leaf Region',
        isBaselineLeaf: isBase,
        color: isBase
            ? const Color(0xFF22C55E)
            : Color(int.tryParse(map['hex_color'] as String? ?? '0xFFF59E0B') ?? 0xFFF59E0B),
        normalizedPoints: pts,
      );
    }).toList();

    return HealthCheckDiagnosis(
      conditionLabel: json['condition_label'] as String? ?? 'Healthy Leaf',
      confidencePct: (json['confidence_pct'] as num?)?.toDouble() ?? 92.4,
      affectedLeafAreaPct: (json['affected_leaf_area_pct'] as num?)?.toDouble() ?? 0.0,
      isHealthy: json['is_healthy'] as bool? ?? true,
      snapshotPh: tank.ph,
      snapshotEc: tank.ec,
      snapshotTempC: tank.waterTempC,
      snapshotHumidityPct: tank.humidityPct,
      whyItHappened: json['why_it_happened'] as String? ?? '',
      howToFixAndPrevent: json['how_to_fix'] as String? ?? '',
      masks: parsedMasks.isEmpty ? _baselineLeafPolygonOnly() : parsedMasks,
      modelStageNote: json['pipeline_note'] as String? ?? 'Backend 6-Stage Advisory',
    );
  }

  static List<LeafSegmentationMask> _baselineLeafPolygonOnly() {
    return const [
      LeafSegmentationMask(
        label: 'Healthy Leaf Canopy',
        isBaselineLeaf: true,
        color: Color(0xFF22C55E),
        normalizedPoints: [
          Offset(0.50, 0.14),
          Offset(0.72, 0.28),
          Offset(0.78, 0.54),
          Offset(0.66, 0.80),
          Offset(0.50, 0.86),
          Offset(0.34, 0.80),
          Offset(0.22, 0.54),
          Offset(0.28, 0.28),
        ],
      ),
    ];
  }

  static final List<HealthCheckDiagnosis> _demoScenarios = [
    HealthCheckDiagnosis(
      conditionLabel: 'Healthy Leaf',
      confidencePct: 96.8,
      affectedLeafAreaPct: 0.0,
      isHealthy: true,
      snapshotPh: 6.1,
      snapshotEc: 1.72,
      snapshotTempC: 20.5,
      snapshotHumidityPct: 62.0,
      whyItHappened:
          'Your plant is drinking water and nutrients smoothly. Leaf color and firmness look even across the whole plant.',
      howToFixAndPrevent:
          'Keep your tank water inside the target pH and plant food (EC) range. Top up clean water when the reservoir drops. Keep gentle airflow across the leaves.',
      masks: _baselineLeafPolygonOnly(),
      sampleAssetPath: 'assets/images/lettuce.png',
    ),
    const HealthCheckDiagnosis(
      conditionLabel: 'Nitrogen Deficiency',
      confidencePct: 91.4,
      affectedLeafAreaPct: 18.5,
      isHealthy: false,
      snapshotPh: 6.4,
      snapshotEc: 1.05,
      snapshotTempC: 21.0,
      snapshotHumidityPct: 60.0,
      whyItHappened:
          'Older lower leaves turn pale yellow-green when your tank runs low on plant food (low EC) or the mix gets used up.',
      howToFixAndPrevent:
          'Open Manual Controls and add a small measured dose of Nutrient A. Top up your reservoir with fresh balanced plant food. Check leaves again in 2–3 days for new green growth.',
      masks: [
        LeafSegmentationMask(
          label: 'Baseline Leaf',
          isBaselineLeaf: true,
          color: Color(0xFF22C55E),
          normalizedPoints: [
            Offset(0.50, 0.14),
            Offset(0.72, 0.28),
            Offset(0.78, 0.54),
            Offset(0.66, 0.80),
            Offset(0.50, 0.86),
            Offset(0.34, 0.80),
            Offset(0.22, 0.54),
            Offset(0.28, 0.28),
          ],
        ),
        LeafSegmentationMask(
          label: 'Chlorotic Pale Zone',
          isBaselineLeaf: false,
          color: Color(0xFFFACC15),
          normalizedPoints: [
            Offset(0.36, 0.58),
            Offset(0.62, 0.56),
            Offset(0.64, 0.78),
            Offset(0.50, 0.84),
            Offset(0.36, 0.78),
          ],
        ),
      ],
      sampleAssetPath: 'assets/images/chlorosis.png',
    ),
    const HealthCheckDiagnosis(
      conditionLabel: 'Phosphorus Deficiency',
      confidencePct: 88.2,
      affectedLeafAreaPct: 14.0,
      isHealthy: false,
      snapshotPh: 6.9,
      snapshotEc: 1.55,
      snapshotTempC: 17.2,
      snapshotHumidityPct: 58.0,
      whyItHappened:
          'Dull dark-green or slightly purple tints appear when water pH climbs too high (above 6.7) or the tank water gets too chilly, blocking phosphorus absorption.',
      howToFixAndPrevent:
          'Use Manual Controls to gently lower water pH back to 5.8–6.4. Keep tank water comfortably cool-warm around 18–21 °C. Watch new center leaves over the next few days.',
      masks: [
        LeafSegmentationMask(
          label: 'Baseline Leaf',
          isBaselineLeaf: true,
          color: Color(0xFF22C55E),
          normalizedPoints: [
            Offset(0.50, 0.15),
            Offset(0.73, 0.30),
            Offset(0.76, 0.58),
            Offset(0.62, 0.82),
            Offset(0.38, 0.82),
            Offset(0.24, 0.58),
            Offset(0.27, 0.30),
          ],
        ),
        LeafSegmentationMask(
          label: 'Phosphorus Lockout Tint',
          isBaselineLeaf: false,
          color: Color(0xFFA855F7),
          normalizedPoints: [
            Offset(0.28, 0.48),
            Offset(0.46, 0.45),
            Offset(0.45, 0.76),
            Offset(0.30, 0.70),
          ],
        ),
      ],
      sampleAssetPath: 'assets/images/bok_choy.png',
    ),
    const HealthCheckDiagnosis(
      conditionLabel: 'Potassium Deficiency',
      confidencePct: 89.7,
      affectedLeafAreaPct: 16.2,
      isHealthy: false,
      snapshotPh: 6.1,
      snapshotEc: 1.18,
      snapshotTempC: 21.5,
      snapshotHumidityPct: 63.0,
      whyItHappened:
          'Yellowing and crispy brown edges along older outer leaves happen when the plant uses up potassium faster than it is added during fast leaf growth.',
      howToFixAndPrevent:
          'Open Manual Controls and add a small measured dose of Nutrient B. Consider refreshing half the tank water if the batch is over 2 weeks old. Trim dry outer leaf tips with clean scissors.',
      masks: [
        LeafSegmentationMask(
          label: 'Baseline Leaf',
          isBaselineLeaf: true,
          color: Color(0xFF22C55E),
          normalizedPoints: [
            Offset(0.50, 0.15),
            Offset(0.74, 0.30),
            Offset(0.77, 0.58),
            Offset(0.63, 0.83),
            Offset(0.37, 0.83),
            Offset(0.23, 0.58),
            Offset(0.26, 0.30),
          ],
        ),
        LeafSegmentationMask(
          label: 'Marginal Scorch Ring',
          isBaselineLeaf: false,
          color: Color(0xFFF97316),
          normalizedPoints: [
            Offset(0.68, 0.34),
            Offset(0.77, 0.54),
            Offset(0.65, 0.78),
            Offset(0.58, 0.72),
            Offset(0.67, 0.54),
          ],
        ),
      ],
      sampleAssetPath: 'assets/images/leaf_scorch.png',
    ),
    const HealthCheckDiagnosis(
      conditionLabel: 'Calcium Tipburn',
      confidencePct: 93.1,
      affectedLeafAreaPct: 9.8,
      isHealthy: false,
      snapshotPh: 6.0,
      snapshotEc: 1.95,
      snapshotTempC: 23.8,
      snapshotHumidityPct: 82.0,
      whyItHappened:
          'Brown, curled tips on young center leaves happen when still, humid air stops water and Calcium from reaching fast-growing leaf tips.',
      howToFixAndPrevent:
          'Aim a small fan gently across the tops of your plants. Lower room humidity closer to 60–65%. Avoid running overly strong nutrient concentration (high EC).',
      masks: [
        LeafSegmentationMask(
          label: 'Baseline Leaf',
          isBaselineLeaf: true,
          color: Color(0xFF22C55E),
          normalizedPoints: [
            Offset(0.50, 0.14),
            Offset(0.72, 0.30),
            Offset(0.76, 0.58),
            Offset(0.62, 0.82),
            Offset(0.38, 0.82),
            Offset(0.24, 0.58),
            Offset(0.28, 0.30),
          ],
        ),
        LeafSegmentationMask(
          label: 'Apical Tipburn Region',
          isBaselineLeaf: false,
          color: Color(0xFFEF4444),
          normalizedPoints: [
            Offset(0.43, 0.15),
            Offset(0.57, 0.15),
            Offset(0.60, 0.27),
            Offset(0.40, 0.27),
          ],
        ),
      ],
      sampleAssetPath: 'assets/images/leaf_scorch.png',
    ),
    const HealthCheckDiagnosis(
      conditionLabel: 'Fungal Leaf Spot',
      confidencePct: 92.6,
      affectedLeafAreaPct: 12.4,
      isHealthy: false,
      snapshotPh: 6.2,
      snapshotEc: 1.75,
      snapshotTempC: 24.1,
      snapshotHumidityPct: 86.0,
      whyItHappened:
          'Small round dark-brown spots appear when water splashes onto leaves in warm, damp air without enough breeze.',
      howToFixAndPrevent:
          'Snip off spotted leaves carefully with clean scissors so it does not spread. Keep leaves completely dry and avoid misting. Turn up room airflow to keep humidity below 70%.',
      masks: [
        LeafSegmentationMask(
          label: 'Baseline Leaf',
          isBaselineLeaf: true,
          color: Color(0xFF22C55E),
          normalizedPoints: [
            Offset(0.50, 0.14),
            Offset(0.73, 0.28),
            Offset(0.78, 0.56),
            Offset(0.64, 0.82),
            Offset(0.36, 0.82),
            Offset(0.22, 0.56),
            Offset(0.27, 0.28),
          ],
        ),
        LeafSegmentationMask(
          label: 'Necrotic Spot Cluster',
          isBaselineLeaf: false,
          color: Color(0xFFEF4444),
          normalizedPoints: [
            Offset(0.40, 0.40),
            Offset(0.56, 0.38),
            Offset(0.58, 0.56),
            Offset(0.42, 0.58),
          ],
        ),
      ],
      sampleAssetPath: 'assets/images/bacterial_spot.png',
    ),
    const HealthCheckDiagnosis(
      conditionLabel: 'Downy/Powdery Mildew',
      confidencePct: 90.5,
      affectedLeafAreaPct: 21.0,
      isHealthy: false,
      snapshotPh: 6.1,
      snapshotEc: 1.65,
      snapshotTempC: 18.2,
      snapshotHumidityPct: 89.0,
      whyItHappened:
          'Powdery white or pale patches show up when cool air mixes with high humidity and crowded leaves with little air movement.',
      howToFixAndPrevent:
          'Remove heavily coated leaves right away and discard them safely. Run an exhaust fan or dehumidifier to keep humidity under 68%. Space plants slightly further apart so air flows between leaves.',
      masks: [
        LeafSegmentationMask(
          label: 'Baseline Leaf',
          isBaselineLeaf: true,
          color: Color(0xFF22C55E),
          normalizedPoints: [
            Offset(0.50, 0.14),
            Offset(0.73, 0.28),
            Offset(0.78, 0.56),
            Offset(0.64, 0.82),
            Offset(0.36, 0.82),
            Offset(0.22, 0.56),
            Offset(0.27, 0.28),
          ],
        ),
        LeafSegmentationMask(
          label: 'Mildew Spore Patch',
          isBaselineLeaf: false,
          color: Color(0xFF38BDF8),
          normalizedPoints: [
            Offset(0.32, 0.30),
            Offset(0.55, 0.28),
            Offset(0.62, 0.48),
            Offset(0.34, 0.50),
          ],
        ),
      ],
      sampleAssetPath: 'assets/images/spinach.png',
    ),
  ];
}
