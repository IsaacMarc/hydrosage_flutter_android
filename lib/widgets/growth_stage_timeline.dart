import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/crop_profile.dart';
import '../theme/app_theme.dart';

/// Represents an interactive circular station along the winding plant progression path.
class _MapStation {
  final int stepNumber;
  final String shortLabel;
  final String title;
  final String dayRange;
  final IconData icon;
  final bool isCompleted;
  final bool isCurrent;
  final bool isMilestoneCheck;
  final double alignmentOffset; // -1.0 (left) .. 0.0 (center) .. +1.0 (right)
  final String targetSummary;
  final String careTip;
  final String whatIsHappening;
  final List<String> checklist;

  const _MapStation({
    required this.stepNumber,
    required this.shortLabel,
    required this.title,
    required this.dayRange,
    required this.icon,
    required this.isCompleted,
    required this.isCurrent,
    this.isMilestoneCheck = false,
    required this.alignmentOffset,
    required this.targetSummary,
    required this.careTip,
    required this.whatIsHappening,
    required this.checklist,
  });
}

/// Cute winding Duolingo-inspired biological progression map (no streaks/XP/gems/mascots).
/// Tapping any node opens a friendly bottom sheet explaining that stage's contents and care guide.
class GrowthStageTimeline extends StatelessWidget {
  final GrowthContainerBatch batch;
  final LeafyCropProfile crop;
  final CropHarvestForecast forecast;
  final int currentDay;
  final VoidCallback? onJumpToForecast;

  const GrowthStageTimeline({
    super.key,
    required this.batch,
    required this.crop,
    required this.forecast,
    required this.currentDay,
    this.onJumpToForecast,
  });

  List<_MapStation> _buildStations() {
    final s1 = crop.stages[0];
    final s2 = crop.stages[1];
    final s3 = crop.stages[2];
    final s4 = crop.stages[3];

    final int midRootCheckDay = s1.endDay;
    final int canopyCheckDay = s2.endDay;

    return [
      _MapStation(
        stepNumber: 1,
        shortLabel: 'Seedling',
        title: 'Stage 1: ${s1.title}',
        dayRange: s1.dayRangeLabel,
        icon: Icons.spa_rounded,
        isCompleted: currentDay > s1.endDay,
        isCurrent: currentDay >= s1.startDay && currentDay <= s1.endDay,
        alignmentOffset: 0.0,
        targetSummary: s1.targetSummary,
        careTip: s1.careTip,
        whatIsHappening:
            'Your young ${crop.commonName} seedlings are recovering from transplant and growing crisp white roots down into the flowing water.',
        checklist: [
          'Keep net cups damp and check water pump flow.',
          'Keep nutrient strength gentle (EC 0.8–1.1 mS/cm).',
          'Keep water pH between ${crop.phRangeLabel}.',
        ],
      ),
      _MapStation(
        stepNumber: 2,
        shortLabel: 'Root Check',
        title: 'Milestone: White Root Check',
        dayRange: 'Around Day $midRootCheckDay',
        icon: Icons.water_drop_rounded,
        isCompleted: currentDay > midRootCheckDay,
        isCurrent: false,
        isMilestoneCheck: true,
        alignmentOffset: 0.55,
        targetSummary: 'Healthy roots look bright white or cream',
        careTip: 'Quick peek under the lid: healthy roots look bright white and fuzzy, never slimy brown.',
        whatIsHappening:
            'Roots have anchored into the NFT channel and are drinking oxygenated water steadily.',
        checklist: [
          'Confirm roots touch the thin film of water.',
          'Check air stone / oxygenation bubbles in the tank.',
          'Top up reservoir with clean water if low.',
        ],
      ),
      _MapStation(
        stepNumber: 3,
        shortLabel: 'Early Leaf',
        title: 'Stage 2: ${s2.title}',
        dayRange: s2.dayRangeLabel,
        icon: Icons.eco_rounded,
        isCompleted: currentDay > s2.endDay,
        isCurrent: currentDay >= s2.startDay && currentDay <= s2.endDay,
        alignmentOffset: 0.25,
        targetSummary: s2.targetSummary,
        careTip: s2.careTip,
        whatIsHappening:
            'True ${crop.commonName} leaves are opening wider every morning to soak up grow light.',
        checklist: [
          'Keep grow lights on ${crop.lightHoursPerDay.toStringAsFixed(0)} hours/day.',
          'Raise EC smoothly to ${crop.ecRangeLabel}.',
          'Keep water temperature cool (${crop.waterTempRangeLabel}).',
        ],
      ),
      _MapStation(
        stepNumber: 4,
        shortLabel: 'Water Check',
        title: 'Milestone: Mid-Cycle Refresh',
        dayRange: 'Around Day $canopyCheckDay',
        icon: Icons.science_rounded,
        isCompleted: currentDay > canopyCheckDay,
        isCurrent: false,
        isMilestoneCheck: true,
        alignmentOffset: -0.45,
        targetSummary: 'pH ${crop.phRangeLabel} • EC ${crop.ecRangeLabel}',
        careTip: 'As plants drink more, check tank pH and EC so nutrients stay balanced.',
        whatIsHappening:
            'Your plants are entering their fastest growth phase and will consume nutrients noticeably faster.',
        checklist: [
          'Check pH and nudge back into ${crop.phRangeLabel} if needed.',
          'Inspect leaves for any early pale yellow spots.',
          'Turn on gentle airflow across the tray.',
        ],
      ),
      _MapStation(
        stepNumber: 5,
        shortLabel: 'Canopy Surge',
        title: 'Stage 3: ${s3.title}',
        dayRange: s3.dayRangeLabel,
        icon: Icons.wb_sunny_rounded,
        isCompleted: currentDay > s3.endDay,
        isCurrent: currentDay >= s3.startDay && currentDay <= s3.endDay,
        alignmentOffset: -0.15,
        targetSummary: s3.targetSummary,
        careTip: s3.careTip,
        whatIsHappening:
            'Peak growth sprint! Stems thicken and leaf rosettes fill out rapidly toward final size.',
        checklist: [
          'Keep gentle fan breeze moving over leaf tips to prevent tipburn.',
          'Keep humidity around ${crop.humidityMin.toStringAsFixed(0)}–${crop.humidityMax.toStringAsFixed(0)}%.',
          'Run a quick Plant Health Check photo scan if any leaf edges curl.',
        ],
      ),
      _MapStation(
        stepNumber: 6,
        shortLabel: 'Harvest',
        title: 'Stage 4: ${s4.title}',
        dayRange: s4.dayRangeLabel,
        icon: Icons.shopping_basket_rounded,
        isCompleted: currentDay >= crop.cycleDays,
        isCurrent: currentDay >= s4.startDay && currentDay <= s4.endDay,
        alignmentOffset: 0.35,
        targetSummary:
            'Est. ${DateFormat('MMM d').format(forecast.estimatedHarvestDate)} • ${crop.targetHarvestGrams.toStringAsFixed(0)} g/plant',
        careTip: s4.careTip,
        whatIsHappening:
            'Crisp, full-bodied heads ready to enjoy! Harvesting early in the day keeps leaves crunchiest.',
        checklist: [
          'Pick in the morning for best crunch and sweetness.',
          'Rinse net cups and sanitize channel before starting the next batch.',
          'Estimated tray yield: ${(crop.targetHarvestGrams * batch.plantCount / 1000).toStringAsFixed(2)} kg total.',
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stations = _buildStations();
    final activeStage = stations.firstWhere(
      (s) => s.isCurrent,
      orElse: () => stations.last,
    );

    const double rowHeight = 112.0;
    final double totalHeight = stations.length * rowHeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Cute Unit / Stage Banner Header (inspired by uploaded layout)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.primary.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${batch.batchName.toUpperCase()} • ${activeStage.dayRange.toUpperCase()}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: theme.colorScheme.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      activeStage.title,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () => _showStationSheet(context, activeStage),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: theme.colorScheme.onPrimary.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Icon(
                    Icons.menu_book_rounded,
                    color: theme.colorScheme.onPrimary,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Tap any step bubble on the map to see care tips & targets',
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
          ),
        ),
        const SizedBox(height: 8),

        // Winding S-Curve Map Area
        LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double maxShift = (width * 0.25).clamp(40.0, 96.0);

            return SizedBox(
              height: totalHeight,
              width: width,
              child: Stack(
                children: [
                  // Curved Connecting Path Behind Circles
                  CustomPaint(
                    size: Size(width, totalHeight),
                    painter: _WindingPathPainter(
                      stations: stations,
                      rowHeight: rowHeight,
                      maxShift: maxShift,
                      completedColor: theme.colorScheme.primary.withValues(alpha: 0.6),
                      upcomingColor: theme.dividerColor,
                    ),
                  ),

                  // Clickable 3D-Style Circular Step Nodes
                  ...List.generate(stations.length, (i) {
                    final st = stations[i];
                    final double centerX = (width / 2) + (st.alignmentOffset * maxShift);
                    final double centerY = (i * rowHeight) + (rowHeight / 2) - 8;
                    final double diameter = st.isMilestoneCheck ? 66.0 : 76.0;

                    final Color baseColor;
                    final Color lipColor;
                    final Color iconColor;

                    if (st.isCurrent) {
                      baseColor = theme.colorScheme.primary;
                      lipColor = const Color(0xFF14532D);
                      iconColor = theme.colorScheme.onPrimary;
                    } else if (st.isCompleted) {
                      baseColor = HydroSageTheme.statusOptimal;
                      lipColor = const Color(0xFF15803D);
                      iconColor = Colors.white;
                    } else if (st.isMilestoneCheck) {
                      baseColor = theme.colorScheme.surface;
                      lipColor = theme.dividerColor;
                      iconColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
                    } else {
                      baseColor = theme.colorScheme.surface;
                      lipColor = theme.dividerColor;
                      iconColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
                    }

                    // Place label pill cleanly to left or right depending on node side
                    final bool labelOnRight = st.alignmentOffset <= 0.1;

                    return Positioned(
                      left: centerX - (diameter / 2),
                      top: centerY - (diameter / 2),
                      child: GestureDetector(
                        onTap: () => _showStationSheet(context, st),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: [
                                if (st.isCurrent)
                                  Container(
                                    width: diameter + 18,
                                    height: diameter + 18,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: theme.colorScheme.primary.withValues(alpha: 0.45),
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                // Raised 3D-lip circular button
                                Container(
                                  width: diameter,
                                  height: diameter,
                                  decoration: BoxDecoration(
                                    color: lipColor,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.14),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: baseColor,
                                      shape: BoxShape.circle,
                                      border: !st.isCompleted && !st.isCurrent
                                          ? Border.all(color: theme.dividerColor, width: 1.5)
                                          : null,
                                    ),
                                    child: Center(
                                      child: Icon(
                                        st.isCompleted ? Icons.check_rounded : st.icon,
                                        size: st.isMilestoneCheck ? 26 : 30,
                                        color: iconColor,
                                      ),
                                    ),
                                  ),
                                ),
                                if (st.isCurrent)
                                  Positioned(
                                    top: -12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.surface,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                            color: theme.colorScheme.primary, width: 1.5),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.08),
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        'NOW',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  bottom: -20,
                                  left: labelOnRight ? diameter * 0.1 : null,
                                  right: labelOnRight ? null : diameter * 0.1,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.surface.withValues(alpha: 0.92),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: theme.dividerColor),
                                    ),
                                    child: Text(
                                      st.shortLabel,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  void _showStationSheet(BuildContext context, _MapStation station) {
    final theme = Theme.of(context);
    final Color statusColor = station.isCurrent
        ? theme.colorScheme.primary
        : station.isCompleted
            ? HydroSageTheme.statusOptimal
            : theme.textTheme.bodySmall?.color ?? Colors.grey;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.dividerColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(station.icon, color: statusColor, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            station.title,
                            style: theme.textTheme.titleMedium?.copyWith(fontSize: 17),
                          ),
                          Text(
                            '${station.dayRange} • ${station.isCurrent ? "Current Stage" : station.isCompleted ? "Completed" : "Upcoming"}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    station.targetSummary,
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'What is happening now',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  station.whatIsHappening,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
                const SizedBox(height: 12),
                Text(
                  'Beginner Care Checklist',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                ...station.checklist.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check_circle_outline_rounded,
                            size: 16, color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item,
                            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (onJumpToForecast != null)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            onJumpToForecast!();
                          },
                          child: const Text('See Full Forecast'),
                        ),
                      ),
                    if (onJumpToForecast != null) const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Got It'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WindingPathPainter extends CustomPainter {
  final List<_MapStation> stations;
  final double rowHeight;
  final double maxShift;
  final Color completedColor;
  final Color upcomingColor;

  _WindingPathPainter({
    required this.stations,
    required this.rowHeight,
    required this.maxShift,
    required this.completedColor,
    required this.upcomingColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (stations.length < 2) return;

    for (int i = 0; i < stations.length - 1; i++) {
      final a = stations[i];
      final b = stations[i + 1];

      final p1 = Offset(
        (size.width / 2) + (a.alignmentOffset * maxShift),
        (i * rowHeight) + (rowHeight / 2) - 8,
      );
      final p2 = Offset(
        (size.width / 2) + (b.alignmentOffset * maxShift),
        ((i + 1) * rowHeight) + (rowHeight / 2) - 8,
      );

      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..cubicTo(
          p1.dx,
          (p1.dy + p2.dy) / 2,
          p2.dx,
          (p1.dy + p2.dy) / 2,
          p2.dx,
          p2.dy,
        );

      final paint = Paint()
        ..color = a.isCompleted ? completedColor : upcomingColor
        ..strokeWidth = 6.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      // Draw gentle dashed segments along each curve
      for (final metric in path.computeMetrics()) {
        double dist = 0.0;
        const double dashLen = 10.0;
        const double gapLen = 8.0;
        while (dist < metric.length) {
          final double end = math.min(dist + dashLen, metric.length);
          canvas.drawPath(metric.extractPath(dist, end), paint);
          dist += dashLen + gapLen;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WindingPathPainter oldDelegate) {
    return oldDelegate.stations != stations ||
        oldDelegate.completedColor != completedColor ||
        oldDelegate.upcomingColor != upcomingColor;
  }
}
