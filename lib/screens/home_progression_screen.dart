import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/crop_provider.dart';
import '../providers/telemetry_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/growth_stage_timeline.dart';
import '../widgets/hydrosage_app_bar.dart';

/// Module 1: Home / Plant Progression Map Screen
/// Includes:
/// - Top horizontal Growth Containers / Batches shelf (Batch 1..N + Add Container)
/// - Cute winding S-curve Plant Progression Map with clickable stages
/// - Brief Harvest Forecast summary card linking to the full Forecast screen
/// - Tank Health summary card (showing real Not Connected / live readings)
class HomeProgressionScreen extends StatelessWidget {
  final VoidCallback onOpenHealthCheck;
  final VoidCallback onOpenTankStats;
  final VoidCallback onOpenForecastTab;

  const HomeProgressionScreen({
    super.key,
    required this.onOpenHealthCheck,
    required this.onOpenTankStats,
    required this.onOpenForecastTab,
  });

  @override
  Widget build(BuildContext context) {
    final cropProvider = context.watch<CropProvider>();
    final telemetryProvider = context.watch<TelemetryProvider>();
    final activeBatch = cropProvider.activeBatch;
    final activeCrop = cropProvider.activeCrop;
    final currentDay = cropProvider.currentDay;
    final forecast = cropProvider.buildForecastFor(
      activeCrop,
      ambientTempC: telemetryProvider.snapshot.airTempC,
    );
    final tankSummary = telemetryProvider.overallTankStatusLabel(activeCrop);
    final bool isConnected = telemetryProvider.snapshot.isConnected;
    final bool isAllOptimal = tankSummary == 'All Systems Optimal';
    final theme = Theme.of(context);

    return Scaffold(
      appBar: HydroSageAppBar(onOpenCropsTab: onOpenForecastTab),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Growth Containers / Planted Batches Section (on top!)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Planted Growth Containers',
                    style: theme.textTheme.titleMedium?.copyWith(fontSize: 16.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _showAddContainerDialog(context),
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 17),
                  label: const Text('Add Batch', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: cropProvider.batches.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, idx) {
                  final batch = cropProvider.batches[idx];
                  final crop = cropProvider.cropById(batch.cropId);
                  final stage = cropProvider.stageForBatch(batch);
                  final isSelected = batch.id == activeBatch.id;

                  return GestureDetector(
                    onTap: () => cropProvider.selectBatch(batch.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 178,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? theme.colorScheme.primary : theme.dividerColor,
                          width: isSelected ? 1.8 : 1.0,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.28),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.black.withValues(alpha: 0.16)
                                      : theme.colorScheme.primary.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  crop.icon,
                                  size: 16,
                                  color: isSelected
                                      ? theme.colorScheme.onPrimary
                                      : theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  batch.batchName,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    color: isSelected ? theme.colorScheme.onPrimary : null,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.black.withValues(alpha: 0.2)
                                      : theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Lv.${stage.index}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: theme.colorScheme.onPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${crop.commonName} (${batch.plantCount} heads)',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                  color: isSelected ? theme.colorScheme.onPrimary : null,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${batch.channelLabel} • Day ${batch.currentDay}/${crop.cycleDays}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 11,
                                  color: isSelected
                                      ? theme.colorScheme.onPrimary.withValues(alpha: 0.84)
                                      : null,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // 2. Brief Harvest Forecast Summary Card (links to full Forecast module)
            InkWell(
              onTap: onOpenForecastTab,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.auto_graph_rounded,
                          color: theme.colorScheme.primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Harvest Forecast • ${forecast.currentPredictedGrams.toStringAsFixed(0)}g / head',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Est. harvest ${DateFormat('MMM d').format(forecast.estimatedHarvestDate)} (${forecast.daysRemaining} days left)',
                            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Details',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // 3. Cute Winding Biological Progression Map
            GrowthStageTimeline(
              batch: activeBatch,
              crop: activeCrop,
              forecast: forecast,
              currentDay: currentDay,
              onJumpToForecast: onOpenForecastTab,
            ),
            const SizedBox(height: 24),

            // 4. Quick-Action Tank Health Summary & Plant Health Check CTA
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: (!isConnected
                                  ? HydroSageTheme.statusWarning
                                  : isAllOptimal
                                      ? HydroSageTheme.statusOptimal
                                      : HydroSageTheme.statusWarning)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          !isConnected
                              ? Icons.sensors_off_rounded
                              : isAllOptimal
                                  ? Icons.verified_rounded
                                  : Icons.info_outline_rounded,
                          color: !isConnected
                              ? HydroSageTheme.statusWarning
                              : isAllOptimal
                                  ? HydroSageTheme.statusOptimal
                                  : HydroSageTheme.statusWarning,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tankSummary,
                              style: theme.textTheme.titleMedium?.copyWith(fontSize: 15.5),
                            ),
                            Text(
                              isConnected
                                  ? 'pH ${telemetryProvider.snapshot.ph.toStringAsFixed(1)} • EC ${telemetryProvider.snapshot.ec.toStringAsFixed(2)} mS/cm • ${telemetryProvider.snapshot.waterTempC.toStringAsFixed(1)} °C'
                                  : 'pH 0.0 • EC 0.00 • Water 0.0 °C (Not Connected)',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: onOpenTankStats,
                        child: const Text('Tank Stats'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: onOpenHealthCheck,
                      icon: const Icon(Icons.camera_alt_outlined, size: 20),
                      label: const Text(
                        'Open Plant Health Check',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddContainerDialog(BuildContext context) {
    final cropProvider = context.read<CropProvider>();
    final theme = Theme.of(context);
    final batchCtrl = TextEditingController(text: 'Batch ${cropProvider.batches.length + 1}');
    final channelCtrl = TextEditingController(
      text: 'NFT Channel ${String.fromCharCode(65 + cropProvider.batches.length)}',
    );
    String selectedCropId = 'lettuce';
    int startDay = 1;
    int plantCount = 12;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final crop = cropProvider.cropById(selectedCropId);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Add Planted Growth Container',
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 17)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: batchCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Batch Name (e.g. Batch 4)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: channelCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Channel / Container Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCropId,
                    decoration: const InputDecoration(
                      labelText: 'Planted Crop Variety',
                      border: OutlineInputBorder(),
                    ),
                    items: cropProvider.crops
                        .map((c) => DropdownMenuItem(value: c.id, child: Text(c.commonName)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() {
                          selectedCropId = val;
                          startDay = startDay.clamp(1, cropProvider.cropById(val).cycleDays);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Current Age: Day $startDay / ${crop.cycleDays}'),
                      Text('Plants: $plantCount heads'),
                    ],
                  ),
                  Slider(
                    value: startDay.toDouble(),
                    min: 1,
                    max: crop.cycleDays.toDouble(),
                    divisions: crop.cycleDays - 1,
                    onChanged: (v) => setModalState(() => startDay = v.round()),
                  ),
                  Slider(
                    value: plantCount.toDouble(),
                    min: 4,
                    max: 48,
                    divisions: 11,
                    onChanged: (v) => setModalState(() => plantCount = v.round()),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton(
                      onPressed: () {
                        cropProvider.addBatch(
                          batchName: batchCtrl.text,
                          channelLabel: channelCtrl.text,
                          cropId: selectedCropId,
                          currentDay: startDay,
                          plantCount: plantCount,
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text('Add Container Batch'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
