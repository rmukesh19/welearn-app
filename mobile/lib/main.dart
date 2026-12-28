import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/main_shell.dart';
import 'state/app_state.dart';
import 'theme/welearn_theme.dart';
import 'widgets/welearn_animations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization skipped: $e');
  }
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const WeLearnApp(),
    ),
  );
}

class WeLearnApp extends StatefulWidget {
  const WeLearnApp({super.key});

  @override
  State<WeLearnApp> createState() => _WeLearnAppState();
}

class _WeLearnAppState extends State<WeLearnApp> {
  // Cached once so theme/tab rebuilds never re-instantiate GoogleFonts themes.
  late final ThemeData _lightTheme = WeLearnThemeData.light();
  late final ThemeData _darkTheme = WeLearnThemeData.dark();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return MaterialApp(
      key: ValueKey('welearn-auth-${app.authenticated}'),
      title: 'WeLearn',
      debugShowCheckedModeBanner: false,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: app.themeMode,
      scrollBehavior: const WeLearnScrollBehavior(),
      home: app.authenticated ? const MainShell() : const SplashScreen(),
    );
  }
}
