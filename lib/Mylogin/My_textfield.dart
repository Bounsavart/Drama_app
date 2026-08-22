// ignore: file_names
import 'package:flutter/material.dart';

class MyTextfield extends StatelessWidget {
  final String labelText;
  final bool obscureText;
  final TextEditingController controller;

  final TextInputAction? textInputAction;
  final Function(String)? onSubmitted;
  const MyTextfield({
    super.key,
    required this.labelText,
    required this.obscureText,
    required this.controller,
    required this.textInputAction,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.white),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.indigoAccent, width: 2.5),
            borderRadius: BorderRadius.circular(10),
          ),
          fillColor: const Color.fromARGB(255, 238, 236, 236),
          filled: true,
          labelText: labelText,
          labelStyle: TextStyle(color: Colors.black),
          prefixIcon: Icon(Icons.person_2_outlined, color: Colors.indigoAccent),
        ),
      ),
    );
  }
}
