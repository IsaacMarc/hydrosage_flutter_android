import 'package:flutter/material.dart';
import '../models/almanac_models.dart';
import '../widgets/hydroponic_3d_viewer.dart';
import '../widgets/hydrosage_app_bar.dart';

enum _AlmanacSection { encyclopedia, iot3DSimulator }

/// Almanac Screen:
/// - Searchable Encyclopedia (Leafy Greens, Diseases, Deficiencies, Hydroponic Tips)
/// - Interactive 3D Hydroponic System & IoT Component Pathing Simulator
class AlmanacScreen extends StatefulWidget {
  final VoidCallback onOpenForecastTab;

  const AlmanacScreen({super.key, required this.onOpenForecastTab});

  @override
  State<AlmanacScreen> createState() => _AlmanacScreenState();
}

class _AlmanacScreenState extends State<AlmanacScreen> {
  _AlmanacSection _section = _AlmanacSection.encyclopedia;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  AlmanacCategory? _selectedCategory;

  // 3D IoT Simulator state
  IotComponentNode _selectedComponent = AlmanacCatalog.iotComponents.first;
  Viewer3DMode _viewer3DMode = Viewer3DMode.fullSystem;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<AlmanacEntry> _filteredEntries() {
    final q = _searchQuery.trim().toLowerCase();
    return AlmanacCatalog.entries.where((entry) {
      if (_selectedCategory != null && entry.category != _selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return entry.title.toLowerCase().contains(q) ||
          entry.subtitle.toLowerCase().contains(q) ||
          entry.summary.toLowerCase().contains(q) ||
          entry.definition.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: HydroSageAppBar(onOpenCropsTab: widget.onOpenForecastTab),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'HydroSage Almanac',
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 4),
            Text(
              'Look up leafy greens, leaf problems, care tips, or explore our 3D hydroponic IoT system.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),

            // Mode Switcher: Encyclopedia | 3D System & IoT
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<_AlmanacSection>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: _AlmanacSection.encyclopedia,
                    icon: Icon(Icons.menu_book_rounded, size: 17),
                    label: Text('Encyclopedia'),
                  ),
                  ButtonSegment(
                    value: _AlmanacSection.iot3DSimulator,
                    icon: Icon(Icons.view_in_ar_rounded, size: 17),
                    label: Text('3D IoT & System'),
                  ),
                ],
                selected: {_section},
                onSelectionChanged: (sel) => setState(() => _section = sel.first),
              ),
            ),
            const SizedBox(height: 16),

            if (_section == _AlmanacSection.encyclopedia)
              _buildEncyclopediaSection(context, theme)
            else
              _buildIot3DSection(context, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildEncyclopediaSection(BuildContext context, ThemeData theme) {
    final results = _filteredEntries();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Cute Search Bar
        TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _searchQuery = v),
          decoration: InputDecoration(
            hintText: 'Search plants, diseases, deficiencies, or hydro tips...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                : null,
            filled: true,
            fillColor: theme.colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: theme.dividerColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: theme.dividerColor),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        const SizedBox(height: 12),

        // Category Filter Chips
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('All', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
              ),
              ...AlmanacCategory.values.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat.label,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    selected: _selectedCategory == cat,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (results.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Column(
              children: [
                Icon(Icons.search_off_rounded,
                    size: 40, color: theme.textTheme.bodySmall?.color),
                const SizedBox(height: 8),
                Text('No matching entries for "$_searchQuery"',
                    style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  'Try searching "Lettuce", "Nitrogen", "Tipburn", or "pH".',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          )
        else
          ...results.map((entry) => _buildEntryCard(context, entry, theme)),
      ],
    );
  }

  Widget _buildEntryCard(BuildContext context, AlmanacEntry entry, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
      ),
      child: InkWell(
        onTap: () => _showEntryDetailSheet(context, entry),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: entry.accentColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(entry.icon, color: entry.accentColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: entry.accentColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            entry.category.label,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: entry.accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      entry.summary,
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5, height: 1.35),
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

  void _showEntryDetailSheet(BuildContext context, AlmanacEntry entry) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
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
                        color: entry.accentColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(entry.icon, color: entry.accentColor, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.title,
                            style: theme.textTheme.titleLarge?.copyWith(fontSize: 20),
                          ),
                          Text(entry.subtitle, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('Simple Definition',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(entry.definition,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.45)),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.causeOrTargetTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: entry.accentColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(entry.causeOrTargetBody, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text('Helpful Tips & Steps',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                ...entry.actionSteps.map(
                  (step) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check_circle_outline_rounded,
                            size: 16, color: entry.accentColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(step,
                              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildIot3DSection(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 3D Mode Switcher: Full Sample Hydroponic System | 3D Component Close-Up
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<Viewer3DMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: Viewer3DMode.fullSystem,
                icon: Icon(Icons.layers_outlined, size: 16),
                label: Text('3D Hydroponic System'),
              ),
              ButtonSegment(
                value: Viewer3DMode.componentCloseup,
                icon: Icon(Icons.memory_rounded, size: 16),
                label: Text('3D Component View'),
              ),
            ],
            selected: {_viewer3DMode},
            onSelectionChanged: (sel) => setState(() => _viewer3DMode = sel.first),
          ),
        ),
        const SizedBox(height: 12),

        // Interactive 3D Viewport
        Hydroponic3DViewer(
          selectedComponent: _selectedComponent,
          mode: _viewer3DMode,
        ),
        const SizedBox(height: 14),

        // Component Pathing Selector
        Text(
          'Tap an IoT Part to Trace Its Path in 3D',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: AlmanacCatalog.iotComponents.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final node = AlmanacCatalog.iotComponents[idx];
              final isSelected = node.id == _selectedComponent.id;
              return ChoiceChip(
                avatar: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: node.color, shape: BoxShape.circle),
                ),
                label: Text(
                  node.shortLabel,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
                selected: isSelected,
                onSelected: (_) => setState(() => _selectedComponent = node),
              );
            },
          ),
        ),
        const SizedBox(height: 14),

        // Selected Component Pathing & Role Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _selectedComponent.color.withValues(alpha: 0.65),
              width: 1.4,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _selectedComponent.color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.hub_outlined,
                        color: _selectedComponent.color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedComponent.name,
                          style: theme.textTheme.titleMedium?.copyWith(fontSize: 16),
                        ),
                        Text(
                          'Active 3D Path Highlighted',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _selectedComponent.color,
                          ),
                        ),
                      ],
                    ),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.route_rounded,
                        size: 18, color: _selectedComponent.color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _selectedComponent.wiringOrTubingPath,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text('What It Does',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(
                _selectedComponent.beginnerRole,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.4, fontSize: 13),
              ),
              const SizedBox(height: 10),
              Text('Maintenance Tip',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(
                _selectedComponent.maintenanceTip,
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 12.5, height: 1.35),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _viewer3DMode = _viewer3DMode == Viewer3DMode.fullSystem
                        ? Viewer3DMode.componentCloseup
                        : Viewer3DMode.fullSystem;
                  }),
                  icon: const Icon(Icons.view_in_ar_rounded, size: 18),
                  label: Text(
                    _viewer3DMode == Viewer3DMode.fullSystem
                        ? 'Inspect ${_selectedComponent.shortLabel} in 3D Close-Up'
                        : 'Back to Full 3D Hydroponic System',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
