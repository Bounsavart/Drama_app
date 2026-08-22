import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dharma/Mylogin/Register/login_register.dart';
import 'package:flutter_dharma/Sgreen/MeditationScreen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.isDarkMode, required this.onThemeChanged});

  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasData) {
            return MeditationScreen(
              isDarkMode: isDarkMode,
              onThemeChanged: onThemeChanged,
            );
          } else {
            return const LoginRegister();
          }
        },
      ),
    );
  }
}
