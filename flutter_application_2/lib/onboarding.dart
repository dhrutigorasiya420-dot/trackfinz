import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login.dart';
import 'setpin.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  Future<void> finish() async {
    final prefs = await SharedPreferences.getInstance();

    // Mark onboarding as completed
    await prefs.setBool('onboarding', true);

    // Check login status
    final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
    final userName = prefs.getString('user_name') ?? "";
    final phone = prefs.getString('phone') ?? "";

    if (!mounted) return;

    if (isLoggedIn) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SetPinScreen(
            userName: userName,
            phoneNumber: phone,
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),

            // 🔰 App Name
            const Text(
              "ThackFinz",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 3, 3, 3),
                letterSpacing: 1.2,
              ),
            ),

            const SizedBox(height: 10),

            const Divider(
              color: Colors.teal,
              thickness: 1,
              indent: 80,
              endIndent: 80,
            ),

            const Spacer(),

            // 🖼 Illustration
            Image.asset(
              "assets/images/woman.PNG",
              height: 260,
              fit: BoxFit.contain,
            ),

            const SizedBox(height: 30),

            // 📝 Subtitle
            RichText(
              textAlign: TextAlign.center,
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: "Your Personal ",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                    ),
                  ),
                  TextSpan(
                    text: "Finance",
                    style: TextStyle(
                      color: Colors.teal,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(
                    text: "\nAssistant",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // 🔘 Start Button
            GestureDetector(
              onTap: finish,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.teal
                      .withAlpha(153), // fixed deprecated withOpacity
                  boxShadow: [
                    BoxShadow(
                      color: Colors.teal.withAlpha(
                          153), // use withAlpha instead of withOpacity
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_forward,
                  color: Colors.black,
                  size: 30,
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
