import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'onboarding.dart';
import 'login.dart';
import 'setpin.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkFlow();
  }

  Future<void> _checkFlow() async {
    final prefs = await SharedPreferences.getInstance();

    final bool seenOnboarding = prefs.getBool('onboarding') ?? false;
    final bool isLoggedIn = prefs.getBool('is_logged_in') ?? false;
    final String userName = prefs.getString('user_name') ?? "";
    final String phone = prefs.getString('phone') ?? "";

    // Delay for splash effect
    Timer(const Duration(seconds: 2), () {
      if (!mounted) return;

      if (!seenOnboarding) {
        // First-time user → onboarding
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        );
      } else if (!isLoggedIn) {
        // Not logged in → login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      } else {
        // Old user → Set PIN
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => SetPinScreen(
              userName: userName,
              phoneNumber: phone,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset(
          "assets/images/trackfinz.png",
          height: 200,
        ),
      ),
    );
  }
}
