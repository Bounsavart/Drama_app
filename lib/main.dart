import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dharma/auth/auth_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final preferences = await SharedPreferences.getInstance();
  runApp(MyApp(isDarkMode: preferences.getBool('dark_mode') ?? false));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.isDarkMode});

  final bool isDarkMode;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.isDarkMode;
  }

  Future<void> _setDarkMode(bool value) async {
    setState(() => _isDarkMode = value);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('dark_mode', value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: AuthGate(isDarkMode: _isDarkMode, onThemeChanged: _setDarkMode),
      title: 'Dharma',
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4A855F)),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF62C28E),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF121712),
        useMaterial3: true,
      ),
    );
  }
}
