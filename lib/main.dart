import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:gabys_wonderful_app/state/dnd_state.dart';
import 'package:gabys_wonderful_app/state/coc_state.dart';
import 'package:gabys_wonderful_app/state/dagger_state.dart';
import 'package:gabys_wonderful_app/widgets/sidebar.dart';

import 'pages/dnd_page.dart'; 
import 'pages/d20_checks_page.dart'; // Import the D20ChecksPage
import 'pages/roll_ability_checks_page.dart';
import 'pages/roll_damage_page.dart';
import 'pages/cocthulhu_page.dart';
import 'pages/daggerheart_page.dart';

void main() {
  // Ensure Flutter binding is initialized before calling SystemChrome
  WidgetsFlutterBinding.ensureInitialized();
  // Enable edge-to-edge rendering so the app can properly handle system UI insets.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(DiceApp());
}

class DiceApp extends StatelessWidget {
  const DiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => DnDGameState()),
        ChangeNotifierProvider(create: (context) => CoCGameState()),
        ChangeNotifierProvider(create: (context) => DaggerheartGameState()),
      ],
      child: MaterialApp(
        title: "Alice's Fateful Dice",
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 53, 96, 67)),
        ),
        home: MyHomePage(),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // Default to D20 Checks page on app launch
  var selectedIndex = 1;
  late bool isSidebarVisible;

  @override
  void initState() {
    super.initState();
    // Do not call MediaQuery.of(context) here because the element
    // tree (and inherited widgets) isn't fully available yet.
    // Set a sensible default and compute the real value after the
    // first frame when MediaQuery is available.
    isSidebarVisible = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final screenWidth = MediaQuery.of(context).size.width;
      setState(() {
        isSidebarVisible = screenWidth >= 600;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget page;
    switch (selectedIndex) {
      case 0:
        page = DnDPage();
        break;
      case 1: 
        page = D20ChecksPage();
        break;
      case 2:
        page = RollAbilityChecksPage(); 
        break;
      case 3:
        page = RollDamagePage(); 
        break;
      case 4:
        page = CthulhuPage(); 
        break;
      case 5:
        page = DaggerheartPage(); 
        break;
      default:
        throw UnimplementedError('no widget for $selectedIndex');
    }

    return Scaffold(
      appBar: AppBar(
        // Reduce spacing so the title sits closer to the leading icon.
        titleSpacing: 4.0,
        // Slightly increase the leading area so the outlined icon fits.
        leadingWidth: 64.0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0, right: 4.0),
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              border: Border.fromBorderSide(BorderSide(color: Colors.black, width: 1.0)),
            ),
            child: IconButton(
              icon: const Icon(FontAwesomeIcons.diceD20),
              onPressed: () {
                setState(() {
                  isSidebarVisible = !isSidebarVisible;
                });
              },
              tooltip: 'Open games',
            ),
          ),
        ),
        // Show the label near the icon; hide if the sidebar is open.
        title: LayoutBuilder(
          builder: (context, constraints) {
            if (isSidebarVisible) return const SizedBox.shrink();
            return Row(
              children: [
                Flexible(
                  child: Text(
                    'More Games',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall,
                  ),
                ),
              ],
            );
          },
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        bottom: true,
        left: false,
        right: false,
        top: false,
        child: Row(
          children: [
            // ----- COLLAPSIBLE SIDEBAR -----
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              width: isSidebarVisible ? null : 0,
              child: isSidebarVisible
                  ? ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 120,
                        maxWidth: 200,
                      ),
                      child: IntrinsicWidth(
                        child: Sidebar(
                          selectedIndex: selectedIndex,
                          onDestinationSelected: (i) {
                            setState(() => selectedIndex = i);
                          },
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            // ----- MAIN PAGE -----
            Expanded(
              child: page,
            ),
          ],
        ),
      ),
    );
  }
}