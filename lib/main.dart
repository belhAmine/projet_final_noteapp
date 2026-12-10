import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'services/theme_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await ThemeService.instance.charger();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService.instance,

      builder: (context, child) {
        return MaterialApp(
          title: 'NotesApp',
          debugShowCheckedModeBanner: false,

          themeMode: ThemeService.instance.themeMode,
          themeAnimationDuration: Duration.zero,

          // MODE CLAIR
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,

            scaffoldBackgroundColor: const Color(0xFFF5F3FC),

            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6D5CE8),
              brightness: Brightness.light,
            ),

            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFF5F3FC),
              foregroundColor: Color(0xFF1C2540),
              elevation: 0,
            ),

            navigationBarTheme: const NavigationBarThemeData(
              backgroundColor: Colors.white,
              indicatorColor: Color(0xFFE7E0FF),
            ),

            cardTheme: const CardThemeData(color: Colors.white, elevation: 0),

            dividerColor: const Color(0xFFECEAF5),
          ),

          // MODE SOMBRE
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,

            scaffoldBackgroundColor: const Color(0xFF111827),

            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6D5CE8),
              brightness: Brightness.dark,
              surface: const Color(0xFF1F2937),
            ),

            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF111827),
              foregroundColor: Color(0xFFF8FAFC),
              elevation: 0,
            ),

            navigationBarTheme: const NavigationBarThemeData(
              backgroundColor: Color(0xFF1F2937),
              indicatorColor: Color(0xFF43328C),
            ),

            cardTheme: const CardThemeData(
              color: Color(0xFF1F2937),
              elevation: 0,
            ),

            dividerColor: const Color(0xFF374151),
          ),

          home: const SplashScreen(),
        );
      },
    );
  }
}
