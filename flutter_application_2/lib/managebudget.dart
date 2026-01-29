import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ManageBudgetScreen extends StatefulWidget {
  const ManageBudgetScreen({super.key});

  @override
  State<ManageBudgetScreen> createState() => _ManageBudgetScreenState();
}

class _ManageBudgetScreenState extends State<ManageBudgetScreen> {
  final TextEditingController monthlyCtrl = TextEditingController();
  final TextEditingController dailyCtrl = TextEditingController();

  final FocusNode monthlyFocus = FocusNode();
  final FocusNode dailyFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();

    final monthly = prefs.getDouble('monthly_budget') ?? 0;
    final daily = prefs.getDouble('daily_limit') ?? 0;

    if (monthly > 0) monthlyCtrl.text = monthly.toStringAsFixed(0);
    if (daily > 0) dailyCtrl.text = daily.toStringAsFixed(0);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(
        'monthly_budget', double.tryParse(monthlyCtrl.text) ?? 0);
    await prefs.setDouble('daily_limit', double.tryParse(dailyCtrl.text) ?? 0);

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.5),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        height: 5,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Center(
                      child: Text(
                        "Manage Budget",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // ===== MONTHLY =====
                    const Text("Total Monthly Budget"),
                    const SizedBox(height: 8),
                    _inputField(
                      controller: monthlyCtrl,
                      focusNode: monthlyFocus,
                      onSubmitted: (_) {
                        FocusScope.of(context).requestFocus(dailyFocus);
                      },
                    ),

                    const SizedBox(height: 20),

                    // ===== DAILY =====
                    const Text("Daily Budget Limit"),
                    const SizedBox(height: 8),
                    _inputField(
                      controller: dailyCtrl,
                      focusNode: dailyFocus,
                      onSubmitted: (_) => _save(),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          "Update",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== INPUT FIELD =====
  Widget _inputField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required Function(String) onSubmitted,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
        ],
        style: const TextStyle(fontSize: 18),
        decoration: const InputDecoration(
          border: InputBorder.none,
          prefixText: "\$ ",
        ),
        onSubmitted: onSubmitted,
      ),
    );
  }
}
