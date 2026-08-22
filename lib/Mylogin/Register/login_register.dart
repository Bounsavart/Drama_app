import 'package:flutter/material.dart';
import 'package:flutter_dharma/Mylogin/My_login.dart';
import 'register.dart';

class LoginRegister extends StatefulWidget {
  const LoginRegister({super.key});

  @override
  State<LoginRegister> createState() => _LoginRegisterState();
}

class _LoginRegisterState extends State<LoginRegister> {
  bool showHome = true;
  void togglePages() {
    setState(() {
      showHome = !showHome;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (showHome) {
      return MyLogin(onTap: togglePages);
    } else {
      return Register(onTap: togglePages);
    }
  }
}
