import 'dart:async';

import 'package:alices_fateful_dice/pages/any_dice_page.dart';
import 'package:alices_fateful_dice/pages/welcome_page.dart';
import 'package:alices_fateful_dice/services/audio_service.dart';
import 'package:alices_fateful_dice/services/persistence_service.dart';
import 'package:alices_fateful_dice/services/theme_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:rive/rive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alices_fateful_dice/state/dnd_state.dart';
import 'package:alices_fateful_dice/state/coc_state.dart';
import 'package:alices_fateful_dice/state/dagger_state.dart';
import 'package:alices_fateful_dice/state/any_dice_state.dart';
import 'package:alices_fateful_dice/widgets/sidebar.dart';

import 'pages/d20_checks_page.dart'; // Import the D20ChecksPage
import 'pages/roll_ability_checks_page.dart';
import 'pages/roll_damage_page.dart';
import 'pages/cocthulhu_page.dart';
import 'pages/daggerheart_page.dart';

Future<void> main() async {
  // Ensure Flutter binding is initialized before calling SystemChrome
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Send all Flutter errors to Crashlytics
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  // Catch async errors not handled by Flutter
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // Initialize Rive native runtime (required for rive 0.14.x)
  try {
    await RiveNative.init();
  } catch (e, stack) {
    FirebaseCrashlytics.instance.recordError(e, stack, reason: 'RiveNative.init() failed');
  }

  // Enable edge-to-edge rendering so the app can properly handle system UI insets.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Initialize persistence
  final prefs = await SharedPreferences.getInstance();
  final persistence = PersistenceService(prefs);

  runApp(DiceApp(persistence: persistence));
}

class DiceApp extends StatelessWidget {
  final PersistenceService persistence;

  const DiceApp({super.key, required this.persistence});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<PersistenceService>.value(value: persistence),
        ChangeNotifierProvider(create: (context) => ThemeService()..initPersistence(persistence)),
        ChangeNotifierProvider(create: (context) => AudioService()..initPersistence(persistence)),
        ChangeNotifierProvider(create: (context) => AnyDiceState()..initPersistence(persistence)),
        ChangeNotifierProvider(create: (context) => DnDGameState()..initPersistence(persistence)),
        ChangeNotifierProvider(create: (context) => CoCGameState()..initPersistence(persistence)),
        ChangeNotifierProvider(create: (context) => DaggerheartGameState()..initPersistence(persistence)),
      ],
      child: Consumer<ThemeService>(
        builder: (context, themeService, _) {
          const seedColor = Color.fromARGB(255, 53, 96, 67);
          return MaterialApp(
            title: "Alice's Fateful Dice",
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: seedColor,
                brightness: Brightness.light,
              ),
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: seedColor,
                brightness: Brightness.dark,
              ),
            ),
            themeMode: themeService.themeMode,
            home: MyHomePage(),
          );
        },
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
  // Default to Welcome page on app launch
  int selectedIndex = 0;
  late bool isSidebarVisible;

  @override
  void initState() {
    super.initState();
    isSidebarVisible = false;
  }

  void _closeSidebar() {
    if (isSidebarVisible) {
      setState(() {
        isSidebarVisible = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget page;
    switch (selectedIndex) {
      case 0:
        page = WelcomePage(
          onNavigate: (index) {
            setState(() {
              selectedIndex = index;
            });
          },
        );
        break;
      case 1: 
        page = AnyDicePage();
        break;
      case 2: 
        page = D20ChecksPage();
        break;
      case 3:
        page = RollAbilityChecksPage(); 
        break;
      case 4:
        page = RollDamagePage(); 
        break;
      case 5:
        page = CthulhuPage(); 
        break;
      case 6:
        page = DaggerheartPage(); 
        break;
      default:
        throw UnimplementedError('no widget for $selectedIndex');
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        
        // Priority 1: Close sidebar if open
        if (isSidebarVisible) {
          setState(() => isSidebarVisible = false);
          return;
        }
        
        // Priority 2: Navigate to Welcome page if not already there
        if (selectedIndex != 0) {
          setState(() => selectedIndex = 0);
          return;
        }
        
        // Priority 3: Exit app
        SystemNavigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 4.0,
          leadingWidth: 64.0,
          leading: Padding(
          padding: const EdgeInsets.only(left: 8.0, right: 4.0),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.fromBorderSide(BorderSide(color: Theme.of(context).colorScheme.onSurface, width: 1.0)),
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
        title: LayoutBuilder(
          builder: (context, constraints) {
            if (isSidebarVisible) return const SizedBox.shrink();
            return Row(
              children: [
                Flexible(
                  child: Text(
                    'Select Mode',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            );
          },
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        // Handle system UI insets for edge-to-edge display (Android 15+)
        bottom: true,
        left: true,
        right: true,
        top: true,
        child: Stack(  // Changed from Row to Stack
          children: [
            // ----- MAIN PAGE (full width) -----
            Positioned.fill(
              child: page,
            ),
            // ----- OVERLAY SCRIM (tap to dismiss) -----
            if (isSidebarVisible)
              Positioned.fill(
                child: GestureDetector(
                  onTap: _closeSidebar,
                  child: Semantics(
                    label: 'Close sidebar',
                    button: true,
                    child: Container(
                      color: Colors.black54,
                    ),
                  ),
                ),
              ),
            // ----- SIDEBAR OVERLAY -----
            AnimatedPositioned(  // Changed from AnimatedContainer to AnimatedPositioned
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              left: isSidebarVisible ? 0 : -250,
              top: 0,
              bottom: 0,
              width: 200,
              child: Material(
                elevation: 8,
                child: Sidebar(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (i) {
                    setState(() {
                      selectedIndex = i;
                      isSidebarVisible = false;
                    });
                  },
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