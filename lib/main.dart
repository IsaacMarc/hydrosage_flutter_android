import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/controls_provider.dart';
import 'providers/crop_provider.dart';
import 'providers/diagnostics_provider.dart';
import 'providers/telemetry_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/almanac_screen.dart';
import 'screens/crop_profiles_screen.dart';
import 'screens/home_progression_screen.dart';
import 'screens/plant_health_check_screen.dart';
import 'screens/system_controls_screen.dart';
import 'screens/tank_stats_screen.dart';
import 'services/api_client.dart';
import 'services/mqtt_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HydroSageApp());
}

class HydroSageApp extends StatelessWidget {
  const HydroSageApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiClient = HydroSageApiClient();
    final mqttService = MqttTelemetryService();

    return MultiProvider(
      providers: [
        Provider<HydroSageApiClient>.value(value: apiClient),
        ChangeNotifierProvider<MqttTelemetryService>.value(value: mqttService),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => CropProvider(apiClient: apiClient)),
        ChangeNotifierProvider(create: (_) => TelemetryProvider(apiClient: apiClient)),
        ChangeNotifierProvider(
          create: (_) => ControlsProvider(apiClient: apiClient, mqttService: mqttService),
        ),
        ChangeNotifierProvider(create: (_) => DiagnosticsProvider(apiClient: apiClient)),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'HydroSage',
            debugShowCheckedModeBanner: false,
            theme: HydroSageTheme.lightTheme,
            darkTheme: HydroSageTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const MainNavigationShell(),
          );
        },
      ),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  void _selectTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screens = [
      HomeProgressionScreen(
        onOpenHealthCheck: () => _selectTab(1),
        onOpenTankStats: () => _selectTab(2),
        onOpenForecastTab: () => _selectTab(4),
      ),
      PlantHealthCheckScreen(
        onOpenControls: () => _selectTab(3),
        onOpenForecastTab: () => _selectTab(4),
      ),
      TankStatsScreen(
        onOpenForecastTab: () => _selectTab(4),
      ),
      SystemControlsScreen(
        onOpenCropsTab: () => _selectTab(4),
      ),
      const CropProfilesScreen(),
      AlmanacScreen(
        onOpenForecastTab: () => _selectTab(4),
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: theme.colorScheme.primary,
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return IconThemeData(color: theme.colorScheme.onPrimary, size: 22);
            }
            return IconThemeData(
              color: theme.textTheme.bodySmall?.color,
              size: 21,
            );
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            return TextStyle(
              fontSize: 10.5,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w800
                  : FontWeight.w600,
              color: states.contains(WidgetState.selected)
                  ? theme.colorScheme.primary
                  : theme.textTheme.bodySmall?.color,
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _selectTab,
          backgroundColor: theme.colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.spa_outlined),
              selectedIcon: Icon(Icons.spa_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.document_scanner_outlined),
              selectedIcon: Icon(Icons.document_scanner_rounded),
              label: 'Health',
            ),
            NavigationDestination(
              icon: Icon(Icons.analytics_outlined),
              selectedIcon: Icon(Icons.analytics_rounded),
              label: 'Tank',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune_outlined),
              selectedIcon: Icon(Icons.tune_rounded),
              label: 'Controls',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_graph_outlined),
              selectedIcon: Icon(Icons.auto_graph_rounded),
              label: 'Forecast',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'Almanac',
            ),
          ],
        ),
      ),
    );
  }
}
