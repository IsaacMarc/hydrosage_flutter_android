import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/control_models.dart';
import '../providers/controls_provider.dart';
import '../providers/crop_provider.dart';
import '../providers/telemetry_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/hydrosage_app_bar.dart';

/// Module 4: System Controls & Automation Screen
class SystemControlsScreen extends StatelessWidget {
  final VoidCallback onOpenCropsTab;

  const SystemControlsScreen({super.key, required this.onOpenCropsTab});

  Future<void> _confirmAndDose(BuildContext context, DosingPumpType pump) async {
    final controls = context.read<ControlsProvider>();
    final telemetry = context.read<TelemetryProvider>();
    final theme = Theme.of(context);
    double doseVolume = 2.5;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: theme.colorScheme.surface,
              title: Text('Confirm ${pump.label} Dose'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pump.helperDescription, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 14),
                  Text(
                    'Dose Amount: ${doseVolume.toStringAsFixed(1)} mL',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Slider(
                    value: doseVolume,
                    min: 1.0,
                    max: 10.0,
                    divisions: 18,
                    onChanged: (v) => setDialogState(() => doseVolume = v),
                  ),
                  Text(
                    'Safety check: Mixing delay (30s) will activate immediately after dosing.',
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Dispense Now'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final msg = await controls.triggerManualDose(
      pump: pump,
      volumeMl: doseVolume,
      telemetryProvider: telemetry,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _pickLedTime(BuildContext context, bool isOnTime) async {
    final controls = context.read<ControlsProvider>();
    final initial = isOnTime ? controls.ledOnTime : controls.ledOffTime;
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    if (isOnTime) {
      controls.updateLedSchedule(picked, controls.ledOffTime);
    } else {
      controls.updateLedSchedule(controls.ledOnTime, picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controls = context.watch<ControlsProvider>();
    final crop = context.watch<CropProvider>().activeCrop;
    final telemetry = context.watch<TelemetryProvider>();
    final theme = Theme.of(context);
    final bool isSensorConnected = telemetry.snapshot.isConnected;
    final bool lowWater = isSensorConnected && telemetry.snapshot.reservoirLevelPct < 20.0;

    return Scaffold(
      appBar: HydroSageAppBar(onOpenCropsTab: onOpenCropsTab),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('System Controls', style: theme.textTheme.titleLarge?.copyWith(fontSize: 22)),
            const SizedBox(height: 4),
            Text(
              'Manage automated Fuzzy-PID dosing, safety interlocks, and grow-light schedules.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),

            // Mamdani Fuzzy-PID Auto Mode Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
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
                              'Mamdani Fuzzy-PID Auto Mode',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Automatically keeps pH and EC inside ${crop.commonName} targets.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: controls.fuzzyPidAutoEnabled,
                        onChanged: controls.toggleFuzzyPidAuto,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Active pH Target',
                                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11)),
                              Text(
                                crop.phRangeLabel,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Active EC Target',
                                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11)),
                              Text(
                                crop.ecRangeLabel,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Safety Interlocks Panel
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Safety Interlocks', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 10),
                  _buildInterlockRow(
                    context,
                    label: 'Hourly Dosing Volume Cap',
                    value:
                        '${controls.dosedLastHourMl.toStringAsFixed(1)} / ${controls.hourlyVolumeCapMl.toStringAsFixed(0)} mL used',
                    isSafe: controls.remainingHourlyCapMl > 2.0,
                  ),
                  const SizedBox(height: 8),
                  _buildInterlockRow(
                    context,
                    label: 'Mixing Delay Countdown',
                    value: controls.isMixingLockActive
                        ? '${controls.mixingCountdownSec}s waiting'
                        : 'Ready for dosing',
                    isSafe: !controls.isMixingLockActive,
                  ),
                  const SizedBox(height: 8),
                  _buildInterlockRow(
                    context,
                    label: 'Low-Water Cutoff (>20%)',
                    value: !isSensorConnected
                        ? 'Not Connected (0%)'
                        : lowWater
                            ? 'Cutoff Active (${telemetry.snapshot.reservoirLevelPct.toStringAsFixed(0)}%)'
                            : 'OK (${telemetry.snapshot.reservoirLevelPct.toStringAsFixed(0)}% full)',
                    isSafe: isSensorConnected && !lowWater,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Manual Pump Dosing Buttons
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Manual Pump Dosing', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'All manual doses require confirmation and honor tank safety locks.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2.35,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: DosingPumpType.values.map((pump) {
                      return OutlinedButton.icon(
                        onPressed: () => _confirmAndDose(context, pump),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.water_drop_outlined, size: 18),
                        label: Text(
                          pump.label,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // LED Grow-Light Schedule Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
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
                            Text('LED Grow Lights', style: theme.textTheme.titleMedium),
                            Text(
                              'Recommended for ${crop.commonName}: ${crop.lightHoursPerDay.toStringAsFixed(0)} hrs/day',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: controls.ledManualOn,
                        onChanged: controls.toggleLedPower,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickLedTime(context, true),
                          icon: const Icon(Icons.wb_sunny_outlined, size: 18),
                          label: Text('On: ${controls.ledOnTime.format(context)}'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickLedTime(context, false),
                          icon: const Icon(Icons.nights_stay_outlined, size: 18),
                          label: Text('Off: ${controls.ledOffTime.format(context)}'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Recent Pump Log
            if (controls.recentLogs.isNotEmpty) ...[
              Text('Recent Dosing Activity', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              ...controls.recentLogs.take(4).map((log) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${log.pump.label} • +${log.volumeMl.toStringAsFixed(1)} mL',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${log.source} • ${DateFormat('h:mm a').format(log.timestamp)}',
                          style: theme.textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInterlockRow(
    BuildContext context, {
    required String label,
    required String value,
    required bool isSafe,
  }) {
    final theme = Theme.of(context);
    final color = isSafe ? HydroSageTheme.statusOptimal : HydroSageTheme.statusWarning;
    return Row(
      children: [
        Icon(isSafe ? Icons.check_circle_outline : Icons.hourglass_bottom_rounded,
            size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13))),
        Text(
          value,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: color),
        ),
      ],
    );
  }
}
