import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:alices_fateful_dice/services/persistence_service.dart';

/// Manages sound and haptic feedback for dice rolls.
///
/// Provides haptic feedback via the platform and a sound-enabled toggle
/// that is persisted across sessions.
class AudioService extends ChangeNotifier {
  bool _soundEnabled = true;
  bool _hapticEnabled = true;

  bool get soundEnabled => _soundEnabled;
  bool get hapticEnabled => _hapticEnabled;

  /// Toggles sound on/off and persists the preference.
  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    _persistence?.saveSoundPreferences(
      soundEnabled: _soundEnabled,
      hapticEnabled: _hapticEnabled,
    );
    notifyListeners();
  }

  /// Toggles haptic feedback on/off and persists the preference.
  void toggleHaptic() {
    _hapticEnabled = !_hapticEnabled;
    _persistence?.saveSoundPreferences(
      soundEnabled: _soundEnabled,
      hapticEnabled: _hapticEnabled,
    );
    notifyListeners();
  }

  PersistenceService? _persistence;

  /// Attach persistence and load saved preferences.
  void initPersistence(PersistenceService service) {
    _persistence = service;
    final prefs = service.loadSoundPreferences();
    if (prefs != null) {
      _soundEnabled = prefs['soundEnabled'] as bool;
      _hapticEnabled = prefs['hapticEnabled'] as bool;
    }
  }

  /// Trigger feedback for a dice roll action.
  void onDiceRoll() {
    if (_hapticEnabled) {
      HapticFeedback.mediumImpact();
    }
    if (_soundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  /// Lighter feedback for UI interactions (pool/jail taps, config changes).
  void onUiTap() {
    if (_hapticEnabled) {
      HapticFeedback.lightImpact();
    }
  }
}
