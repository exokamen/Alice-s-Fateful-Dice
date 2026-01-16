import 'package:flutter/material.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/widgets/ui_elements.dart';
import 'package:alices_fateful_dice/widgets/roll_history_grid.dart';
import 'dart:math' as math;
import 'package:alices_fateful_dice/state/dagger_state.dart';
import 'package:alices_fateful_dice/widgets/ui_elements.dart' as ui_elements;

class DisplayD12HopeFear extends StatelessWidget {
  // Displays the two D12 dice (Hope and Fear), the current rolls, and buttons to roll with advantage/disadvantage
  // Also shows the D6 die if rolling with advantage/disadvantage.
  // Shows the last 10 rolls above the dice.
  const DisplayD12HopeFear({
    super.key,
    required this.advantage,
    required this.d12Hope,
    required this.d12Fear,
    this.d6,
    required this.appState,
    required this.icon,
    this.maxSize = 175,
  });

  final bool?
  advantage; // true = advantage, false = disadvantage, null = normal
  final dice.D12Die d12Hope;
  final dice.D12Die d12Fear;
  final dice.D6Die? d6;
  final DaggerheartGameState appState;
  final IconData icon;
  final double maxSize;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title Card
                ui_elements.PageTitleCard(
                  icon: Icons.favorite,
                  title: 'Daggerheart Duality Dice',
                ),
                // Always reserve the dice area with fixed height
                diceArea(context, maxWidth),
                const SizedBox(height: 12),

                // Action buttons bar (responsive)
                DisplayRollButtons(appState: appState, icon: icon),
                const SizedBox(height: 12),

                // Roll History & Statistics section (unified card)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(bottom: 10.0),
                          child: Text(
                            'Roll History & Statistics',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        // Roll history chips
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10.0),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: maxWidth * 0.95,
                            ),
                            child: _buildRollHistoryGrid(appState, maxWidth),
                          ),
                        ),
                        // Statistics card in responsive wrap
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            runAlignment: WrapAlignment.center,
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: math.max(240.0, math.min(maxWidth * 0.38, 320.0)),
                                  minWidth: 180,
                                ),
                                child: DaggerheartRollStatsCard(appState: appState),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget diceArea(BuildContext context, double maxWidth) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Compute die sizes based on screen width only.
        // Always reserve space for 3 items: D12 (Hope), D12 (Fear), D6.
        final availableWidth = constraints.maxWidth;
        const numItems = 3;
        const gapWidth = 6.0;
        const totalGaps = (numItems - 1) * gapWidth;
        const sidePadding = 4.0;
        final usableWidth = availableWidth - totalGaps - sidePadding;
        final perDieWidth = usableWidth / numItems;

        final d12Size = math.max(60.0, math.min(perDieWidth, maxSize));
        final d6Size = math.max(36.0, math.min(perDieWidth, d12Size * 0.6));

        return SizedBox(
          height: d12Size,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: d12Size,
                height: d12Size,
                child: DisplayHopeD12(
                  d12Hope: d12Hope,
                  appState: appState,
                  size: d12Size,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: d12Size,
                height: d12Size,
                child: DisplayFearD12(
                  d12Fear: d12Fear,
                  appState: appState,
                  size: d12Size,
                ),
              ),
              const SizedBox(width: 8),
              Visibility(
                visible: advantage != null,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: SizedBox(
                  width: d6Size,
                  height: d6Size,
                  child: DisplayAdvDisD6(
                    advantage: advantage,
                    appState: appState,
                    size: d6Size,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Builds the roll history grid using the generic RollHistoryGrid widget.
  Widget _buildRollHistoryGrid(DaggerheartGameState appState, double maxWidth) {
    // Calculate approximate chip width to determine if full breakdown fits
    int columns;
    if (maxWidth >= 600) {
      columns = 5;
    } else if (maxWidth >= 360) {
      columns = 3;
    } else {
      columns = 2;
    }
    final approxChipWidth = maxWidth / columns;
    final showFullBreakdown = approxChipWidth > 120;
    
    return RollHistoryGrid<dice.RollInfoDaggerheart>(
      rolls: appState.d12rollsHopeFear,
      config: RollHistoryGridConfig(
        wideBreakpoint: 600,
        mediumBreakpoint: 360,
        wideColumns: 5,
        mediumColumns: 3,
        narrowColumns: 2,
      ),
      emptyRollFactory: () => dice.RollInfoDaggerheart(null),
      isEmptyRoll: (roll) => roll.rollHope == null,
      chipColorBuilder: (roll) {
        if (roll == null || roll.rollHope == null) return Colors.grey[200];
        // Daggerheart: amber when Hope equals Fear (critical)
        if (roll.rollHope == roll.rollFear) return Colors.amber[300];
        return Colors.grey[200];
      },
      chipBuilder: (context, roll, index, chipWidth) {
        if (roll == null || roll.rollHope == null) {
          return const SizedBox(height: 20, child: Center(child: Text('')));
        }
        
        final total = (roll.rollHope ?? 0) + (roll.rollFear ?? 0) + (roll.rollD6 ?? 0);
        const breakdownFontSize = 12.0;
        const totalFontSize = 14.0;
        
        return SizedBox(
          height: 20,
          child: Center(
            child: showFullBreakdown
                // Wide: show full breakdown (Hope + Fear + D6 = Total)
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Hope die
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: roll.withHope == true
                                ? const Color.fromARGB(255, 85, 172, 243)
                                : Colors.transparent,
                          ),
                          child: Text(
                            roll.rollHope?.toString() ?? '',
                            style: TextStyle(
                              fontSize: breakdownFontSize,
                              fontWeight: roll.chosen == roll.rollHope ? FontWeight.bold : FontWeight.normal,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Text(
                          roll.rollHope == null ? '' : ' + ',
                          style: const TextStyle(color: Colors.black54, fontSize: breakdownFontSize),
                        ),
                        // Fear die
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: roll.withHope == false ? Colors.red[300] : Colors.transparent,
                          ),
                          child: Text(
                            roll.rollFear?.toString() ?? '',
                            style: TextStyle(
                              fontSize: breakdownFontSize,
                              fontWeight: roll.chosen == roll.rollFear ? FontWeight.bold : FontWeight.normal,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        // D6 bonus/penalty
                        if ((roll.rollD6 ?? 0) != 0)
                          Text(
                            (roll.rollD6 ?? 0) > 0 ? ' + ${roll.rollD6}' : ' - ${-(roll.rollD6 ?? 0)}',
                            style: const TextStyle(color: Colors.black54, fontSize: breakdownFontSize),
                          ),
                        // Total
                        if (roll.rollHope != null && roll.rollFear != null)
                          Text(
                            ' = $total',
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: breakdownFontSize,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  )
                // Narrow: show only total
                : Text(
                    '$total',
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: totalFontSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class DisplayRollButtons extends StatelessWidget {
  const DisplayRollButtons({
    super.key,
    required this.appState,
    required this.icon,
  });

  final DaggerheartGameState appState;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;

        if (wide) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: ElevatedButtonActionRoll(appState: appState, icon: icon),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButtonAdvantageRoll(appState: appState),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButtonDisadvRoll(appState: appState),
              ),
            ],
          );
        } else {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButtonActionRoll(appState: appState, icon: icon),
              const SizedBox(height: 12),
              ElevatedButtonAdvantageRoll(appState: appState),
              const SizedBox(height: 12),
              ElevatedButtonDisadvRoll(appState: appState),
            ],
          );
        }
      },
    );
  }
}

class ElevatedButtonDisadvRoll extends StatelessWidget {
  const ElevatedButtonDisadvRoll({super.key, required this.appState});

  final DaggerheartGameState appState;

  @override
  Widget build(BuildContext context) {
    return GameButton(
      onPressed: () {
        var advantage = false;
        appState.rollD12HopeFear(advantage);
      },
      icon: const Icon(Icons.arrow_downward),
      label: 'Disadvantage',
    );
  }
}

class ElevatedButtonAdvantageRoll extends StatelessWidget {
  const ElevatedButtonAdvantageRoll({super.key, required this.appState});

  final DaggerheartGameState appState;

  @override
  Widget build(BuildContext context) {
    return GameButton(
      onPressed: () {
        var advantage = true;
        appState.rollD12HopeFear(advantage);
      },
      icon: const Icon(Icons.arrow_upward),
      label: 'Advantage',
    );
  }
}

class ElevatedButtonActionRoll extends StatelessWidget {
  const ElevatedButtonActionRoll({
    super.key,
    required this.appState,
    required this.icon,
  });

  final DaggerheartGameState appState;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return GameButton(
      onPressed: () {
        bool? advantage; // normal roll
        appState.rollD12HopeFear(advantage);
      },
      icon: Icon(icon),
      label: 'Action Roll',
    );
  }
}

class DaggerheartRollStatsCard extends StatelessWidget {
  const DaggerheartRollStatsCard({super.key, required this.appState});

  final DaggerheartGameState appState;

  @override
  Widget build(BuildContext context) {
    var meanHope = '0';
    var meanFear = '0';
    var meanTotal = '0';
    var critCount = '0';
    var hopePercent = '0';
    var fearPercent = '0';

    final nonNullRolls = appState.d12rollsHopeFear.where((r) => r.rollHope != null && r.rollFear != null).toList();
    if (nonNullRolls.isNotEmpty) {
      meanHope = (nonNullRolls.map((r) => r.rollHope!).reduce((a, b) => a + b) / nonNullRolls.length).toStringAsFixed(2);
      meanFear = (nonNullRolls.map((r) => r.rollFear!).reduce((a, b) => a + b) / nonNullRolls.length).toStringAsFixed(2);
      final totals = nonNullRolls.map((r) => (r.rollHope ?? 0) + (r.rollFear ?? 0) + (r.rollD6 ?? 0)).toList();
      meanTotal = (totals.reduce((a, b) => a + b) / totals.length).toStringAsFixed(2);
      critCount = nonNullRolls.where((r) => r.rollHope == r.rollFear).length.toString();
      
      final hopeWins = nonNullRolls.where((r) => r.withHope == true).length;
      final fearWins = nonNullRolls.where((r) => r.withHope == false).length;
      hopePercent = ((hopeWins / nonNullRolls.length) * 100).toStringAsFixed(1);
      fearPercent = ((fearWins / nonNullRolls.length) * 100).toStringAsFixed(1);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statistics',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildStatRow('Mean Hope', meanHope),
            const SizedBox(height: 6),
            _buildStatRow('Mean Fear', meanFear),
            const SizedBox(height: 6),
            _buildStatRow('Mean Total', meanTotal),
            const SizedBox(height: 6),
            _buildStatRow('Crits', critCount),
            const SizedBox(height: 6),
            _buildStatRow('Rolled with Hope', '$hopePercent%'),
            const SizedBox(height: 6),
            _buildStatRow('Rolled with Fear', '$fearPercent%'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ],
    );
  }
}

class DisplayAdvDisD6 extends StatelessWidget {
  const DisplayAdvDisD6({
    super.key,
    required this.advantage,
    required this.appState,
    this.size = 100,
  });

  final bool? advantage;
  final DaggerheartGameState appState;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fontSize = size * 0.32;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset('assets/d6.png', fit: BoxFit.contain),
          if (appState.d12rollsHopeFear.isNotEmpty)
            Text(
              advantage == true
                  ? '+${appState.d12rollsHopeFear.last.rollD6 ?? 0}  '
                  : '${appState.d12rollsHopeFear.last.rollD6 != null
                        ? appState.d12rollsHopeFear.last.rollD6! < 0
                              ? appState.d12rollsHopeFear.last.rollD6
                              : '+${appState.d12rollsHopeFear.last.rollD6}'
                        : ''}  ',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: const [
                  Shadow(
                    offset: Offset(0, 0),
                    blurRadius: 8,
                    color: Colors.black,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class DisplayFearD12 extends StatelessWidget {
  const DisplayFearD12({
    super.key,
    required this.d12Fear,
    required this.appState,
    this.size = 125,
  });

  final dice.D12Die d12Fear;
  final DaggerheartGameState appState;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fontSize = size * 0.32;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(d12Fear.pngAsset, fit: BoxFit.contain),
          Text(
            appState.currentD12FearRoll == 0
                ? ''
                : '${appState.currentD12FearRoll}  ',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: const [
                Shadow(
                  offset: Offset(0, 0),
                  blurRadius: 8,
                  color: Colors.black,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DisplayHopeD12 extends StatelessWidget {
  const DisplayHopeD12({
    super.key,
    required this.d12Hope,
    required this.appState,
    this.size = 150,
  });

  final dice.D12Die d12Hope;
  final DaggerheartGameState appState;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fontSize = size * 0.32;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(d12Hope.pngAsset, fit: BoxFit.contain),
          Text(
            appState.currentD12HopeRoll == 0
                ? ''
                : '${appState.currentD12HopeRoll}  ',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: const [
                Shadow(
                  offset: Offset(0, 0),
                  blurRadius: 8,
                  color: Colors.black,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Last10RollsHopeFear extends StatelessWidget {
  // Shows the last 10 (actually 9) rolls as Chips, with the chosen roll in bold

  const Last10RollsHopeFear({super.key, required this.appState});

  final DaggerheartGameState appState;

  @override
  Widget build(BuildContext context) {
    var last9HopeFearRolls = appState.d12rollsHopeFear.reversed
        .take(9)
        .toList();
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (appState.d12rollsHopeFear.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final available = constraints.maxWidth;
                final width = math.min(550.0, available);
                return ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: last9HopeFearRolls
                        .map(
                          (rollInfo) => Chip(
                            label: SizedBox(
                              width: 120,
                              height: 20,
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(6),
                                        color: rollInfo.withHope == true
                                            ? const Color.fromARGB(
                                                255,
                                                85,
                                                172,
                                                243,
                                              )
                                            : Colors.transparent,
                                      ),
                                      child: Text(
                                        rollInfo.rollHope.toString(),
                                        style: TextStyle(
                                          fontWeight:
                                              rollInfo.chosen ==
                                                  rollInfo.rollHope
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                    const Text(
                                      ' + ',
                                      style: TextStyle(color: Colors.black54),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(6),
                                        color: rollInfo.withHope == false
                                            ? Colors.red[300]
                                            : Colors.transparent,
                                      ),
                                      child: Text(
                                        rollInfo.rollFear.toString(),
                                        style: TextStyle(
                                          fontWeight:
                                              rollInfo.chosen ==
                                                  rollInfo.rollFear
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                    if (rollInfo.rollD6 != 0)
                                      Text(
                                        rollInfo.rollD6! > 0
                                            ? ' + ${rollInfo.rollD6}'
                                            : ' - ${-rollInfo.rollD6!}',
                                        style: const TextStyle(
                                          color: Colors.black54,
                                        ),
                                      ),
                                    Text(
                                      " = ${(rollInfo.rollFear ?? 0) + (rollInfo.rollHope ?? 0) + (rollInfo.rollD6 ?? 0)}",
                                      style: const TextStyle(
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            backgroundColor:
                                rollInfo.rollHope == rollInfo.rollFear
                                ? Colors.amber[300]
                                : Colors.grey[300],
                          ),
                        )
                        .toList(),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
