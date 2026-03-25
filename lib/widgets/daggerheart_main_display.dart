import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:alices_fateful_dice/widgets/dice.dart' as dice;
import 'package:alices_fateful_dice/widgets/ui_elements.dart' as ui_elements;
import 'package:alices_fateful_dice/widgets/roll_history_grid.dart';
import 'dart:math' as math;
import 'package:alices_fateful_dice/state/dagger_state.dart';

import 'package:alices_fateful_dice/widgets/daggerheart_dice_displays.dart';
import 'package:alices_fateful_dice/widgets/daggerheart_roll_buttons.dart';
import 'package:alices_fateful_dice/widgets/daggerheart_stats.dart';
import 'package:alices_fateful_dice/widgets/crit_shake.dart';

/// Main display widget for Daggerheart duality dice.
/// Shows the Hope and Fear D12 dice, optional D6 for advantage/disadvantage,
/// roll buttons, roll history grid, and statistics.
class DisplayD12HopeFear extends StatelessWidget {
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

  /// true = advantage, false = disadvantage, null = normal roll
  final bool? advantage;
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
                CritShake(
                  rollCounter: appState.rollCounter,
                  critType: (appState.currentD12HopeRoll == appState.currentD12FearRoll &&
                          appState.currentD12HopeRoll != 0)
                      ? CritType.success
                      : null,
                  child: _diceArea(context, maxWidth),
                ),
                if (appState.d12rollsHopeFear.isNotEmpty)
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: const Icon(Icons.share, size: 18),
                      tooltip: 'Share last roll',
                      onPressed: () {
                        final text = appState.d12rollsHopeFear.last.toShareString();
                        Share.share(text);
                      },
                    ),
                  ),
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
                            child: _buildRollHistoryGrid(context, appState, maxWidth),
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

  Widget _diceArea(BuildContext context, double maxWidth) {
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
                  rollCounter: appState.rollCounter,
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
                  rollCounter: appState.rollCounter,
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
                    rollCounter: appState.rollCounter,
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
  Widget _buildRollHistoryGrid(BuildContext context, DaggerheartGameState appState, double maxWidth) {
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
      shareStringBuilder: (roll) => roll.toShareString(),
      chipColorBuilder: (roll) {
        if (roll == null || roll.rollHope == null) return Theme.of(context).colorScheme.surfaceContainerHigh;
        // Daggerheart: amber when Hope equals Fear (critical)
        if (roll.rollHope == roll.rollFear) return Colors.amber[300];
        return Theme.of(context).colorScheme.surfaceContainerHigh;
      },
      chipBuilder: (context, roll, index, chipWidth) {
        if (roll == null || roll.rollHope == null) {
          return const SizedBox(height: 20, child: Center(child: Text('')));
        }
        
        final total = (roll.rollHope ?? 0) + (roll.rollFear ?? 0) + (roll.rollD6 ?? 0);
        const breakdownFontSize = 12.0;
        const totalFontSize = 14.0;
        
        final isCrit = roll.rollHope == roll.rollFear;
        final textColor = isCrit ? Colors.black : Theme.of(context).colorScheme.onSurface;
        final dimColor = isCrit ? Colors.black54 : Theme.of(context).colorScheme.onSurfaceVariant;
        
        final hopeOrFear = roll.withHope == true
            ? 'with Hope'
            : roll.withHope == false
                ? 'with Fear'
                : '';
        final d6Part = (roll.rollD6 ?? 0) != 0 ? ', D6: ${roll.rollD6}' : '';
        final tooltip = 'Hope: ${roll.rollHope}, Fear: ${roll.rollFear}$d6Part = $total $hopeOrFear';
        
        return Tooltip(
          message: tooltip,
          child: SizedBox(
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
                              color: roll.withHope == true ? Colors.black : textColor,
                            ),
                          ),
                        ),
                        Text(
                          roll.rollHope == null ? '' : ' + ',
                          style: TextStyle(color: dimColor, fontSize: breakdownFontSize),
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
                              color: roll.withHope == false ? Colors.black : textColor,
                            ),
                          ),
                        ),
                        // D6 bonus/penalty
                        if ((roll.rollD6 ?? 0) != 0)
                          Text(
                            (roll.rollD6 ?? 0) > 0 ? ' + ${roll.rollD6}' : ' - ${-(roll.rollD6 ?? 0)}',
                            style: TextStyle(color: dimColor, fontSize: breakdownFontSize),
                          ),
                        // Total
                        if (roll.rollHope != null && roll.rollFear != null)
                          Text(
                            ' = $total',
                            style: TextStyle(
                              color: textColor,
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
                    style: TextStyle(
                      color: textColor,
                      fontSize: totalFontSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        );
      },
    );
  }
}
