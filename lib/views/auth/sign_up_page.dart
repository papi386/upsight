import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/app_controller.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _emailController           = TextEditingController();
  final _usernameController        = TextEditingController();   // ← NEW
  final _passwordController        = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(''),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'CREATE ACCOUNT',
              style: TextStyle(
                fontSize: 32,
                color: Colors.white,
                fontFamily: 'RobotoMono',
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            // Email
            _buildTextField(_emailController, 'Email'),
            const SizedBox(height: 16),

            // Username  ← NEW
            _buildTextField(_usernameController, 'Username'),
            const SizedBox(height: 16),

            // Password
            _buildTextField(_passwordController, 'Password', obscure: true),
            const SizedBox(height: 16),

            // Confirm Password
            _buildTextField(_confirmPasswordController, 'Confirm Password', obscure: true),
            const SizedBox(height: 24),

            _buildButton('SIGN UP', _handleSignUp),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {bool obscure = false}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white, fontFamily: 'RobotoMono'),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white, fontFamily: 'RobotoMono'),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.white, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.white, width: 2),
        ),
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          elevation: 0,
          side: const BorderSide(color: Colors.white, width: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontFamily: 'RobotoMono',
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _handleSignUp() async {
    // ── Validation ──────────────────────────────────────────────
    if (_usernameController.text.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a username', style: TextStyle(fontFamily: 'RobotoMono')),
          backgroundColor: Color(0xFFD32F2F),
        ),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Passwords do not match', style: TextStyle(fontFamily: 'RobotoMono')),
          backgroundColor: Color(0xFFD32F2F),
        ),
      );
      return;
    }

    // ── Call controller with username ────────────────────────────
    final success = await Provider.of<AppController>(context, listen: false)
        .signupWithEmail(
      _emailController.text,
      _passwordController.text,
      _usernameController.text,   // ← NEW
    );

    if (success) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Signup failed. Email may already be taken.', style: TextStyle(fontFamily: 'RobotoMono')),
          backgroundColor: Color(0xFFD32F2F),
        ),
      );
    }
  }
}