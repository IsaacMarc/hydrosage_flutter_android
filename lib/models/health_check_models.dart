import 'package:flutter/material.dart';

/// Viewing mode on the Plant Health Check screen.
enum HealthViewerMode { original, enhancedClahe, segmentedDiagnosis }

/// A normalized polygon mask overlay returned by the segmentation backend or demo model.
class LeafSegmentationMask {
  final String label;
  final bool isBaselineLeaf;
  final Color color;
  final List<Offset> normalizedPoints; // Coordinates in 0.0 - 1.0

  const LeafSegmentationMask({
    required this.label,
    required this.isBaselineLeaf,
    required this.color,
    required this.normalizedPoints,
  });
}

/// Saved visual health check scan entry with date/time timestamp.
class HealthScanRecord {
  final String id;
  final DateTime scannedAt;
  final String batchLabel;
  final String cropName;
  final String conditionLabel;
  final double confidencePct;
  final double affectedLeafAreaPct;
  final bool isHealthy;
  final String? imagePath;
  final String? sampleAssetPath;
  final String whyItHappened;
  final String howToFixAndPrevent;

  const HealthScanRecord({
    required this.id,
    required this.scannedAt,
    required this.batchLabel,
    required this.cropName,
    required this.conditionLabel,
    required this.confidencePct,
    required this.affectedLeafAreaPct,
    required this.isHealthy,
    this.imagePath,
    this.sampleAssetPath,
    required this.whyItHappened,
    required this.howToFixAndPrevent,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'scannedAt': scannedAt.toIso8601String(),
        'batchLabel': batchLabel,
        'cropName': cropName,
        'conditionLabel': conditionLabel,
        'confidencePct': confidencePct,
        'affectedLeafAreaPct': affectedLeafAreaPct,
        'isHealthy': isHealthy,
        'imagePath': imagePath,
        'sampleAssetPath': sampleAssetPath,
        'whyItHappened': whyItHappened,
        'howToFixAndPrevent': howToFixAndPrevent,
      };

  factory HealthScanRecord.fromJson(Map<String, dynamic> json) {
    return HealthScanRecord(
      id: json['id'] as String? ?? 'scan_${DateTime.now().millisecondsSinceEpoch}',
      scannedAt: json['scannedAt'] != null
          ? DateTime.tryParse(json['scannedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      batchLabel: json['batchLabel'] as String? ?? 'Batch 1',
      cropName: json['cropName'] as String? ?? 'Leafy Green',
      conditionLabel: json['conditionLabel'] as String? ?? 'Healthy Leaf',
      confidencePct: (json['confidencePct'] as num?)?.toDouble() ?? 90.0,
      affectedLeafAreaPct: (json['affectedLeafAreaPct'] as num?)?.toDouble() ?? 0.0,
      isHealthy: json['isHealthy'] as bool? ?? true,
      imagePath: json['imagePath'] as String?,
      sampleAssetPath: json['sampleAssetPath'] as String?,
      whyItHappened: json['whyItHappened'] as String? ?? '',
      howToFixAndPrevent: json['howToFixAndPrevent'] as String? ?? '',
    );
  }
}

/// Plain-language advisory diagnosis payload for the Plant Health Check screen.
class HealthCheckDiagnosis {
  final String conditionLabel;
  final double confidencePct;
  final double affectedLeafAreaPct;
  final bool isHealthy;
  final double snapshotPh;
  final double snapshotEc;
  final double snapshotTempC;
  final double snapshotHumidityPct;
  final String whyItHappened;
  final String howToFixAndPrevent;
  final List<LeafSegmentationMask> masks;
  final String? sampleAssetPath;
  final String modelStageNote;

  const HealthCheckDiagnosis({
    required this.conditionLabel,
    required this.confidencePct,
    required this.affectedLeafAreaPct,
    required this.isHealthy,
    required this.snapshotPh,
    required this.snapshotEc,
    required this.snapshotTempC,
    required this.snapshotHumidityPct,
    required this.whyItHappened,
    required this.howToFixAndPrevent,
    required this.masks,
    this.sampleAssetPath,
    this.modelStageNote = 'Advisory Only • Ready for YOLOv11s-ECA-seg weights',
  });
}
