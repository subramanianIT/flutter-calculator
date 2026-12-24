import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/calculator_theme.dart';

/// Persists and notifies theme mode (`light` / `dark` / `amoled`) and accent color.
class SettingsController extends ChangeNotifier {
  static const String _themeModeKey = 'calc_theme_mode';
  static const String _accentColorKey = 'calc_accent_color';

  AppThemeMode _themeMode = AppThemeMode.dark;
  AppAccentColor _accentColor = AppAccentColor.indigo;
  SharedPreferences? _prefs;

  AppThemeMode get themeMode => _themeMode;
  AppAccentColor get accentColor => _accentColor;

  /// Loads saved preferences from `shared_preferences`.
  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final savedMode = _prefs?.getString(_themeModeKey);
      final savedAccent = _prefs?.getString(_accentColorKey);

      if (savedMode != null) {
        _themeMode = AppThemeMode.values.firstWhere(
          (m) => m.name == savedMode,
          orElse: () => AppThemeMode.dark,
        );
      }
      if (savedAccent != null) {
        _accentColor = AppAccentColor.values.firstWhere(
          (c) => c.name == savedAccent,
          orElse: () => AppAccentColor.indigo,
        );
      }
      notifyListeners();
    } on Object {
      // Keep safe defaults if storage is unavailable.
    }
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    try {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs?.setString(_themeModeKey, mode.name);
    } on Object {
      // Ignore persistence failures gracefully.
    }
  }

  Future<void> setAccentColor(AppAccentColor accent) async {
    if (_accentColor == accent) return;
    _accentColor = accent;
    notifyListeners();
    try {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs?.setString(_accentColorKey, accent.name);
    } on Object {
      // Ignore persistence failures gracefully.
    }
  }
}
