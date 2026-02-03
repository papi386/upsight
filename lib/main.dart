import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:upsight/views/home/intro_screen.dart';
import 'controllers/app_controller.dart';
import 'views/auth/login_page.dart';
import 'views/auth/sign_up_page.dart';
import 'views/home/home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppController()..initApp(),
      child: MaterialApp(
        title: 'Upsight',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: Colors.black,
          appBarTheme: const AppBarTheme(backgroundColor: Colors.black),
        ),
        home: const AuthWrapper(),
        routes: {
          '/login': (context) => const LoginPage(),
          '/signup': (context) => const SignUpPage(), // ← was missing
          '/home': (context) => const HomePage(),
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<AppController>(context);

    if (controller.isLoading) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.cyan)),
      );
    }

    if (controller.user != null) {
      return const HomePage();
    } else {
      return const IntroScreen();
    }
  }
}