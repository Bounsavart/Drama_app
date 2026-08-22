// ignore: file_names
import 'package:flutter/material.dart';
import 'package:flutter_dharma/Mylogin/My_textfield1.dart';
import 'package:flutter_dharma/auth/auth_service.dart';
import 'package:flutter_dharma/Mylogin/google_sign_in_button.dart';
import 'My_button.dart';
import 'My_textfield.dart';

class MyLogin extends StatefulWidget {
  final void Function()? onTap;

  const MyLogin({super.key, required this.onTap});

  @override
  State<MyLogin> createState() => _MyLoginState();
}

class _MyLoginState extends State<MyLogin> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _pwController = TextEditingController();
  bool _isGoogleSigningIn = false;

  @override
  void dispose() {
    _emailController.dispose();
    _pwController.dispose();
    super.dispose();
  }

  void login(BuildContext context) async {
    final authService = AuthService();

    try {
      await authService.signInWithEmailPassword(
        _emailController.text,
        _pwController.text,
      );
    } catch (e) {
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Login error"),
          content: Text(e.toString()),
        ),
      );
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isGoogleSigningIn = true);

    try {
      final credential = await AuthService().signInWithGoogle();
      if (credential == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Google sign-in was cancelled.')),
        );
      }
      // AuthGate observes authStateChanges and shows the home screen on success.
    } on AuthFailure catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _isGoogleSigningIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,

      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.message, size: 60),

          SizedBox(height: 50),
          Text("Wellcome back to my login", style: TextStyle(fontSize: 16)),

          SizedBox(height: 50),

          MyTextfield(
            labelText: "Email",
            obscureText: false,
            controller: _emailController,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => login(context),
          ),

          SizedBox(height: 10),

          MyTextfield1(
            labelText: "Password",
            obscureText: true,
            controller: _pwController,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => login(context),
          ),
          SizedBox(height: 20),

          MyButton(text: "login", onTap: () => login(context)),

          SizedBox(height: 10),
          GoogleSignInButton(
            isLoading: _isGoogleSigningIn,
            onPressed: _signInWithGoogle,
          ),

          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Not a member?", style: TextStyle(color: Colors.black)),

              GestureDetector(
                onTap: widget.onTap,
                child: Text(
                  "Register now",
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
