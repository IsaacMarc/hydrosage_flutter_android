import 'package:flutter/material.dart';
import '../models/telemetry_models.dart';
import '../theme/app_theme.dart';

/// Clean, beginner-friendly sensor card showing reading, plain-English status badge,
/// and target range progress bar (or 0 / Not Connected when offline).
class SensorStatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String readingText;
  final String targetRangeText;
  final double progressFraction;
  final SensorHealthStatus status;

  const SensorStatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.readingText,
    required this.targetRangeText,
    required this.progressFraction,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color statusColor;
    switch (status) {
      case SensorHealthStatus.notConnected:
        statusColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
        break;
      case SensorHealthStatus.optimal:
        statusColor = HydroSageTheme.statusOptimal;
        break;
      case SensorHealthStatus.slightlyHigh:
        statusColor = HydroSageTheme.statusWarning;
        break;
      case SensorHealthStatus.needsAttention:
        statusColor = HydroSageTheme.statusAlert;
        break;
    }

    final bool isDisconnected = status == SensorHealthStatus.notConnected;

    return Container(
      padding: const EdgeInsets.all(14),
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
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: statusColor),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status.label,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            readingText,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: isDisconnected ? theme.textTheme.bodySmall?.color : null,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: isDisconnected ? 0.0 : progressFraction.clamp(0.05, 1.0),
              minHeight: 6,
              backgroundColor: theme.dividerColor,
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Target: $targetRangeText',
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
