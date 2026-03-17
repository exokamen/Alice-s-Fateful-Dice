import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:alices_fateful_dice/services/persistence_service.dart';

/// Manages sound and haptic feedback for dice rolls.
class AudioService extends ChangeNotifier {
  static const _clackCount = 9;
  final _random = Random();

  bool _soundEnabled = true;
  bool _hapticEnabled = true;

  bool get soundEnabled => _soundEnabled;
  bool get hapticEnabled => _hapticEnabled;

  AudioPlayer? _player;

  AudioPlayer get _audioPlayer => _player ??= AudioPlayer();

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
      final index = _random.nextInt(_clackCount) + 1;
      _audioPlayer.play(AssetSource('sounds/dice_clack_$index.wav'));
    }
  }

  /// Lighter feedback for UI interactions (pool/jail taps, config changes).
  void onUiTap() {
    if (_hapticEnabled) {
      HapticFeedback.lightImpact();
    }
  }
}
