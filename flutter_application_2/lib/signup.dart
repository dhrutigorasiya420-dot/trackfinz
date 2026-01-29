import 'package:flutter/material.dart';
import 'database/db_helper.dart';
import 'login.dart'; // Import login screen

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmPassCtrl = TextEditingController();

  final FocusNode nameFocus = FocusNode();
  final FocusNode emailFocus = FocusNode();
  final FocusNode phoneFocus = FocusNode();
  final FocusNode passFocus = FocusNode();
  final FocusNode confirmPassFocus = FocusNode();

  bool showPass = false;
  bool showConfirmPass = false;

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    passCtrl.dispose();
    confirmPassCtrl.dispose();

    nameFocus.dispose();
    emailFocus.dispose();
    phoneFocus.dispose();
    passFocus.dispose();
    confirmPassFocus.dispose();

    super.dispose();
  }

  void _createAccount() async {
    if (nameCtrl.text.isEmpty ||
        emailCtrl.text.isEmpty ||
        phoneCtrl.text.isEmpty ||
        passCtrl.text.isEmpty ||
        confirmPassCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("All fields are required")));
      return;
    }

    if (passCtrl.text != confirmPassCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Password does not match")));
      return;
    }

    await DBHelper.insertUser({
      "name": nameCtrl.text.trim(),
      "email": emailCtrl.text.trim(),
      "phone": phoneCtrl.text.trim(),
      "password": passCtrl.text.trim(),
    });

    await DBHelper.getAllUsers(); // Debug

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 60),
            Image.asset("assets/images/signup.png", height: 160),
            const SizedBox(height: 20),
            const Text("Create Account",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            _inputField("Name", Icons.person, nameCtrl, nameFocus, emailFocus),
            _inputField("Email", Icons.email, emailCtrl, emailFocus, phoneFocus,
                keyboardType: TextInputType.emailAddress),
            _inputField("Phone", Icons.phone, phoneCtrl, phoneFocus, passFocus,
                keyboardType: TextInputType.phone),
            TextField(
              controller: passCtrl,
              focusNode: passFocus,
              obscureText: !showPass,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: "Password",
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon:
                      Icon(showPass ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => showPass = !showPass),
                ),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onSubmitted: (_) =>
                  FocusScope.of(context).requestFocus(confirmPassFocus),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: confirmPassCtrl,
              focusNode: confirmPassFocus,
              obscureText: !showConfirmPass,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: "Confirm Password",
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(showConfirmPass
                      ? Icons.visibility
                      : Icons.visibility_off),
                  onPressed: () =>
                      setState(() => showConfirmPass = !showConfirmPass),
                ),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onSubmitted: (_) => _createAccount(),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _createAccount,
                child: const Text("Create Account"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputField(String hint, IconData icon, TextEditingController ctrl,
      FocusNode currentFocus, FocusNode nextFocus,
      {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: ctrl,
        focusNode: currentFocus,
        keyboardType: keyboardType,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onSubmitted: (_) => FocusScope.of(context).requestFocus(nextFocus),
      ),
    );
  }
}
