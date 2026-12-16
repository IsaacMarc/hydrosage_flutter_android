import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/crop_provider.dart';
import '../providers/theme_provider.dart';
import '../services/api_client.dart';
import '../services/mqtt_service.dart';

/// Shared HydroSage Top App Bar featuring high-contrast solid colors:
/// - Bold Quicksand "HydroSage" branding
/// - Active container/crop pill (e.g., "Batch 1 • Bok Choy (D18/30)")
/// - Direct Light / Dark Mode toggle switch
/// - Hardware / Backend connection settings button
class HydroSageAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onOpenCropsTab;

  const HydroSageAppBar({super.key, this.onOpenCropsTab});

  @override
  Size get preferredSize => const Size.fromHeight(66);

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final cropProvider = context.watch<CropProvider>();
    final activeBatch = cropProvider.activeBatch;
    final activeCrop = cropProvider.activeCrop;
    final theme = Theme.of(context);
    final isDark = themeProvider.isDarkMode;

    return AppBar(
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 16,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: theme.dividerColor),
      ),
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.eco_rounded,
              color: theme.colorScheme.onPrimary,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'HydroSage',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    letterSpacing: -0.3,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                GestureDetector(
                  onTap: () => _showQuickBatchSwitcher(context),
                  child: Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            '${activeBatch.batchName} • ${activeCrop.commonName} (D${cropProvider.currentDay}/${activeCrop.cycleDays})',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 14,
                          color: theme.colorScheme.onPrimary,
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
      actions: [
        IconButton(
          tooltip: 'Connection & Broker Settings',
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              shape: BoxShape.circle,
              border: Border.all(color: theme.dividerColor, width: 1.2),
            ),
            child: Icon(
              Icons.wifi_tethering_rounded,
              size: 18,
              color: theme.colorScheme.onSurface,
            ),
          ),
          onPressed: () => _showConnectionSheet(context),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: InkWell(
            onTap: themeProvider.toggleTheme,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: theme.colorScheme.primary, width: 1.2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isDark ? 'Dark' : 'Light',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showQuickBatchSwitcher(BuildContext context) {
    final cropProvider = context.read<CropProvider>();
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Switch Growth Container Batch',
                  style: theme.textTheme.titleMedium?.copyWith(fontSize: 17),
                ),
                const SizedBox(height: 4),
                Text(
                  'Select a planted container channel to view its progression map and crop targets.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: cropProvider.batches.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final batch = cropProvider.batches[idx];
                      final crop = cropProvider.cropById(batch.cropId);
                      final stage = cropProvider.stageForBatch(batch);
                      final isSelected = batch.id == cropProvider.activeBatch.id;
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isSelected ? theme.colorScheme.primary : theme.dividerColor,
                          ),
                        ),
                        tileColor: isSelected ? theme.colorScheme.primary : null,
                        leading: Icon(
                          crop.icon,
                          color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.primary,
                        ),
                        title: Text(
                          '${batch.batchName} • ${crop.commonName}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: isSelected ? theme.colorScheme.onPrimary : null,
                          ),
                        ),
                        subtitle: Text(
                          '${batch.channelLabel} • Stage ${stage.index} (Day ${batch.currentDay}/${crop.cycleDays})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isSelected
                                ? theme.colorScheme.onPrimary.withValues(alpha: 0.85)
                                : null,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(Icons.check_circle_rounded, color: theme.colorScheme.onPrimary)
                            : null,
                        onTap: () {
                          cropProvider.selectBatch(batch.id);
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
                if (onOpenCropsTab != null) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        onOpenCropsTab!();
                      },
                      child: const Text('Open Full Forecast & Crop Library'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _showConnectionSheet(BuildContext context) {
    final apiClient = context.read<HydroSageApiClient>();
    final mqttService = context.read<MqttTelemetryService>();
    final urlController = TextEditingController(text: apiClient.baseUrl);
    final brokerController = TextEditingController(text: mqttService.brokerHost);
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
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
              Text('Connectivity & Hardware Bridge', style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                'Connect to your FastAPI server and MQTT controller to stream live tank readings.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(
                  labelText: 'FastAPI Backend URL',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: brokerController,
                decoration: const InputDecoration(
                  labelText: 'MQTT Broker Host (Port 1883)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'MQTT Status: ${mqttService.statusLabel}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        apiClient.updateBaseUrl(urlController.text);
                        mqttService.connect(host: brokerController.text);
                        Navigator.pop(ctx);
                      },
                      child: const Text('Save & Test MQTT'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        apiClient.updateBaseUrl(urlController.text);
                        Navigator.pop(ctx);
                      },
                      child: const Text('Save Settings'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
