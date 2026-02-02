import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/app_controller.dart';
import '../../utils/theme.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.midnightBlue,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Text(
              'UPSIGHT',
              style: AppTheme.heading.copyWith(fontSize: 48),
            ),
            const SizedBox(height: 40),

            // Email
            _buildTextField(_emailController, 'Email'),
            const SizedBox(height: 16),

            // Password
            _buildTextField(_passwordController, 'Password', obscure: true),
            const SizedBox(height: 24),

            // Login button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _handleLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.anomalyRed,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'LOGIN',
                  style: AppTheme.heading
                      .copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Sign up link
            Text.rich(
              TextSpan(
                text: 'Don’t have an account? ',
                style: AppTheme.body
                    .copyWith(color: AppTheme.mutedFog, fontSize: 16),
                children: [
                  TextSpan(
                    text: 'Sign Up',
                    style: AppTheme.body.copyWith(
                      color: AppTheme.neonMagenta,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () => Navigator.pushNamed(context, '/signup'),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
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
      style: AppTheme.body,
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            AppTheme.body.copyWith(color: AppTheme.mutedFog, fontSize: 16),
        filled: true,
        fillColor: AppTheme.midnightBlue,
        border: AppTheme.inputBorder,
        focusedBorder: AppTheme.inputBorderFocused,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  void _handleLogin() async {
    final success = await Provider.of<AppController>(context, listen: false)
        .loginWithEmail(_emailController.text, _passwordController.text);
    if (success) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid email or password', style: AppTheme.body),
          backgroundColor: AppTheme.deepFogBlue,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
