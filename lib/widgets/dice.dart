import 'dart:math';
import 'package:flutter/material.dart';
import 'package:alices_fateful_dice/constants/enums.dart';
import 'package:alices_fateful_dice/state/coc_state.dart';
import 'package:alices_fateful_dice/state/dnd_state.dart';
import 'package:rive/rive.dart' as rive;
import 'package:provider/provider.dart';
import 'package:alices_fateful_dice/widgets/rive_simple_asset.dart';

class Die<T> {
  // A generic die class that can represent a die with any type of face (e.g., int, String, etc.)
  final List<T> faces;
  final Random _rng = Random();

  /// Standard constructor: pass in any list of faces
  Die(this.faces) {
    if (faces.isEmpty) {
      throw ArgumentError('A die must have at least one face.');
    }
  }

  /// Named constructor for numeric dice (d6, d20, etc.)
  factory Die.numeric(int sides) {
    if (sides < 1) {
      throw ArgumentError('A die must have at least one side.');
    }
    return Die<int>(List.generate(sides, (i) => i + 1)) as Die<T>;
  }

  /// Roll the die once
  T roll() => faces[_rng.nextInt(faces.length)];

  int get sides => faces.length;
}

class D100Die extends Die<int> {
  final String imageAsset; // png asset path

  D100Die({this.imageAsset = 'assets/d100_gray.png'})
    : super(List.generate(100, (i) => i + 1));
}

class D20Die extends Die<int> {
  final String rivAsset; // instance field

  D20Die({this.rivAsset = 'assets/d20.riv'})
    : super(List.generate(20, (i) => i + 1));
}

class D12Die extends Die<int> {
  final String pngAsset; // instance field

  D12Die({this.pngAsset = 'assets/d12_raw.png'})
    : super(List.generate(12, (i) => i + 1));
}

class D6Die extends Die<int> {
  final String rivAsset; // instance field

  D6Die({this.rivAsset = 'assets/d12.riv'})
    : super(List.generate(6, (i) => i + 1));
}

class PointyHexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    final w = size.width;
    final h = size.height;

    // The hexagon is basically 6 points around a circle (60° apart)
    final centerX = w / 2;
    final centerY = h / 2;
    final radius = min(w, h) / 2;

    for (int i = 0; i < 6; i++) {
      final angleDeg = 60 * i - 90; // -90° starts with a corner pointing up
      final angleRad = angleDeg * pi / 180;
      final x = centerX + radius * cos(angleRad);
      final y = centerY + radius * sin(angleRad);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// A class to hold roll information DnD and CoC
class RollInfo {
  final int? value; // the value of the roll for normal rolls.
  final bool? advantage; // true = advantage, false = disadvantage, null = normal
  final int? roll1; // for advantage/disadvantage rolls
  final int? roll2; // for advantage/disadvantage rolls
  final int? chosen; // the chosen roll for advantage/disadvantage rolls
  final List<int>? extraDiceTotals; // totals from each extra die roll
  final int? extraDiceSum; // sum of all extra dice totals
  final List<DiceResult>? extraDiceDetails; // full details of each extra die

  RollInfo(this.value, this.advantage, {this.roll1, this.roll2, this.chosen, this.extraDiceTotals, this.extraDiceSum, this.extraDiceDetails});

  Map<String, dynamic> toJson() => {
    'value': value,
    'advantage': advantage,
    'roll1': roll1,
    'roll2': roll2,
    'chosen': chosen,
    'extraDiceTotals': extraDiceTotals,
    'extraDiceSum': extraDiceSum,
    'extraDiceDetails': extraDiceDetails?.map((d) => d.toJson()).toList(),
  };

  factory RollInfo.fromJson(Map<String, dynamic> json) => RollInfo(
    json['value'] as int?,
    json['advantage'] as bool?,
    roll1: json['roll1'] as int?,
    roll2: json['roll2'] as int?,
    chosen: json['chosen'] as int?,
    extraDiceTotals: (json['extraDiceTotals'] as List<dynamic>?)?.cast<int>(),
    extraDiceSum: json['extraDiceSum'] as int?,
    extraDiceDetails: (json['extraDiceDetails'] as List<dynamic>?)
        ?.map((d) => DiceResult.fromJson(d as Map<String, dynamic>))
        .toList(),
  );

  String toShareString({String dieName = 'D20'}) {
    final buf = StringBuffer('\u{1F3B2} $dieName');
    final hasExtras = extraDiceTotals != null && extraDiceTotals!.isNotEmpty;

    // Build extra dice label (e.g. " + 1d4 + 2d8")
    String extrasLabel = '';
    if (hasExtras && extraDiceDetails != null) {
      extrasLabel = extraDiceDetails!.map((d) => '${d.rolls.length}d${d.sides}').join(' + ');
    }

    if (advantage == null) {
      if (hasExtras && extrasLabel.isNotEmpty) {
        buf.write(' + $extrasLabel');
      }
      buf.write(': ${value ?? 0}');
      if (hasExtras) {
        buf.write(' + ${extraDiceTotals!.join(' + ')} = ${(value ?? 0) + (extraDiceSum ?? 0)}');
      }
      if (dieName == 'D20') {
        if (value == 20) buf.write(' \u2728 Natural 20!');
        if (value == 1) buf.write(' \u{1F480} Natural 1!');
      } else {
        if (value == 1) buf.write(' \u2728 Critical Success!');
        if (value == 100) buf.write(' \u{1F480} Critical Failure!');
      }
    } else {
      final advType = advantage!
          ? (dieName == 'D100' ? 'Bonus' : 'Advantage')
          : (dieName == 'D100' ? 'Penalty' : 'Disadvantage');
      buf.write(' ($advType)');
      if (hasExtras && extrasLabel.isNotEmpty) {
        buf.write(' + $extrasLabel');
      }
      buf.write(': rolled $roll1, $roll2 \u2192 chose $chosen');
      if (hasExtras) {
        buf.write(' + ${extraDiceTotals!.join(' + ')} = ${(chosen ?? 0) + (extraDiceSum ?? 0)}');
      }
    }

    return buf.toString();
  }
}

// A class to hold roll information for Daggerheart
class RollInfoDaggerheart {
  final bool? advantage; // true = advantage, false = disadvantage, null = normal
  // In Daggerheart, advantage means add D6 roll, disadvantage means subtract D6 roll
  final int? rollHope; // for advantage/disadvantage rolls
  final int? rollFear; // for advantage/disadvantage rolls
  final int? rollD6; // the D6 roll for advantage/disadvantage
  final int? chosen; // the chosen roll
  final bool? withHope; // true = with hope, false = with fear

  RollInfoDaggerheart(
    this.advantage, {
    this.rollHope,
    this.rollFear,
    this.rollD6,
    this.chosen,
    this.withHope,
  });

  Map<String, dynamic> toJson() => {
    'advantage': advantage,
    'rollHope': rollHope,
    'rollFear': rollFear,
    'rollD6': rollD6,
    'chosen': chosen,
    'withHope': withHope,
  };

  factory RollInfoDaggerheart.fromJson(Map<String, dynamic> json) => RollInfoDaggerheart(
    json['advantage'] as bool?,
    rollHope: json['rollHope'] as int?,
    rollFear: json['rollFear'] as int?,
    rollD6: json['rollD6'] as int?,
    chosen: json['chosen'] as int?,
    withHope: json['withHope'] as bool?,
  );

  String toShareString() {
    final total = (rollHope ?? 0) + (rollFear ?? 0) + (rollD6 ?? 0);
    final buf = StringBuffer('\u2694\uFE0F Daggerheart');
    if (advantage != null) {
      buf.write(advantage! ? ' (Advantage)' : ' (Disadvantage)');
    }
    buf.write(': Hope ${rollHope ?? 0}, Fear ${rollFear ?? 0}');
    if ((rollD6 ?? 0) != 0) {
      buf.write(', D6: ${rollD6! > 0 ? '+$rollD6' : '$rollD6'}');
    }
    buf.write(' \u2192 ');
    if (rollHope == rollFear) {
      buf.write('Critical! \u2728');
    } else if (withHope == true) {
      buf.write('with Hope');
    } else {
      buf.write('with Fear');
    }
    buf.write(' (total: $total)');
    return buf.toString();
  }
}

class RollDnDDamage {
  final int total; // the total damage rolled
  final int diceRoll; // the base damage (without modifiers)
  final int abilityMod; // the ability modifier damage
  final int otherBonus; // any other bonus damage
  final int sides; // the type of die rolled (e.g., 6 for d6, 8 for d8, etc.)
  final int count; // the number of dice rolled
  final List<int> diceRolls; // the individual dice rolls
  final List<DiceResult> extraDiceResults; // extra dice results

  RollDnDDamage(
    this.total,
    this.diceRoll,
    this.abilityMod,
    this.otherBonus,
    this.sides,
    this.count,
    this.diceRolls, {
    this.extraDiceResults = const [],
  });

  int get extraDiceTotal => extraDiceResults.fold(0, (sum, r) => sum + r.total);

  Map<String, dynamic> toJson() => {
    'total': total,
    'diceRoll': diceRoll,
    'abilityMod': abilityMod,
    'otherBonus': otherBonus,
    'sides': sides,
    'count': count,
    'diceRolls': diceRolls,
    'extraDiceResults': extraDiceResults.map((r) => r.toJson()).toList(),
  };

  factory RollDnDDamage.fromJson(Map<String, dynamic> json) => RollDnDDamage(
    json['total'] as int,
    json['diceRoll'] as int,
    json['abilityMod'] as int,
    json['otherBonus'] as int,
    json['sides'] as int,
    json['count'] as int,
    (json['diceRolls'] as List<dynamic>).cast<int>(),
    extraDiceResults: (json['extraDiceResults'] as List<dynamic>)
        .map((r) => DiceResult.fromJson(r as Map<String, dynamic>))
        .toList(),
  );

  String toShareString() {
    final buf = StringBuffer('\u2694\uFE0F Damage: ${count}d$sides');
    buf.write('[${diceRolls.join(', ')}]');
    if (abilityMod != 0) {
      buf.write(abilityMod > 0 ? ' + $abilityMod ability' : ' - ${abilityMod.abs()} ability');
    }
    if (otherBonus != 0) {
      buf.write(otherBonus > 0 ? ' + $otherBonus bonus' : ' - ${otherBonus.abs()} bonus');
    }
    for (final extra in extraDiceResults) {
      buf.write(' + ${extra.rolls.length}d${extra.sides}[${extra.rolls.join(', ')}]');
    }
    buf.write(' = $total');
    return buf.toString();
  }
}

// Generic type for extra dice configuration
class DiceConfig {
  final int count;
  final int sides;
  final bool isAddition;

  const DiceConfig({
    required this.count,
    required this.sides,
    this.isAddition = true,
  });

  DiceConfig copyWith({int? count, int? sides, bool? isAddition}) => DiceConfig(
    count: count ?? this.count,
    sides: sides ?? this.sides,
    isAddition: isAddition ?? this.isAddition,
  );

  Map<String, dynamic> toJson() => {
    'count': count,
    'sides': sides,
    'isAddition': isAddition,
  };

  factory DiceConfig.fromJson(Map<String, dynamic> json) => DiceConfig(
    count: json['count'] as int,
    sides: json['sides'] as int,
    isAddition: json['isAddition'] is bool
      ? json['isAddition'] as bool
      : (json['isAddition'] == null ? true : json['isAddition'].toString() == 'true'),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DiceConfig &&
          runtimeType == other.runtimeType &&
          count == other.count &&
          sides == other.sides &&
          isAddition == other.isAddition;

  @override
  int get hashCode => count.hashCode ^ sides.hashCode ^ isAddition.hashCode;
}

// Generic type for extra dice results
class DiceResult {
  final int sides;
  final List<int> rolls;
  final int total;
  
  const DiceResult({required this.sides, required this.rolls, required this.total});

  Map<String, dynamic> toJson() => {'sides': sides, 'rolls': rolls, 'total': total};

  factory DiceResult.fromJson(Map<String, dynamic> json) => DiceResult(
    sides: json['sides'] as int,
    rolls: (json['rolls'] as List<dynamic>).cast<int>(),
    total: json['total'] as int,
  );
}

class DiceHolderCard extends StatelessWidget {
  // A card that holds a die. The die can be any type of die (d4, d6, d8, d10, d12, d20).
  // The card should display the die
  final DiceHolderType holderType;

  const DiceHolderCard({super.key, required this.holderType});

  @override
  Widget build(BuildContext context) {
    var appState = context.watch<DnDGameState>();
    var diceInHolder = <D20Die>[];
    if (holderType == DiceHolderType.jail) {
      // Use diceJail instead of dicePool
      diceInHolder = appState.diceJail;
    } else {
      diceInHolder = appState.dicePool;
    }

    return Card(
      child: SizedBox(
        width: 200, // increase width so multiple dice fit
        height: 120,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(holderType.displayName, style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: diceInHolder.map((die) {
                      return ClipPath(
                        clipper: PointyHexagonClipper(),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final diceSize =
                                min(
                                      constraints.maxWidth,
                                      constraints.maxHeight,
                                    ) /
                                    4 -
                                4; // adjust size based on available space
                            final dieLabel = holderType == DiceHolderType.jail ? 'Restore die to pool' : 'Select die';
                            return Semantics(
                              label: dieLabel,
                              button: true,
                              child: Tooltip(
                              message: dieLabel,
                              child: InkWell(
                              onTap: () {
                                appState.onTapDieInHolder(die, holderType);
                              },
                              child: SizedBox(
                                width: diceSize,
                                height: diceSize,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    if (die.rivAsset.contains('black') &&
                                        Theme.of(context).brightness == Brightness.dark)
                                      Center(
                                        child: Container(
                                          width: diceSize * 0.8,
                                          height: diceSize * 0.8,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: RadialGradient(
                                              colors: [
                                                Colors.white.withValues(alpha: 0.8),
                                                Colors.white.withValues(alpha: 0.0),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    RiveSimpleAsset(
                                      assetPath: die.rivAsset,
                                      fit: rive.Fit.cover,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ),
                            );
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DiceHolderCardD100 extends StatelessWidget {
  // A card that holds a die. The die can be any type of die (d4, d6, d8, d10, d12, d20).
  // The card should display the die
  final DiceHolderType holderType;

  const DiceHolderCardD100({super.key, required this.holderType});

  @override
  Widget build(BuildContext context) {
    var appState = context.watch<CoCGameState>();
    var diceInHolder = <D100Die>[];
    if (holderType == DiceHolderType.jail) {
      // Use diceJail instead of dicePool
      diceInHolder = appState.diceJailD100;
    } else {
      diceInHolder = appState.dicePoolD100;
    }

    return Card(
      child: SizedBox(
        width: 200, // increase width so multiple dice fit
        height: 120,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(holderType.displayName, style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: diceInHolder.map((die) {
                      return ClipPath(
                        clipper: PointyHexagonClipper(),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final diceSize =
                                min(
                                      constraints.maxWidth,
                                      constraints.maxHeight,
                                    ) /
                                    4 -
                                4; // adjust size based on available space
                            final dieLabel = holderType == DiceHolderType.jail ? 'Restore die to pool' : 'Select die';
                            return Semantics(
                              label: dieLabel,
                              button: true,
                              child: Tooltip(
                              message: dieLabel,
                              child: InkWell(
                              onTap: () {
                                appState.onTapDieInHolderD100(die, holderType);
                              },
                              child: SizedBox(
                                width: diceSize,
                                height: diceSize,
                                child: Image.asset(
                                  die.imageAsset,
                                  fit: BoxFit.cover,
                                  semanticLabel: 'D100 die',
                                ),
                              ),
                            ),
                            ),
                            );
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
