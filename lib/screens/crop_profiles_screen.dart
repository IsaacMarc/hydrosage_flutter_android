import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/crop_provider.dart';
import '../providers/telemetry_provider.dart';
import '../widgets/hydrosage_app_bar.dart';

enum _ForecastSectionTab { harvestForecast, cropProfiles }

/// Dedicated Growth & Yield Forecasting + 7 Leafy Greens Crop Profiles Screen.
class CropProfilesScreen extends StatefulWidget {
  const CropProfilesScreen({super.key});

  @override
  State<CropProfilesScreen> createState() => _CropProfilesScreenState();
}

class _CropProfilesScreenState extends State<CropProfilesScreen> {
  _ForecastSectionTab _activeTab = _ForecastSectionTab.harvestForecast;
  String? _inspectedCropId;

  @override
  Widget build(BuildContext context) {
    final cropProvider = context.watch<CropProvider>();
    final telemetryProvider = context.watch<TelemetryProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const HydroSageAppBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Mode Switcher: Harvest Forecast | 7 Crop Profiles
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<_ForecastSectionTab>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: _ForecastSectionTab.harvestForecast,
                    icon: Icon(Icons.auto_graph_rounded, size: 17),
                    label: Text('Harvest Forecast'),
                  ),
                  ButtonSegment(
                    value: _ForecastSectionTab.cropProfiles,
                    icon: Icon(Icons.eco_rounded, size: 17),
                    label: Text('7 Crop Profiles'),
                  ),
                ],
                selected: {_activeTab},
                onSelectionChanged: (sel) => setState(() => _activeTab = sel.first),
              ),
            ),
            const SizedBox(height: 16),
            if (_activeTab == _ForecastSectionTab.harvestForecast)
              _buildDetailedForecastView(context, cropProvider, telemetryProvider, theme)
            else
              _buildCropLibraryView(context, cropProvider, telemetryProvider, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedForecastView(
    BuildContext context,
    CropProvider cropProvider,
    TelemetryProvider telemetryProvider,
    ThemeData theme,
  ) {
    final batch = cropProvider.activeBatch;
    final crop = cropProvider.activeCrop;
    final currentDay = cropProvider.currentDay;
    final snap = telemetryProvider.snapshot;
    final forecast = cropProvider.buildForecastFor(
      crop,
      overrideDay: currentDay,
      ambientTempC: snap.airTempC,
    );
    final stage = cropProvider.currentStage;
    final prevDayGrams = currentDay > 1
        ? forecast.curve[(currentDay - 2).clamp(0, forecast.curve.length - 1)].predictedGrams
        : 4.0;
    final dailyGain = (forecast.currentPredictedGrams - prevDayGrams).clamp(0.4, 30.0);
    final totalBatchKg = (forecast.currentPredictedGrams * batch.plantCount) / 1000.0;
    final targetBatchKg = (crop.targetHarvestGrams * batch.plantCount) / 1000.0;
    final bool harvestReady = currentDay >= crop.cycleDays;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Batch Selector Row + Edit Batch Action
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Growth & Yield Forecast',
                style: theme.textTheme.titleLarge?.copyWith(fontSize: 22),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _showEditBatchDialog(context, cropProvider),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit Batch'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Detailed GDD thermal accumulation, expected fresh weight, and container harvest window.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),

        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cropProvider.batches.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final b = cropProvider.batches[idx];
              final c = cropProvider.cropById(b.cropId);
              final selected = b.id == batch.id;
              return ChoiceChip(
                label: Text(
                  '${b.batchName} (${c.commonName})',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                selected: selected,
                onSelected: (_) => cropProvider.selectBatch(b.id),
              );
            },
          ),
        ),
        const SizedBox(height: 14),

        // Hero Yield Forecast Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.primary.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${batch.batchName} • ${crop.commonName}',
                    style: TextStyle(
                      color: theme.colorScheme.onPrimary.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      harvestReady ? 'Harvest Ready!' : '${forecast.daysRemaining} Days Remaining',
                      style: TextStyle(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    forecast.currentPredictedGrams.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'g / plant',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Daily Gain',
                          style: TextStyle(
                            fontSize: 10,
                            color: theme.colorScheme.onPrimary.withValues(alpha: 0.78),
                          ),
                        ),
                        Text(
                          '+${dailyGain.toStringAsFixed(1)} g/day',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildHeroMetric(
                        theme,
                        'Est. Harvest Date',
                        DateFormat('MMM d, yyyy').format(forecast.estimatedHarvestDate),
                      ),
                    ),
                    Expanded(
                      child: _buildHeroMetric(
                        theme,
                        'Container (${batch.plantCount} heads)',
                        '${totalBatchKg.toStringAsFixed(2)} / ${targetBatchKg.toStringAsFixed(2)} kg',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Interactive Day Simulator Slider
        Container(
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Growth Day Simulator', style: theme.textTheme.titleMedium),
                  Text(
                    'Day $currentDay of ${crop.cycleDays} • Stage ${stage.index}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Slide to preview predicted weight, growth stage, and thermal accumulation across the cycle.',
                style: theme.textTheme.bodySmall,
              ),
              Slider(
                value: currentDay.toDouble(),
                min: 1,
                max: crop.cycleDays.toDouble(),
                divisions: crop.cycleDays - 1,
                onChanged: (v) => cropProvider.setCurrentDay(v.round()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Biomass S-Curve Chart (fl_chart)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Biomass Accumulation Curve (g/plant)', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Sigmoid S-curve calibrated by Growing Degree Days (GDD).',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) =>
                          FlLine(color: theme.dividerColor, strokeWidth: 1),
                    ),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (v, _) => Text(
                            '${v.toInt()}g',
                            style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 7,
                          getTitlesWidget: (v, _) => Text(
                            'D${v.toInt()}',
                            style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                          ),
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        isCurved: true,
                        color: theme.colorScheme.primary,
                        barWidth: 3.5,
                        dotData: FlDotData(
                          show: true,
                          checkToShowDot: (spot, _) => spot.x.round() == currentDay,
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          color: theme.colorScheme.primary.withValues(alpha: 0.14),
                        ),
                        spots: forecast.curve
                            .map((pt) => FlSpot(pt.day.toDouble(), pt.predictedGrams))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // GDD Thermal & Light Summary Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Thermal & Environmental Drivers', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('GDD Thermal Sum', style: theme.textTheme.bodySmall),
                  Text(
                    '${forecast.currentGdd.toStringAsFixed(0)} / ${forecast.targetGdd.toStringAsFixed(0)} °C·d',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: forecast.gddProgress,
                  minHeight: 8,
                  backgroundColor: theme.dividerColor,
                  valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildPresetTile(
                      context,
                      'Base Temp (T_base)',
                      '${crop.baseTempC.toStringAsFixed(1)} °C',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildPresetTile(
                      context,
                      'Air Temp Input',
                      snap.isConnected
                          ? '${snap.airTempC.toStringAsFixed(1)} °C (Live)'
                          : '${((crop.airTempMin + crop.airTempMax) / 2).toStringAsFixed(1)} °C (Target)',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildPresetTile(
                      context,
                      'Daily Light Target',
                      '${crop.lightHoursPerDay.toStringAsFixed(0)} hrs / day',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildPresetTile(
                      context,
                      'Target Weight',
                      '${crop.targetHarvestGrams.toStringAsFixed(0)} g / head',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Stage-by-Stage Weight Milestones
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Expected Weight by Growth Stage', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              ...crop.stages.map((s) {
                final endPt = forecast.curve[(s.endDay - 1).clamp(0, forecast.curve.length - 1)];
                final bool isReached = currentDay >= s.endDay;
                final bool isActive = currentDay >= s.startDay && currentDay <= s.endDay;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isActive
                        ? theme.colorScheme.primary.withValues(alpha: 0.1)
                        : theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isReached
                            ? Icons.check_circle_rounded
                            : isActive
                                ? Icons.timelapse_rounded
                                : Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color: isReached || isActive
                            ? theme.colorScheme.primary
                            : theme.textTheme.bodySmall?.color,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Stage ${s.index}: ${s.title}',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                            Text(s.dayRangeLabel, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      Text(
                        '~${endPt.predictedGrams.toStringAsFixed(0)} g',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          color: isReached || isActive
                              ? theme.colorScheme.primary
                              : theme.textTheme.bodyMedium?.color,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCropLibraryView(
    BuildContext context,
    CropProvider cropProvider,
    TelemetryProvider telemetryProvider,
    ThemeData theme,
  ) {
    final crops = cropProvider.crops;
    final inspectedCrop = crops.firstWhere(
      (c) => c.id == (_inspectedCropId ?? cropProvider.activeCrop.id),
      orElse: () => cropProvider.activeCrop,
    );
    final bool isActiveCrop = inspectedCrop.id == cropProvider.activeCrop.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('7 Leafy Greens Library', style: theme.textTheme.titleLarge?.copyWith(fontSize: 22)),
        const SizedBox(height: 4),
        Text(
          'Compare preset pH, EC, temperature, and cycle targets, or assign a crop to ${cropProvider.activeBatch.batchName}.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 14),

        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: crops.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final item = crops[idx];
              final selected = item.id == inspectedCrop.id;
              return ChoiceChip(
                avatar: Icon(item.icon, size: 16),
                label: Text(item.commonName,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                selected: selected,
                onSelected: (_) => setState(() => _inspectedCropId = item.id),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(18),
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          inspectedCrop.commonName,
                          style: theme.textTheme.titleLarge?.copyWith(fontSize: 20),
                        ),
                        Text(
                          inspectedCrop.botanicalName,
                          style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                  if (isActiveCrop)
                    OutlinedButton.icon(
                      onPressed: () => _showEditBatchDialog(
                        context,
                        cropProvider,
                        prefillCropId: inspectedCrop.id,
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: Text('Edit ${cropProvider.activeBatch.batchName}'),
                    )
                  else
                    FilledButton.icon(
                      onPressed: () => _showEditBatchDialog(
                        context,
                        cropProvider,
                        prefillCropId: inspectedCrop.id,
                      ),
                      icon: const Icon(Icons.edit_note_rounded, size: 18),
                      label: const Text('Setup / Edit Batch'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(inspectedCrop.summary, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildPresetTile(context, 'Ideal pH', inspectedCrop.phRangeLabel),
                  _buildPresetTile(context, 'Ideal EC', inspectedCrop.ecRangeLabel),
                  _buildPresetTile(context, 'Water Temp', inspectedCrop.waterTempRangeLabel),
                  _buildPresetTile(context, 'Air Temp', inspectedCrop.airTempRangeLabel),
                  _buildPresetTile(context, 'Cycle Length', '${inspectedCrop.cycleDays} days'),
                  _buildPresetTile(context, 'Target Yield',
                      '${inspectedCrop.targetHarvestGrams.toStringAsFixed(0)} g / head'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('All Preset Crops', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        ...crops.map((c) {
          final isPicked = c.id == inspectedCrop.id;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: isPicked
                  ? theme.colorScheme.primary.withValues(alpha: 0.09)
                  : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isPicked ? theme.colorScheme.primary : theme.dividerColor,
              ),
            ),
            child: ListTile(
              leading: Icon(c.icon, color: theme.colorScheme.primary),
              title: Text(c.commonName, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                'pH ${c.phRangeLabel} • EC ${c.ecRangeLabel} • ${c.cycleDays}d',
                style: theme.textTheme.bodySmall,
              ),
              trailing: Text(
                '${c.targetHarvestGrams.toStringAsFixed(0)}g',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                ),
              ),
              onTap: () => setState(() => _inspectedCropId = c.id),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildHeroMetric(ThemeData theme, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            color: theme.colorScheme.onPrimary.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildPresetTile(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: theme.textTheme.bodySmall?.copyWith(fontSize: 11)),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, fontSize: 12.5),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _showEditBatchDialog(
    BuildContext context,
    CropProvider cropProvider, {
    String? prefillCropId,
  }) {
    final activeBatch = cropProvider.activeBatch;
    final theme = Theme.of(context);
    final batchNameCtrl = TextEditingController(text: activeBatch.batchName);
    final channelCtrl = TextEditingController(text: activeBatch.channelLabel);
    String selectedCropId = prefillCropId ?? activeBatch.cropId;
    int editedDay = activeBatch.currentDay;
    int editedPlants = activeBatch.plantCount;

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
            final clampedDay = editedDay.clamp(1, crop.cycleDays);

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
                  Text(
                    'Edit Container Batch Contents',
                    style: theme.textTheme.titleMedium?.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Modify batch details below or save as a separate new container.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: batchNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Batch Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: channelCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Channel / Container Label',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCropId,
                    decoration: const InputDecoration(
                      labelText: 'Crop Variety',
                      border: OutlineInputBorder(),
                    ),
                    items: cropProvider.crops
                        .map((c) => DropdownMenuItem(value: c.id, child: Text(c.commonName)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() {
                          selectedCropId = val;
                          editedDay = editedDay.clamp(1, cropProvider.cropById(val).cycleDays);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Growth Day: $clampedDay / ${crop.cycleDays}'),
                      Text('Plants: $editedPlants heads'),
                    ],
                  ),
                  Slider(
                    value: clampedDay.toDouble(),
                    min: 1,
                    max: crop.cycleDays.toDouble(),
                    divisions: crop.cycleDays - 1,
                    onChanged: (v) => setModalState(() => editedDay = v.round()),
                  ),
                  Slider(
                    value: editedPlants.toDouble(),
                    min: 4,
                    max: 48,
                    divisions: 11,
                    onChanged: (v) => setModalState(() => editedPlants = v.round()),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            cropProvider.addBatch(
                              batchName: batchNameCtrl.text == activeBatch.batchName
                                  ? 'Batch ${cropProvider.batches.length + 1}'
                                  : batchNameCtrl.text,
                              channelLabel: channelCtrl.text,
                              cropId: selectedCropId,
                              currentDay: clampedDay,
                              plantCount: editedPlants,
                            );
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Added new batch with ${crop.commonName}.'),
                              ),
                            );
                          },
                          child: const Text('Save as New'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            cropProvider.updateBatch(
                              batchId: activeBatch.id,
                              batchName: batchNameCtrl.text,
                              channelLabel: channelCtrl.text,
                              cropId: selectedCropId,
                              currentDay: clampedDay,
                              plantCount: editedPlants,
                            );
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Updated ${batchNameCtrl.text.trim()}.'),
                              ),
                            );
                          },
                          child: const Text('Update Batch'),
                        ),
                      ),
                    ],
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
