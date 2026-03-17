import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:alices_fateful_dice/state/dagger_state.dart';

/// Displays statistics for Daggerheart rolls including means, crit count,
/// and hope/fear win percentages.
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
            if (nonNullRolls.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: const Icon(Icons.copy, size: 16),
                    tooltip: 'Copy stats',
                    onPressed: () {
                      final text = '\u2694\uFE0F Daggerheart Session: ${nonNullRolls.length} rolls, '
                          'avg Hope $meanHope, avg Fear $meanFear, avg total $meanTotal, '
                          'crits: $critCount, Hope $hopePercent%, Fear $fearPercent%';
                      Clipboard.setData(ClipboardData(text: text));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Stats copied to clipboard'), duration: Duration(seconds: 1)),
                      );
                    },
                  ),
                ),
              ),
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
