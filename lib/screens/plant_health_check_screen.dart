import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/health_check_models.dart';
import '../providers/crop_provider.dart';
import '../providers/diagnostics_provider.dart';
import '../providers/telemetry_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/hydrosage_app_bar.dart';
import '../widgets/segmentation_viewer.dart';

/// Module 2: Plant Health Check (Beginner-Friendly & Segmentation-Ready)
/// Strictly Advisory-Only: zero automatic pump actuation.
class PlantHealthCheckScreen extends StatelessWidget {
  final VoidCallback onOpenControls;
  final VoidCallback onOpenForecastTab;

  const PlantHealthCheckScreen({
    super.key,
    required this.onOpenControls,
    required this.onOpenForecastTab,
  });

  Future<void> _pickAndAnalyze(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: source, imageQuality: 90, maxWidth: 1600);
    if (file == null || !context.mounted) return;

    final diagProvider = context.read<DiagnosticsProvider>();
    final cropProvider = context.read<CropProvider>();
    final telemetryProvider = context.read<TelemetryProvider>();

    await diagProvider.analyzeUserImage(
      imageFile: File(file.path),
      cropId: cropProvider.activeCrop.id,
      batchLabel: cropProvider.activeBatch.batchName,
      cropName: cropProvider.activeCrop.commonName,
      tank: telemetryProvider.snapshot,
    );
  }

  List<String> _buildBeginnerSteps(String rawFixText) {
    final parts = rawFixText
        .split(RegExp(r'[.;]\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return parts.isEmpty ? [rawFixText] : parts;
  }

  @override
  Widget build(BuildContext context) {
    final diagProvider = context.watch<DiagnosticsProvider>();
    final cropProvider = context.watch<CropProvider>();
    final telemetryProvider = context.watch<TelemetryProvider>();
    final diagnosis = diagProvider.currentDiagnosis;
    final snap = telemetryProvider.snapshot;
    final theme = Theme.of(context);
    final Color statusColor =
        diagnosis.isHealthy ? HydroSageTheme.statusOptimal : HydroSageTheme.statusWarning;
    final double healthyPct = (100.0 - diagnosis.affectedLeafAreaPct).clamp(0.0, 100.0);
    final steps = _buildBeginnerSteps(diagnosis.howToFixAndPrevent);
    final dateTimeFmt = DateFormat('MMM d, yyyy • h:mm a');

    return Scaffold(
      appBar: HydroSageAppBar(onOpenCropsTab: onOpenForecastTab),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Plant Health Check',
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 4),
            Text(
              'Snap a leaf photo or try a sample below to see simple, beginner-friendly plant care advice.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),

            // Photo Upload Buttons
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: diagProvider.isAnalyzing
                        ? null
                        : () => _pickAndAnalyze(context, ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    label: const Text('Take Leaf Photo'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: diagProvider.isAnalyzing
                        ? null
                        : () => _pickAndAnalyze(context, ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: const Text('Choose Photo'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Sample Leaf Scenarios Strip
            Text(
              'Try Sample Leaf Conditions:',
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: diagProvider.demoScenarios.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final sample = diagProvider.demoScenarios[index];
                  final isSelected =
                      diagProvider.selectedImageFile == null && diagProvider.selectedDemoIndex == index;
                  return ChoiceChip(
                    label: Text(
                      sample.conditionLabel,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                    selected: isSelected,
                    onSelected: (_) =>
                        diagProvider.loadDemoScenario(index, telemetryProvider.snapshot),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),

            // Beginner-Friendly Photo Mode Switcher
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<HealthViewerMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: HealthViewerMode.original,
                    label: Text('Normal Photo', style: TextStyle(fontSize: 11.5)),
                  ),
                  ButtonSegment(
                    value: HealthViewerMode.enhancedClahe,
                    label: Text('Clear Contrast', style: TextStyle(fontSize: 11.5)),
                  ),
                  ButtonSegment(
                    value: HealthViewerMode.segmentedDiagnosis,
                    label: Text('Highlights', style: TextStyle(fontSize: 11.5)),
                  ),
                ],
                selected: {diagProvider.viewerMode},
                onSelectionChanged: (selection) {
                  diagProvider.setViewerMode(selection.first);
                },
              ),
            ),
            const SizedBox(height: 12),

            // Leaf Viewer + Polygon Mask Overlay
            if (diagProvider.isAnalyzing)
              Container(
                height: 220,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Checking leaf color and texture...'),
                    ],
                  ),
                ),
              )
            else
              SegmentationViewer(
                mode: diagProvider.viewerMode,
                imageFile: diagProvider.selectedImageFile,
                sampleAssetPath: diagnosis.sampleAssetPath,
                masks: diagnosis.masks,
              ),
            const SizedBox(height: 14),

            // Plain-English Headline Diagnosis Card + Save Scan Button
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: statusColor.withValues(alpha: 0.55), width: 1.4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          diagnosis.isHealthy
                              ? Icons.sentiment_satisfied_alt_rounded
                              : Icons.spa_rounded,
                          color: statusColor,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              diagnosis.isHealthy ? 'Good News! Leaf Looks Healthy' : 'Needs a Little Care',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                            Text(
                              diagnosis.conditionLabel,
                              style: theme.textTheme.titleLarge?.copyWith(fontSize: 20),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${diagnosis.confidencePct.toStringAsFixed(0)}% Match',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Healthy vs Affected Visual Meter
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Healthy Leaf Area: ${healthyPct.toStringAsFixed(0)}%',
                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Affected: ${diagnosis.affectedLeafAreaPct.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: healthyPct / 100.0,
                      minHeight: 8,
                      backgroundColor: statusColor.withValues(alpha: 0.25),
                      valueColor: const AlwaysStoppedAnimation<Color>(HydroSageTheme.statusOptimal),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Tank Snapshot Note (Truthful Connected vs Not Connected)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      snap.isConnected
                          ? 'Tank at scan: pH ${snap.ph.toStringAsFixed(1)} • Plant Food (EC) ${snap.ec.toStringAsFixed(2)} • Water ${snap.waterTempC.toStringAsFixed(1)} °C'
                          : 'Tank Sensors: Not Connected (connect your tank controller to pair live water readings with leaf scans)',
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await diagProvider.saveCurrentScan(
                          batchLabel: cropProvider.activeBatch.batchName,
                          cropName: cropProvider.activeCrop.commonName,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Saved "${diagnosis.conditionLabel}" scan to Recent Scans.',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                      label: const Text('Save Scan with Date & Time'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Beginner-friendly "What This Means" Card
            _buildAdvisorySectionCard(
              context,
              icon: Icons.lightbulb_outline_rounded,
              title: 'What This Means (Why It Happened)',
              child: Text(
                diagnosis.whyItHappened,
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13.5, height: 1.45),
              ),
            ),
            const SizedBox(height: 12),

            // Beginner-friendly numbered "What You Can Do" Checklist
            _buildAdvisorySectionCard(
              context,
              icon: Icons.checklist_rounded,
              title: 'Simple Steps to Fix & Prevent',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(steps.length, (i) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: i == steps.length - 1 ? 0 : 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            steps[i],
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 13.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 14),

            // Prominent Advisory-Only Safety Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: HydroSageTheme.infoBlue.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: HydroSageTheme.infoBlue.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.shield_outlined,
                          color: HydroSageTheme.infoBlue, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Safe Advisory Mode (No Auto-Pumps)',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: HydroSageTheme.infoBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Scanning a leaf never turns on your nutrient or pH pumps automatically. Check your tank readings first, then adjust safely in Controls if needed.',
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onOpenControls,
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: const Text('Go to Manual Controls'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Saved Recent Scans History Section (with Date & Time)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Saved Scans',
                  style: theme.textTheme.titleMedium?.copyWith(fontSize: 16.5),
                ),
                if (diagProvider.recentScans.isNotEmpty)
                  TextButton(
                    onPressed: diagProvider.clearSavedScans,
                    child: const Text('Clear All'),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            if (diagProvider.recentScans.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Column(
                  children: [
                    Icon(Icons.history_rounded,
                        size: 30, color: theme.textTheme.bodySmall?.color),
                    const SizedBox(height: 6),
                    Text(
                      'No saved scans yet',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Take a leaf photo or tap "Save Scan with Date & Time" above to keep a record.',
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...diagProvider.recentScans.map((record) {
                final Color recColor = record.isHealthy
                    ? HydroSageTheme.statusOptimal
                    : HydroSageTheme.statusWarning;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: record.imagePath != null &&
                                File(record.imagePath!).existsSync()
                            ? Image.file(File(record.imagePath!), fit: BoxFit.cover)
                            : record.sampleAssetPath != null
                                ? Image.asset(
                                    record.sampleAssetPath!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: recColor.withValues(alpha: 0.14),
                                      child: Icon(Icons.eco_rounded, color: recColor),
                                    ),
                                  )
                                : Container(
                                    color: recColor.withValues(alpha: 0.14),
                                    child: Icon(Icons.eco_rounded, color: recColor),
                                  ),
                      ),
                    ),
                    title: Text(
                      '${record.conditionLabel} • ${record.cropName}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${record.batchLabel} • ${record.confidencePct.toStringAsFixed(0)}% match',
                          style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                        ),
                        Text(
                          dateTimeFmt.format(record.scannedAt),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      tooltip: 'Remove Scan',
                      icon: const Icon(Icons.delete_outline_rounded, size: 19),
                      onPressed: () => diagProvider.deleteSavedScan(record.id),
                    ),
                    onTap: () {
                      diagProvider.loadSavedRecord(record, snap);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Loaded scan from ${dateTimeFmt.format(record.scannedAt)}.',
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvisorySectionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontSize: 15.5)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
