// Enums and constants for Alice's Fateful Dice app.
// 
// This file centralizes all magic strings and constants used throughout
// the app to improve maintainability and type safety.

/// Standard dice types available in tabletop RPGs.
enum DieType {
  d4(4),
  d6(6),
  d8(8),
  d10(10),
  d12(12),
  d20(20),
  d100(100);

  final int sides;
  const DieType(this.sides);

  /// Returns display string like "d6" or "d20"
  String get displayName => 'd$sides';

  /// Get DieType from number of sides
  static DieType? fromSides(int sides) {
    return DieType.values.where((d) => d.sides == sides).firstOrNull;
  }
}

/// Common dice options for damage rolls
const List<DieType> damageDiceOptions = [
  DieType.d4,
  DieType.d6,
  DieType.d8,
  DieType.d10,
  DieType.d12,
  DieType.d20,
  DieType.d100,
];

/// Dice holder types (Pool vs Jail)
enum DiceHolderType {
  pool('Dice Pool'),
  jail('Dice Jail');

  final String displayName;
  const DiceHolderType(this.displayName);
}

/// Roll modes for advantage/disadvantage mechanics
enum RollMode {
  normal('Normal'),
  advantage('Advantage'),
  disadvantage('Disadvantage');

  final String displayName;
  const RollMode(this.displayName);

  /// Parse from string (for backward compatibility)
  static RollMode fromString(String value) {
    return RollMode.values.firstWhere(
      (m) => m.displayName == value,
      orElse: () => RollMode.normal,
    );
  }
}

/// D&D Ability scores (the 6 core abilities)
enum Ability {
  strength('Strength'),
  dexterity('Dexterity'),
  constitution('Constitution'),
  intelligence('Intelligence'),
  wisdom('Wisdom'),
  charisma('Charisma');

  final String displayName;
  const Ability(this.displayName);

  /// Parse from string (for backward compatibility)
  static Ability? fromString(String value) {
    return Ability.values.where((a) => a.displayName == value).firstOrNull;
  }
}

/// D&D Skills with their associated ability
enum Skill {
  // Strength skills
  athletics('Athletics', Ability.strength),
  
  // Dexterity skills
  acrobatics('Acrobatics', Ability.dexterity),
  sleightOfHand('Sleight of Hand', Ability.dexterity),
  stealth('Stealth', Ability.dexterity),
  
  // Intelligence skills
  arcana('Arcana', Ability.intelligence),
  history('History', Ability.intelligence),
  investigation('Investigation', Ability.intelligence),
  nature('Nature', Ability.intelligence),
  religion('Religion', Ability.intelligence),
  
  // Wisdom skills
  animalHandling('Animal Handling', Ability.wisdom),
  insight('Insight', Ability.wisdom),
  medicine('Medicine', Ability.wisdom),
  perception('Perception', Ability.wisdom),
  survival('Survival', Ability.wisdom),
  
  // Charisma skills
  deception('Deception', Ability.charisma),
  intimidation('Intimidation', Ability.charisma),
  performance('Performance', Ability.charisma),
  persuasion('Persuasion', Ability.charisma);

  final String displayName;
  final Ability parentAbility;
  const Skill(this.displayName, this.parentAbility);

  /// Parse from string (for backward compatibility)
  static Skill? fromString(String value) {
    return Skill.values.where((s) => s.displayName == value).firstOrNull;
  }
  
  /// Get all skills for a given ability
  static List<Skill> forAbility(Ability ability) {
    return Skill.values.where((s) => s.parentAbility == ability).toList();
  }
}

/// Combined type for ability checks - either an Ability or a Skill
/// This represents all rollable checks in the ability check page
enum AbilityOrSkill {
  // Abilities
  strength('Strength', true),
  dexterity('Dexterity', true),
  constitution('Constitution', true),
  intelligence('Intelligence', true),
  wisdom('Wisdom', true),
  charisma('Charisma', true),
  
  // Skills (in display order, grouped by parent ability)
  athletics('Athletics', false),
  acrobatics('Acrobatics', false),
  sleightOfHand('Sleight of Hand', false),
  stealth('Stealth', false),
  arcana('Arcana', false),
  history('History', false),
  investigation('Investigation', false),
  nature('Nature', false),
  religion('Religion', false),
  animalHandling('Animal Handling', false),
  insight('Insight', false),
  medicine('Medicine', false),
  perception('Perception', false),
  survival('Survival', false),
  deception('Deception', false),
  intimidation('Intimidation', false),
  performance('Performance', false),
  persuasion('Persuasion', false);

  final String displayName;
  final bool isAbility;
  const AbilityOrSkill(this.displayName, this.isAbility);

  bool get isSkill => !isAbility;

  /// Parse from string (for backward compatibility)
  static AbilityOrSkill? fromString(String value) {
    return AbilityOrSkill.values.where((a) => a.displayName == value).firstOrNull;
  }
  
  /// Get all values in the display order used in the ability checks page
  static List<AbilityOrSkill> get displayOrder => [
    strength, athletics,
    dexterity, acrobatics, sleightOfHand, stealth,
    intelligence, arcana, history, investigation, nature, religion,
    wisdom, animalHandling, insight, medicine, perception, survival,
    charisma, deception, intimidation, performance, persuasion,
  ];
}

/// Game systems supported by the app
enum GameSystem {
  dnd('D&D'),
  coc('Call of Cthulhu'),
  daggerheart('Daggerheart'),
  custom('Custom');

  final String displayName;
  const GameSystem(this.displayName);
}
