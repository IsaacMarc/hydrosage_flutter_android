import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/crop_provider.dart';
import '../providers/telemetry_provider.dart';
import '../services/mqtt_service.dart';
import '../theme/app_theme.dart';
import '../widgets/hydrosage_app_bar.dart';
import '../widgets/sensor_stat_card.dart';

/// Module 3: Tank Stats & Telemetry Dashboard
/// Displays real connected sensor readings, or 0 / Not Connected when no hardware is linked.
class TankStatsScreen extends StatefulWidget {
  final VoidCallback onOpenForecastTab;

  const TankStatsScreen({super.key, required this.onOpenForecastTab});

  @override
  State<TankStatsScreen> createState() => _TankStatsScreenState();
}

class _TankStatsScreenState extends State<TankStatsScreen> {
  String _selectedTrendMetric = 'pH';

  @override
  Widget build(BuildContext context) {
    final telemetry = context.watch<TelemetryProvider>();
    final mqtt = context.watch<MqttTelemetryService>();
    final crop = context.watch<CropProvider>().activeCrop;
    final snap = telemetry.snapshot;
    final bool isConnected = snap.isConnected;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: HydroSageAppBar(onOpenCropsTab: widget.onOpenForecastTab),
      body: RefreshIndicator(
        onRefresh: telemetry.refreshTelemetry,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tank Stats & Telemetry',
                            style: theme.textTheme.titleLarge?.copyWith(fontSize: 22)),
                        const SizedBox(height: 2),
                        Text(
                          isConnected
                              ? 'Live hardware sensors streaming'
                              : 'Not Connected • Showing 0 until controller links',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Check Sensor Connection',
                    onPressed: telemetry.isLoading ? null : telemetry.refreshTelemetry,
                    icon: telemetry.isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Honest Connection Banner
              if (!isConnected)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: HydroSageTheme.statusWarning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: HydroSageTheme.statusWarning.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.sensors_off_rounded,
                          color: HydroSageTheme.statusWarning, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tank Sensors Not Connected',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: HydroSageTheme.statusWarning,
                              ),
                            ),
                            Text(
                              'MQTT: ${mqtt.statusLabel}. Values stay at 0 until live sensor data arrives.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // 2-Column Sensor Grid (6 core sensors)
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.98,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  SensorStatCard(
                    icon: Icons.science_outlined,
                    title: 'Water Acidity (pH)',
                    readingText: isConnected ? snap.ph.toStringAsFixed(2) : '0.00',
                    targetRangeText: crop.phRangeLabel,
                    progressFraction: isConnected ? (snap.ph - 4.5) / 3.5 : 0.0,
                    status: telemetry.evaluateRange(snap.ph, crop.phMin, crop.phMax),
                  ),
                  SensorStatCard(
                    icon: Icons.bolt_rounded,
                    title: 'Nutrient Strength (EC)',
                    readingText: isConnected ? '${snap.ec.toStringAsFixed(2)} mS' : '0.00 mS',
                    targetRangeText: crop.ecRangeLabel,
                    progressFraction: isConnected ? snap.ec / 3.0 : 0.0,
                    status: telemetry.evaluateRange(snap.ec, crop.ecMin, crop.ecMax),
                  ),
                  SensorStatCard(
                    icon: Icons.water_drop_outlined,
                    title: 'Water Temp',
                    readingText: isConnected ? '${snap.waterTempC.toStringAsFixed(1)} °C' : '0.0 °C',
                    targetRangeText: crop.waterTempRangeLabel,
                    progressFraction: isConnected ? (snap.waterTempC - 12.0) / 18.0 : 0.0,
                    status: telemetry.evaluateRange(
                      snap.waterTempC,
                      crop.waterTempMin,
                      crop.waterTempMax,
                      softMargin: 2.0,
                    ),
                  ),
                  SensorStatCard(
                    icon: Icons.thermostat_outlined,
                    title: 'Air Temp',
                    readingText: isConnected ? '${snap.airTempC.toStringAsFixed(1)} °C' : '0.0 °C',
                    targetRangeText: crop.airTempRangeLabel,
                    progressFraction: isConnected ? (snap.airTempC - 12.0) / 22.0 : 0.0,
                    status: telemetry.evaluateRange(
                      snap.airTempC,
                      crop.airTempMin,
                      crop.airTempMax,
                      softMargin: 2.5,
                    ),
                  ),
                  SensorStatCard(
                    icon: Icons.air_rounded,
                    title: 'Room Humidity',
                    readingText: isConnected ? '${snap.humidityPct.toStringAsFixed(0)} %' : '0 %',
                    targetRangeText:
                        '${crop.humidityMin.toStringAsFixed(0)}–${crop.humidityMax.toStringAsFixed(0)} %',
                    progressFraction: isConnected ? snap.humidityPct / 100.0 : 0.0,
                    status: telemetry.evaluateRange(
                      snap.humidityPct,
                      crop.humidityMin,
                      crop.humidityMax,
                      softMargin: 8.0,
                    ),
                  ),
                  SensorStatCard(
                    icon: Icons.waves_rounded,
                    title: 'Reservoir Level',
                    readingText:
                        isConnected ? '${snap.reservoirLevelPct.toStringAsFixed(0)} %' : '0 %',
                    targetRangeText: '50 – 100 %',
                    progressFraction: isConnected ? snap.reservoirLevelPct / 100.0 : 0.0,
                    status: telemetry.evaluateReservoir(snap.reservoirLevelPct),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 24-Hour Sensor Trend Line Chart (fl_chart)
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
                    Text('24-Hour Trend', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['pH', 'EC', 'Water Temp', 'Humidity'].map((metric) {
                        final selected = _selectedTrendMetric == metric;
                        return ChoiceChip(
                          label: Text(metric, style: const TextStyle(fontSize: 11.5)),
                          selected: selected,
                          onSelected: (_) => setState(() => _selectedTrendMetric = metric),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    if (!isConnected || snap.history24h.isEmpty)
                      Container(
                        height: 170,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: theme.scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.show_chart_rounded,
                                size: 36, color: theme.textTheme.bodySmall?.color),
                            const SizedBox(height: 8),
                            Text(
                              'No live telemetry history yet',
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Connect your ESP32 / FastAPI sensor feed to plot 24h trends.',
                              style: theme.textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    else
                      SizedBox(
                        height: 190,
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              getDrawingHorizontalLine: (v) => FlLine(
                                color: theme.dividerColor,
                                strokeWidth: 1,
                              ),
                            ),
                            titlesData: FlTitlesData(
                              rightTitles:
                                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles:
                                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 38,
                                  getTitlesWidget: (val, _) => Text(
                                    val.toStringAsFixed(1),
                                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                                  ),
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: 6,
                                  getTitlesWidget: (val, _) => Text(
                                    val == 0 ? 'Now' : '${val.toInt()}h',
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
                                barWidth: 3,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: theme.colorScheme.primary.withValues(alpha: 0.14),
                                ),
                                spots: snap.history24h.map((pt) {
                                  final double y;
                                  switch (_selectedTrendMetric) {
                                    case 'EC':
                                      y = pt.ec;
                                      break;
                                    case 'Water Temp':
                                      y = pt.waterTempC;
                                      break;
                                    case 'Humidity':
                                      y = pt.humidityPct;
                                      break;
                                    default:
                                      y = pt.ph;
                                  }
                                  return FlSpot(pt.hourOffset.toDouble(), y);
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
