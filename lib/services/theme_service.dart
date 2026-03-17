import 'package:flutter/material.dart';
import 'package:alices_fateful_dice/services/persistence_service.dart';

/// Manages theme mode (system / light / dark) with persistence.
class ThemeService extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  PersistenceService? _persistence;

  void initPersistence(PersistenceService service) {
    _persistence = service;
    final saved = service.loadThemeMode();
    if (saved != null) {
      _themeMode = saved;
    }
  }

  /// Cycles: system → light → dark → system
  void cycleTheme() {
    switch (_themeMode) {
      case ThemeMode.system:
        _themeMode = ThemeMode.light;
      case ThemeMode.light:
        _themeMode = ThemeMode.dark;
      case ThemeMode.dark:
        _themeMode = ThemeMode.system;
    }
    _persistence?.saveThemeMode(_themeMode);
    notifyListeners();
  }

  IconData get icon {
    switch (_themeMode) {
      case ThemeMode.system:
        return Icons.brightness_auto;
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
    }
  }

  String get tooltip {
    switch (_themeMode) {
      case ThemeMode.system:
        return 'Theme: System (tap for Light)';
      case ThemeMode.light:
        return 'Theme: Light (tap for Dark)';
      case ThemeMode.dark:
        return 'Theme: Dark (tap for System)';
    }
  }
}
