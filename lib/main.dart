import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'screens/splashscreen.dart';
import 'screens/welcome_screen.dart';
import 'screens/rootscreen.dart';
import 'screens/auth_screen.dart';
import 'screens/maps.dart'; // Siguraduhin na tama ang path ng maps screen mo

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // 1. Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 📍 2. Initialize Hive for GPS Trail Persistence (before any Hive operations)
  await Hive.initFlutter();

  // 3. Offline Map Bundling Logic
  await setupOfflineMap();

  // 4. UI Settings
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [],
  );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final prefs = await SharedPreferences.getInstance();
  final savedLocale = prefs.getString('selected_locale') ?? 'en';

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('tl')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: Locale(savedLocale),
      saveLocale: true,
      child: const AvianApp(),
    ),
  );
}

Future<void> setupOfflineMap() async {
  try {
    // Gamitin ang Documents Directory dahil ito ang ginamit natin sa MapsScreen
    final dir = await getApplicationDocumentsDirectory();
    final targetFile = File("${dir.path}/birds_map_cache.hive");

    if (!await targetFile.exists()) {
      // Load file mula sa assets/cache/
      final data = await rootBundle.load("assets/cache/birds_map_cache.hive");
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      
      await targetFile.writeAsBytes(bytes);
      print("✅ Offline map bundled successfully!");
    }
  } catch (e) {
    print("❌ Error bundling map: $e");
  }
}

class AvianApp extends StatelessWidget {
  const AvianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
      initialRoute: '/splash',
      routes: {
        '/splash': (_) => const SplashScreen(),
        '/authScreen': (_) => const AuthScreen(),
        '/welcome': (_) => const WelcomeScreen(),
        '/root': (_) => const RootScreen(),
        '/map': (_) => const MapsScreen(), // Halimbawa ng route para sa mapa
      },
    );
  }
}