import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:alices_fateful_dice/services/persistence_service.dart';

/// Manages sound and haptic feedback for dice rolls.
class AudioService extends ChangeNotifier {
  bool _soundEnabled = true;
  bool _hapticEnabled = true;

  bool get soundEnabled => _soundEnabled;
  bool get hapticEnabled => _hapticEnabled;

  /// Whether running on a desktop platform (macOS, Linux, Windows).
  static bool get _isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.macOS ||
       defaultTargetPlatform == TargetPlatform.linux ||
       defaultTargetPlatform == TargetPlatform.windows);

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
      _playClickSound();
    }
  }

  /// Lighter feedback for UI interactions (pool/jail taps, config changes).
  void onUiTap() {
    if (_hapticEnabled) {
      HapticFeedback.lightImpact();
    }
  }

  void _playClickSound() {
    if (_isDesktop && defaultTargetPlatform == TargetPlatform.macOS) {
      _audioPlayer.play(
        DeviceFileSource('/System/Library/Sounds/Tink.aiff'),
      );
    } else {
      SystemSound.play(SystemSoundType.click);
    }
  }
}
