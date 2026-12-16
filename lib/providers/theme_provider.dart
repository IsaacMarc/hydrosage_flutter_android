import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistent Light / Dark Theme state controller.
class ThemeProvider extends ChangeNotifier {
  static const String _prefKey = 'hydrosage_dark_mode';

  ThemeMode _themeMode = ThemeMode.dark;
  bool _loaded = false;

  ThemeProvider() {
    _loadPreference();
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get isLoaded => _loaded;

  Future<void> _loadPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedDark = prefs.getBool(_prefKey);
      if (savedDark != null) {
        _themeMode = savedDark ? ThemeMode.dark : ThemeMode.light;
      }
    } catch (_) {
      // Fall back to default dark theme if preferences are unavailable
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  Future<void> toggleTheme() async {
    _themeMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, isDarkMode);
    } catch (_) {}
  }

  Future<void> setDarkMode(bool dark) async {
    if (isDarkMode == dark) return;
    _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, dark);
    } catch (_) {}
  }
}
