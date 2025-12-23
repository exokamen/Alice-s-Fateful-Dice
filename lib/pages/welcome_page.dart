import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class WelcomePage extends StatelessWidget {
  final Function(int) onNavigate;
  
  const WelcomePage({
    super.key,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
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
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose your game system',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                
                // D&D Section
                _GameSystemSection(
                  title: 'Dungeons & Dragons',
                  icon: FontAwesomeIcons.dragon,
                  children: [
                    _GameButton(
                      label: 'D20 Checks',
                      icon: Icon(FontAwesomeIcons.diceD20),
                      onPressed: () => onNavigate(1),
                    ),
                    const SizedBox(height: 12),
                    _GameButton(
                      label: 'Ability Checks & Saving Throws',
                      icon: Image.asset('assets/ability.png', width: 24, height: 24),
                      onPressed: () => onNavigate(2),
                    ),
                    const SizedBox(height: 12),
                    _GameButton(
                      label: 'Roll Damage',
                      icon: Image.asset('assets/damage.png', width: 24, height: 24),
                      onPressed: () => onNavigate(3),
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // Call of Cthulhu Section
                _GameSystemSection(
                  title: 'Call of Cthulhu',
                  icon: FontAwesomeIcons.octopusDeploy,
                  children: [
                    _GameButton(
                      label: 'D100 Checks',
                      icon: Icon(Icons.psychology),
                      onPressed: () => onNavigate(4),
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // Daggerheart Section
                _GameSystemSection(
                  title: 'Daggerheart RPG',
                  icon: Icons.favorite,
                  children: [
                    _GameButton(
                      label: 'Duality Dice Checks',
                      icon: Icon(Icons.adjust),
                      onPressed: () => onNavigate(5),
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
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 28, color: Colors.black87),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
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

class _GameButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback onPressed;

  const _GameButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: icon,
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.grey[100],
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        alignment: Alignment.centerLeft,
      ),
    );
  }
}