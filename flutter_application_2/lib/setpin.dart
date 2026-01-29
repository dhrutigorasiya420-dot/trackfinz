import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home.dart';

class SetPinScreen extends StatefulWidget {
  final String userName;
  final String phoneNumber;

  const SetPinScreen({
    super.key,
    required this.userName,
    required this.phoneNumber,
  });

  @override
  State<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends State<SetPinScreen> {
  final List<TextEditingController> _pinControllers =
      List.generate(4, (_) => TextEditingController());
  final List<TextEditingController> _confirmControllers =
      List.generate(4, (_) => TextEditingController());

  final List<FocusNode> _pinFocusNodes = List.generate(4, (_) => FocusNode());
  final List<FocusNode> _confirmFocusNodes =
      List.generate(4, (_) => FocusNode());

  bool isConfirm = false;
  bool isPinAlreadySet = false;
  String savedPin = "";

  @override
  void initState() {
    super.initState();
    _checkPinStatus();
  }

  Future<void> _checkPinStatus() async {
    final prefs = await SharedPreferences.getInstance();
    isPinAlreadySet = prefs.getBool('pin_set') ?? false;
    savedPin = prefs.getString('user_pin') ?? "";
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    for (var c in _pinControllers) {
      c.dispose();
    }
    for (var c in _confirmControllers) {
      c.dispose();
    }
    for (var f in _pinFocusNodes) {
      f.dispose();
    }
    for (var f in _confirmFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String _getPin(List<TextEditingController> ctrls) {
    return ctrls.map((e) => e.text).join();
  }

  Future<void> _nextStep() async {
    final prefs = await SharedPreferences.getInstance();

    // ===== VERIFY PIN =====
    if (isPinAlreadySet) {
      final enteredPin = _getPin(_pinControllers);

      if (enteredPin == savedPin) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(
              userName: widget.userName,
              phoneNumber: widget.phoneNumber,
            ),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Incorrect PIN")),
        );
      }
      return;
    }

    // ===== CREATE PIN =====
    if (!isConfirm) {
      setState(() => isConfirm = true);
      FocusScope.of(context).requestFocus(_confirmFocusNodes[0]);
      return;
    }

    // ===== CONFIRM PIN =====
    final pin = _getPin(_pinControllers);
    final confirm = _getPin(_confirmControllers);

    if (pin != confirm) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("PIN does not match")),
      );
      return;
    }

    await prefs.setString('user_pin', pin);
    await prefs.setBool('pin_set', true);
    await prefs.setString('user_name', widget.userName);
    await prefs.setString('phone_number', widget.phoneNumber);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          userName: widget.userName,
          phoneNumber: widget.phoneNumber,
        ),
      ),
    );
  }

  Widget _pinBox(
      int index, List<TextEditingController> ctrls, List<FocusNode> nodes) {
    return SizedBox(
      width: 55,
      height: 60,
      child: TextField(
        controller: ctrls[index],
        focusNode: nodes[index],
        keyboardType: TextInputType.number,
        obscureText: true,
        maxLength: 1,
        textAlign: TextAlign.center,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
          counterText: "",
          border: OutlineInputBorder(),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 3) {
            FocusScope.of(context).requestFocus(nodes[index + 1]);
          } else if (index == 3) {
            _nextStep();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrls = isConfirm ? _confirmControllers : _pinControllers;
    final nodes = isConfirm ? _confirmFocusNodes : _pinFocusNodes;

    return WillPopScope(
      onWillPop: () async => false, // Prevent back
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset("assets/images/setpin.png", height: 150),
              const SizedBox(height: 30),
              Text(
                isPinAlreadySet
                    ? "Enter your PIN"
                    : isConfirm
                        ? "Confirm your PIN"
                        : "Create your PIN",
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  4,
                  (i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: _pinBox(i, ctrls, nodes),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Use digits 0-4 only",
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
