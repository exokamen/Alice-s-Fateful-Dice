enum PresetType {
  dndCharacter('D&D Character'),
  dndDamage('Damage'),
  customDice('Custom Dice');

  final String displayName;
  const PresetType(this.displayName);

  static PresetType fromString(String s) =>
      PresetType.values.firstWhere((e) => e.name == s);
}

class RollPreset {
  final String name;
  final PresetType type;
  final Map<String, dynamic> config;

  const RollPreset({
    required this.name,
    required this.type,
    required this.config,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'type': type.name,
        'config': config,
      };

  factory RollPreset.fromJson(Map<String, dynamic> json) => RollPreset(
        name: json['name'] as String,
        type: PresetType.fromString(json['type'] as String),
        config: Map<String, dynamic>.from(json['config'] as Map),
      );

  /// Build a D&D Character preset from current ability check state.
  factory RollPreset.dndCharacter({
    required String name,
    required Map<String, String> abilityModifiers,
    required Map<String, String> proficiencyBonuses,
    required Map<String, String> otherBonuses,
    required Map<String, String> rollModes,
    required Map<String, List<Map<String, dynamic>>> abilityExtraDiceConfigs,
  }) =>
      RollPreset(
        name: name,
        type: PresetType.dndCharacter,
        config: {
          'abilityModifiers': abilityModifiers,
          'proficiencyBonuses': proficiencyBonuses,
          'otherBonuses': otherBonuses,
          'rollModes': rollModes,
          'abilityExtraDiceConfigs': abilityExtraDiceConfigs,
        },
      );

  /// Build a D&D Damage preset from current damage page state.
  factory RollPreset.dndDamage({
    required String name,
    required int dieSides,
    required int diceCount,
    required int abilityMod,
    required int otherBonus,
    required List<Map<String, dynamic>> extraDiceConfigs,
  }) =>
      RollPreset(
        name: name,
        type: PresetType.dndDamage,
        config: {
          'dieSides': dieSides,
          'diceCount': diceCount,
          'abilityMod': abilityMod,
          'otherBonus': otherBonus,
          'extraDiceConfigs': extraDiceConfigs,
        },
      );

  /// Build a Custom Dice preset from current dice pool.
  factory RollPreset.customDice({
    required String name,
    required List<Map<String, dynamic>> diceConfigs,
  }) =>
      RollPreset(
        name: name,
        type: PresetType.customDice,
        config: {
          'diceConfigs': diceConfigs,
        },
      );

  /// Summary string for display in preset list.
  String get summary {
    switch (type) {
      case PresetType.dndCharacter:
        return 'Full ability check configuration';
      case PresetType.dndDamage:
        final count = config['diceCount'] ?? 1;
        final sides = config['dieSides'] ?? 6;
        final abilityMod = config['abilityMod'] ?? 0;
        final otherBonus = config['otherBonus'] ?? 0;
        final extras = config['extraDiceConfigs'] as List? ?? [];
        var s = '${count}d$sides';
        if (abilityMod != 0) s += ' + $abilityMod ability';
        if (otherBonus != 0) s += ' + $otherBonus bonus';
        if (extras.isNotEmpty) {
          for (final c in extras) {
            final op = (c['isAddition'] == null || c['isAddition'] == true) ? '+' : '-';
            s += ' $op${c['count']}d${c['sides']}';
          }
        }
        return s;
      case PresetType.customDice:
        final configs = config['diceConfigs'] as List? ?? [];
        if (configs.isEmpty) return 'No dice configured';
        return configs
          .map((c) => "${(c['isAddition'] == null || c['isAddition'] == true) ? '+' : '-'}${c['count']}d${c['sides']}"
          )
          .join(' ');
    }
  }
}
