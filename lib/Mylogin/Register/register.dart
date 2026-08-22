import 'package:flutter/material.dart';
import 'package:flutter_dharma/Mylogin/My_button.dart';
import 'package:flutter_dharma/Mylogin/My_textfield.dart';
import 'package:flutter_dharma/Mylogin/My_textfield1.dart';

class Register extends StatelessWidget {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _pwController = TextEditingController();
  final TextEditingController _confirmpwController = TextEditingController();

  final void Function()? onTap;
  Register({super.key, required this.onTap});

  void register(BuildContext context) {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,

      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.message,
            size: 60,
            color: Theme.of(context).colorScheme.primary,
          ),

          SizedBox(height: 50),
          Text(
            "Let's create an account for you",
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 16,
            ),
          ),

          SizedBox(height: 50),

          MyTextfield(
            labelText: "Email",
            obscureText: false,
            controller: _emailController,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => register(context),
          ),

          SizedBox(height: 10),

          MyTextfield1(
            labelText: "Password",
            obscureText: true,
            controller: _pwController,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => register(context),
          ),

          SizedBox(height: 10),

          MyTextfield1(
            labelText: "Confirm password",
            obscureText: true,
            controller: _confirmpwController,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => register(context),
          ),
          SizedBox(height: 10),

          MyButton(text: "register", onTap: () => register(context)),

          SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Alredy have an account?",
                style: TextStyle(color: Colors.black),
              ),

              GestureDetector(
                onTap: onTap,
                child: Text(
                  "Login now",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
