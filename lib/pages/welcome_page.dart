import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:alices_fateful_dice/widgets/ui_elements.dart' as ui_elements;

class WelcomePage extends StatelessWidget {
  final Function(int) onNavigate;
  
  const WelcomePage({
    super.key,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Alice\'s Fateful Dice',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose your game system',
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                // Any dice Section
                _GameSystemSection(
                  title: 'Custom Dice Rolls',
                  icon: FontAwesomeIcons.dice,
                  children: [
                    ui_elements.GameButton(
                      label: 'Custom Dice Rolls',
                      icon: Icon(FontAwesomeIcons.dice),
                      onPressed: () => onNavigate(1),
                      alignment: Alignment.centerLeft,
                    ),
                  ],
                ),
                // D&D Section
                _GameSystemSection(
                  title: 'Dungeons & Dragons',
                  icon: FontAwesomeIcons.dragon,
                  children: [
                    ui_elements.GameButton(
                      label: 'D20 Checks',
                      icon: Icon(FontAwesomeIcons.diceD20),
                      onPressed: () => onNavigate(2),
                      alignment: Alignment.centerLeft,
                    ),
                    const SizedBox(height: 12),
                    ui_elements.GameButton(
                      label: 'Ability Checks & Saving Throws',
                      icon: ColorFiltered(
                        colorFilter: ColorFilter.mode(
                          Theme.of(context).colorScheme.onSurface,
                          BlendMode.srcIn,
                        ),
                        child: Image.asset('assets/ability.png', width: 24, height: 24, semanticLabel: 'Ability check icon'),
                      ),
                      onPressed: () => onNavigate(3),
                      alignment: Alignment.centerLeft,
                    ),
                    const SizedBox(height: 12),
                    ui_elements.GameButton(
                      label: 'Roll Damage',
                      icon: ColorFiltered(
                        colorFilter: ColorFilter.mode(
                          Theme.of(context).colorScheme.onSurface,
                          BlendMode.srcIn,
                        ),
                        child: Image.asset('assets/damage.png', width: 24, height: 24, semanticLabel: 'Damage icon'),
                      ),
                      onPressed: () => onNavigate(4),
                      alignment: Alignment.centerLeft,
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // Call of Cthulhu Section
                _GameSystemSection(
                  title: 'Call of Cthulhu',
                  icon: FontAwesomeIcons.octopusDeploy,
                  children: [
                    ui_elements.GameButton(
                      label: 'D100 Checks',
                      icon: Icon(Icons.psychology),
                      onPressed: () => onNavigate(5),
                      alignment: Alignment.centerLeft,
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // Daggerheart Section
                _GameSystemSection(
                  title: 'Daggerheart',
                  icon: Icons.favorite,
                  children: [
                    ui_elements.GameButton(
                      label: 'Duality Dice Checks',
                      icon: Icon(Icons.adjust),
                      onPressed: () => onNavigate(6),
                      alignment: Alignment.centerLeft,
                    ),
                  ],
                ),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
    );
  }
}

class _GameSystemSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _GameSystemSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 28, color: Theme.of(context).colorScheme.onSurface),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.visible,
                    softWrap: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

