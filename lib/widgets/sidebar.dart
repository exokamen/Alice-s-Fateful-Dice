import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:alices_fateful_dice/services/audio_service.dart';
import 'package:alices_fateful_dice/services/theme_service.dart';

class Sidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 450;

    // Responsive sizing
    final titleFontSize = isNarrow ? 13.0 : 16.0;
    final itemFontSize = isNarrow ? 12.0 : 14.0;
    final tilePadding = isNarrow ? 8.0 : 16.0;
    final childIndent = isNarrow ? 16.0 : 24.0;
    final buttonFontSize = isNarrow ? 11.0 : 14.0;
    final buttonIconSize = isNarrow ? 16.0 : 20.0;
    final buttonPaddingV = isNarrow ? 8.0 : 12.0;
    final buttonPaddingH = isNarrow ? 10.0 : 16.0;
    final bottomPadding = isNarrow ? 8.0 : 12.0;

    return Drawer(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  dense: isNarrow,
                  visualDensity: isNarrow ? VisualDensity.compact : null,
                  contentPadding: EdgeInsets.symmetric(horizontal: tilePadding),
                  title: Text(
                    "Home",
                    style: TextStyle(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () => onDestinationSelected(0),
                ),
                ListTile(
                  dense: isNarrow,
                  visualDensity: isNarrow ? VisualDensity.compact : null,
                  contentPadding: EdgeInsets.symmetric(horizontal: tilePadding),
                  title: Text(
                    "Custom Dice Rolls",
                    style: TextStyle(fontSize: titleFontSize),
                  ),
                  selected: selectedIndex == 1,
                  onTap: () => onDestinationSelected(1),
                ),
                // Collapsible section for D&D
                ExpansionTile(
                  tilePadding: EdgeInsets.symmetric(horizontal: tilePadding),
                  title: Text('D&D', style: TextStyle(fontSize: titleFontSize)),
                  childrenPadding: EdgeInsets.only(left: childIndent),
                  children: [
                    ListTile(
                      dense: isNarrow,
                      visualDensity: isNarrow ? VisualDensity.compact : null,
                      contentPadding: EdgeInsets.symmetric(horizontal: tilePadding),
                      title: Text('D20 Checks', style: TextStyle(fontSize: itemFontSize)),
                      selected: selectedIndex == 2,
                      onTap: () => onDestinationSelected(2),
                    ),
                    ListTile(
                      dense: isNarrow,
                      visualDensity: isNarrow ? VisualDensity.compact : null,
                      contentPadding: EdgeInsets.symmetric(horizontal: tilePadding),
                      title: Text('Ability Checks/\nSaving Throws', style: TextStyle(fontSize: itemFontSize)),
                      selected: selectedIndex == 3,
                      onTap: () => onDestinationSelected(3),
                    ),
                    ListTile(
                      dense: isNarrow,
                      visualDensity: isNarrow ? VisualDensity.compact : null,
                      contentPadding: EdgeInsets.symmetric(horizontal: tilePadding),
                      title: Text('Roll Damage', style: TextStyle(fontSize: itemFontSize)),
                      selected: selectedIndex == 4,
                      onTap: () => onDestinationSelected(4),
                    ),
                  ],
                ),
                ListTile(
                  dense: isNarrow,
                  visualDensity: isNarrow ? VisualDensity.compact : null,
                  contentPadding: EdgeInsets.symmetric(horizontal: tilePadding),
                  title: Text('Call of Cthulhu', style: TextStyle(fontSize: titleFontSize)),
                  selected: selectedIndex == 5,
                  onTap: () => onDestinationSelected(5),
                ),
                ListTile(
                  dense: isNarrow,
                  visualDensity: isNarrow ? VisualDensity.compact : null,
                  contentPadding: EdgeInsets.symmetric(horizontal: tilePadding),
                  title: Text('Daggerheart', style: TextStyle(fontSize: titleFontSize)),
                  selected: selectedIndex == 6,
                  onTap: () => onDestinationSelected(6),
                ),
              ],
            ),
          ),
          // Sound, haptic & theme toggles
          Padding(
            padding: EdgeInsets.symmetric(horizontal: bottomPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Consumer<AudioService>(
                  builder: (context, audio, _) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            audio.soundEnabled ? Icons.volume_up : Icons.volume_off,
                            size: buttonIconSize,
                          ),
                          tooltip: audio.soundEnabled ? 'Mute sound' : 'Unmute sound',
                          onPressed: () => audio.toggleSound(),
                        ),
                        IconButton(
                          icon: Icon(
                            audio.hapticEnabled ? Icons.vibration : Icons.smartphone,
                            size: buttonIconSize,
                          ),
                          tooltip: audio.hapticEnabled ? 'Disable haptics' : 'Enable haptics',
                          onPressed: () => audio.toggleHaptic(),
                        ),
                      ],
                    );
                  },
                ),
                Consumer<ThemeService>(
                  builder: (context, theme, _) {
                    return IconButton(
                      icon: Icon(theme.icon, size: buttonIconSize),
                      tooltip: theme.tooltip,
                      onPressed: () => theme.cycleTheme(),
                    );
                  },
                ),
              ],
            ),
          ),
          // Ko-fi button at bottom
          Padding(
            padding: EdgeInsets.all(bottomPadding),
            child: ElevatedButton.icon(
              icon: Icon(FontAwesomeIcons.mugHot, size: buttonIconSize),
              label: Text(
                isNarrow ? 'Support' : 'Toss a coin on Ko-fi',
                style: TextStyle(fontSize: buttonFontSize, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5E5B), // Ko-fi brand color
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: buttonPaddingV, horizontal: buttonPaddingH),
                elevation: 4,
              ),
              onPressed: () async {
                final Uri url = Uri.parse('https://ko-fi.com/exokamen');
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}