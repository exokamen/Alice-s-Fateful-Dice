import 'dart:convert';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alices_fateful_dice/widgets/dice.dart';
import 'package:alices_fateful_dice/models/preset.dart';

/// Centralised persistence layer using SharedPreferences.
///
/// Each game-state class calls the relevant save/load methods.
/// Roll histories are capped to avoid unbounded storage growth.
class PersistenceService {
  final SharedPreferences _prefs;

  PersistenceService(this._prefs);

  // ── helpers ──────────────────────────────────────────────

  void _setJson(String key, Object value) {
    _prefs.setString(key, jsonEncode(value));
  }

  T? _getJson<T>(String key, T Function(dynamic) fromJson) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return fromJson(jsonDecode(raw));
    } catch (e, stack) {
      FirebaseCrashlytics.instance.recordError(
        e, stack, reason: 'Failed to parse persisted JSON for key: $key',
      );
      return null;
    }
  }

  // ── keys ─────────────────────────────────────────────────

  // DnD
  static const _dndD20Rolls = 'dnd_d20_rolls';
  static const _dndCurrentDieIndex = 'dnd_current_die_index';
  static const _dndJailIndices = 'dnd_jail_indices';
  static const _dndAbilityControllers = 'dnd_ability_controllers';
  static const _dndProficiencyControllers = 'dnd_proficiency_controllers';
  static const _dndOtherBonusControllers = 'dnd_other_bonus_controllers';
  static const _dndExtraDiceConfigs = 'dnd_extra_dice_configs';
  static const _dndDamageExtraDiceConfigs = 'dnd_damage_extra_dice_configs';
  static const _dndDamageRolls = 'dnd_damage_rolls';
  static const _dndRollModes = 'dnd_roll_modes';
  static const _dndAbilityExtraDiceConfigs = 'dnd_ability_extra_dice_configs';

  // CoC
  static const _cocD100Rolls = 'coc_d100_rolls';
  static const _cocCurrentDieIndex = 'coc_current_die_index';
  static const _cocJailIndices = 'coc_jail_indices';

  // Daggerheart
  static const _daggerRolls = 'dagger_rolls';

  // AnyDice
  static const _anyDiceConfigs = 'any_dice_configs';
  static const _anyDiceHistory = 'any_dice_history';

  // ── DnD ──────────────────────────────────────────────────

  void saveDnDState({
    required List<RollInfo> d20rolls,
    required int currentDieAssetIndex,
    required List<int> jailAssetIndices,
    required Map<String, String> abilityValues,
    required Map<String, String> proficiencyValues,
    required Map<String, String> otherBonusValues,
    required List<DiceConfig> extraDiceConfigs,
    required List<DiceConfig> damageExtraDiceConfigs,
    required List<RollDnDDamage> damageRolls,
    required Map<String, String> rollModes,
    required Map<String, List<DiceConfig>> abilityExtraDiceConfigs,
  }) {
    _setJson(_dndD20Rolls, d20rolls.map((r) => r.toJson()).toList());
    _prefs.setInt(_dndCurrentDieIndex, currentDieAssetIndex);
    _setJson(_dndJailIndices, jailAssetIndices);
    _setJson(_dndAbilityControllers, abilityValues);
    _setJson(_dndProficiencyControllers, proficiencyValues);
    _setJson(_dndOtherBonusControllers, otherBonusValues);
    _setJson(_dndExtraDiceConfigs, extraDiceConfigs.map((c) => c.toJson()).toList());
    _setJson(_dndDamageExtraDiceConfigs, damageExtraDiceConfigs.map((c) => c.toJson()).toList());
    _setJson(_dndDamageRolls, damageRolls.map((r) => r.toJson()).toList());
    _setJson(_dndRollModes, rollModes);
    _setJson(_dndAbilityExtraDiceConfigs, abilityExtraDiceConfigs.map(
      (k, v) => MapEntry(k, v.map((c) => c.toJson()).toList()),
    ));
  }

  /// Returns null if no saved state exists.
  Map<String, dynamic>? loadDnDState() {
    if (!_prefs.containsKey(_dndD20Rolls)) return null;

    return {
      'd20rolls': _getJson(_dndD20Rolls, (d) => (d as List).map((e) => RollInfo.fromJson(e as Map<String, dynamic>)).toList()) ?? <RollInfo>[],
      'currentDieIndex': _prefs.getInt(_dndCurrentDieIndex) ?? 0,
      'jailIndices': _getJson(_dndJailIndices, (d) => (d as List).cast<int>()) ?? <int>[],
      'abilityValues': _getJson(_dndAbilityControllers, (d) => (d as Map<String, dynamic>).map((k, v) => MapEntry(k, v as String))) ?? <String, String>{},
      'proficiencyValues': _getJson(_dndProficiencyControllers, (d) => (d as Map<String, dynamic>).map((k, v) => MapEntry(k, v as String))) ?? <String, String>{},
      'otherBonusValues': _getJson(_dndOtherBonusControllers, (d) => (d as Map<String, dynamic>).map((k, v) => MapEntry(k, v as String))) ?? <String, String>{},
      'extraDiceConfigs': _getJson(_dndExtraDiceConfigs, (d) => (d as List).map((e) => DiceConfig.fromJson(e as Map<String, dynamic>)).toList()) ?? <DiceConfig>[],
      'damageExtraDiceConfigs': _getJson(_dndDamageExtraDiceConfigs, (d) => (d as List).map((e) => DiceConfig.fromJson(e as Map<String, dynamic>)).toList()) ?? <DiceConfig>[],
      'damageRolls': _getJson(_dndDamageRolls, (d) => (d as List).map((e) => RollDnDDamage.fromJson(e as Map<String, dynamic>)).toList()) ?? <RollDnDDamage>[],
      'rollModes': _getJson(_dndRollModes, (d) => (d as Map<String, dynamic>).map((k, v) => MapEntry(k, v as String))) ?? <String, String>{},
      'abilityExtraDiceConfigs': _getJson(_dndAbilityExtraDiceConfigs, (d) => (d as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as List).map((e) => DiceConfig.fromJson(e as Map<String, dynamic>)).toList()))) ?? <String, List<DiceConfig>>{},
    };
  }

  // ── CoC ──────────────────────────────────────────────────

  void saveCoCState({
    required List<RollInfo> d100rolls,
    required int currentDieAssetIndex,
    required List<int> jailAssetIndices,
  }) {
    _setJson(_cocD100Rolls, d100rolls.map((r) => r.toJson()).toList());
    _prefs.setInt(_cocCurrentDieIndex, currentDieAssetIndex);
    _setJson(_cocJailIndices, jailAssetIndices);
  }

  Map<String, dynamic>? loadCoCState() {
    if (!_prefs.containsKey(_cocD100Rolls)) return null;

    return {
      'd100rolls': _getJson(_cocD100Rolls, (d) => (d as List).map((e) => RollInfo.fromJson(e as Map<String, dynamic>)).toList()) ?? <RollInfo>[],
      'currentDieIndex': _prefs.getInt(_cocCurrentDieIndex) ?? 0,
      'jailIndices': _getJson(_cocJailIndices, (d) => (d as List).cast<int>()) ?? <int>[],
    };
  }

  // ── Daggerheart ──────────────────────────────────────────

  void saveDaggerState({
    required List<RollInfoDaggerheart> rolls,
  }) {
    _setJson(_daggerRolls, rolls.map((r) => r.toJson()).toList());
  }

  Map<String, dynamic>? loadDaggerState() {
    if (!_prefs.containsKey(_daggerRolls)) return null;

    return {
      'rolls': _getJson(_daggerRolls, (d) => (d as List).map((e) => RollInfoDaggerheart.fromJson(e as Map<String, dynamic>)).toList()) ?? <RollInfoDaggerheart>[],
    };
  }

  // ── AnyDice ──────────────────────────────────────────────

  void saveAnyDiceState({
    required List<DiceConfig> configs,
    required List<({int total, List<({int sides, List<int> rolls, int total})> diceResults})> history,
  }) {
    _setJson(_anyDiceConfigs, configs.map((c) => c.toJson()).toList());
    _setJson(_anyDiceHistory, history.map((h) => {
      'total': h.total,
      'diceResults': h.diceResults.map((r) => {'sides': r.sides, 'rolls': r.rolls, 'total': r.total}).toList(),
    }).toList());
  }

  Map<String, dynamic>? loadAnyDiceState() {
    if (!_prefs.containsKey(_anyDiceConfigs)) return null;

    return {
      'configs': _getJson(_anyDiceConfigs, (d) => (d as List).map((e) => DiceConfig.fromJson(e as Map<String, dynamic>)).toList()) ?? <DiceConfig>[],
      'history': _getJson(_anyDiceHistory, (d) => (d as List).map((e) {
        final m = e as Map<String, dynamic>;
        return (
          total: m['total'] as int,
          diceResults: (m['diceResults'] as List).map((r) {
            final rm = r as Map<String, dynamic>;
            return (
              sides: rm['sides'] as int,
              rolls: (rm['rolls'] as List).cast<int>(),
              total: rm['total'] as int,
            );
          }).toList(),
        );
      }).toList()) ?? <({int total, List<({int sides, List<int> rolls, int total})> diceResults})>[],
    };
  }

  // ── Sound & Haptics ──────────────────────────────────────

  static const _soundEnabled = 'sound_enabled';
  static const _hapticEnabled = 'haptic_enabled';

  void saveSoundPreferences({
    required bool soundEnabled,
    required bool hapticEnabled,
  }) {
    _prefs.setBool(_soundEnabled, soundEnabled);
    _prefs.setBool(_hapticEnabled, hapticEnabled);
  }

  Map<String, dynamic>? loadSoundPreferences() {
    if (!_prefs.containsKey(_soundEnabled)) return null;
    return {
      'soundEnabled': _prefs.getBool(_soundEnabled) ?? true,
      'hapticEnabled': _prefs.getBool(_hapticEnabled) ?? true,
    };
  }

  // ── Theme ────────────────────────────────────────────────

  static const _themeMode = 'theme_mode';

  void saveThemeMode(ThemeMode mode) {
    _prefs.setString(_themeMode, mode.name);
  }

  ThemeMode? loadThemeMode() {
    final name = _prefs.getString(_themeMode);
    if (name == null) return null;
    return ThemeMode.values.where((m) => m.name == name).firstOrNull;
  }

  // ── Presets ──────────────────────────────────────────────

  static const _presets = 'presets';

  void savePresets(List<RollPreset> presets) {
    _setJson(_presets, presets.map((p) => p.toJson()).toList());
  }

  List<RollPreset> loadPresets() {
    return _getJson(
          _presets,
          (d) => (d as List)
              .map((e) => RollPreset.fromJson(e as Map<String, dynamic>))
              .toList(),
        ) ??
        <RollPreset>[];
  }

  List<RollPreset> loadPresetsByType(PresetType type) {
    return loadPresets().where((p) => p.type == type).toList();
  }

  /// Returns presets of the given type with their global indices.
  List<({int globalIndex, RollPreset preset})> loadPresetsWithIndicesByType(PresetType type) {
    final all = loadPresets();
    return [
      for (int i = 0; i < all.length; i++)
        if (all[i].type == type) (globalIndex: i, preset: all[i]),
    ];
  }

  void addPreset(RollPreset preset) {
    final presets = loadPresets();
    presets.add(preset);
    savePresets(presets);
  }

  void deletePreset(int index) {
    final presets = loadPresets();
    if (index >= 0 && index < presets.length) {
      presets.removeAt(index);
      savePresets(presets);
    }
  }

  /// Deletes all presets of the given type.
  void clearPresetsByType(PresetType type) {
    final presets = loadPresets().where((p) => p.type != type).toList();
    savePresets(presets);
  }

  /// Deletes every saved preset regardless of type.
  void clearAllPresets() {
    savePresets([]);
  }
}
