import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _themePrefKey = 'theme_mode';

/// Manages the application's theme state and persists it to SharedPreferences.
class ThemeController extends ChangeNotifier {
  final SharedPreferences _prefs;
  ThemeMode _currentThemeMode;

  ThemeController._(this._prefs, this._currentThemeMode);

  /// Factory constructor to asynchronously initialize the controller and load preferences.
  static Future<ThemeController> create() async {
    final prefs = await SharedPreferences.getInstance();
    final savedMode = prefs.getString(_themePrefKey);

    ThemeMode initialMode = ThemeMode.system;
    if (savedMode == 'light') initialMode = ThemeMode.light;
    if (savedMode == 'dark') initialMode = ThemeMode.dark;

    return ThemeController._(prefs, initialMode);
  }

  /// Gets the currently active ThemeMode (light, dark, or system).
  ThemeMode get currentThemeMode => _currentThemeMode;

  /// Updates the theme mode and persists the choice.
  void setThemeMode(ThemeMode mode) {
    if (_currentThemeMode == mode) return;

    _currentThemeMode = mode;
    notifyListeners();

    // Persist choice
    switch (mode) {
      case ThemeMode.light:
        _prefs.setString(_themePrefKey, 'light');
        break;
      case ThemeMode.dark:
        _prefs.setString(_themePrefKey, 'dark');
        break;
      case ThemeMode.system:
        _prefs.remove(_themePrefKey);
        break;
    }
  }

  /// Convenience method to toggle through System -> Light -> Dark -> System
  void toggleTheme() {
    switch (_currentThemeMode) {
      case ThemeMode.system:
        setThemeMode(ThemeMode.light);
        break;
      case ThemeMode.light:
        setThemeMode(ThemeMode.dark);
        break;
      case ThemeMode.dark:
        setThemeMode(ThemeMode.system);
        break;
    }
  }
}
