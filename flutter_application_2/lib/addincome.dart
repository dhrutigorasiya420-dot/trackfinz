import 'package:flutter/material.dart';
import 'select_duration.dart';
import 'select_end_duration.dart';

class AddIncomeScreen extends StatefulWidget {
  const AddIncomeScreen({super.key});

  @override
  State<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends State<AddIncomeScreen> {
  final TextEditingController amountCtrl = TextEditingController();
  final TextEditingController noteCtrl = TextEditingController();

  bool isRepetitive = false;
  bool includeInGoal = false;

  int repeatEvery = 1;
  String repeatUnit = "Months";
  String endUnit = "Forever";

  final List<Map<String, dynamic>> categories = [
    {"name": "Business", "icon": Icons.business, "color": Colors.green},
    {"name": "Salary", "icon": Icons.attach_money, "color": Colors.black},
    {"name": "Property", "icon": Icons.house, "color": Colors.orange},
    {"name": "Interest", "icon": Icons.percent, "color": Colors.blue},
    {"name": "Freelance", "icon": Icons.work, "color": Colors.pink},
    {"name": "Social", "icon": Icons.group, "color": Colors.purple},
  ];

  Map<String, dynamic>? selectedCategory;

  @override
  void initState() {
    super.initState();
    selectedCategory = categories.first;
  }

  // -------- Repeat Picker --------
  Future<void> _openRepeatPicker() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SelectDurationScreen()),
    );

    if (result != null) {
      setState(() {
        repeatEvery = result['value'];
        repeatUnit = result['unit'];
      });
    }
  }

  // -------- End Duration Picker --------
  Future<void> _openEndDurationPicker() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SelectEndDurationScreen(frequency: repeatUnit),
      ),
    );

    if (result != null) {
      setState(() {
        endUnit = result['endType'];
      });
    }
  }

  // -------- SAVE INCOME (FIXED) --------
  void _saveIncome() {
    if (amountCtrl.text.trim().isEmpty) return;

    Navigator.pop(context, {
      'title': selectedCategory!['name'],
      'amount': double.parse(amountCtrl.text),
      'isIncome': true,
      'date': DateTime.now().toIso8601String(),
      'icon': selectedCategory!['icon'].codePoint,
      'includeInGoals': includeInGoal,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Income")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // -------- TOGGLE --------
            Center(
              child: ToggleButtons(
                borderRadius: BorderRadius.circular(8),
                isSelected: [!isRepetitive, isRepetitive],
                onPressed: (i) => setState(() => isRepetitive = i == 1),
                children: const [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30),
                    child: Text("One Time"),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30),
                    child: Text("Repetitive"),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // -------- REPETITIVE OPTIONS --------
            if (isRepetitive) ...[
              ListTile(
                title: const Text("Repeat Every"),
                subtitle: Text("$repeatEvery $repeatUnit"),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openRepeatPicker,
              ),
              ListTile(
                title: const Text("End Duration"),
                subtitle: Text(endUnit),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openEndDurationPicker,
              ),
            ],

            const SizedBox(height: 16),

            // -------- AMOUNT --------
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                prefixText: "₹ ",
                hintText: "Enter amount",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // -------- CATEGORY --------
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected = selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => selectedCategory = cat),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor:
                              isSelected ? cat['color'] : Colors.grey[300],
                          child: Icon(
                            cat['icon'],
                            color: isSelected ? Colors.white : Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(cat['name'], style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // -------- NOTE --------
            TextField(
              controller: noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: "Note",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // -------- GOAL --------
            SwitchListTile(
              title: const Text("Include in Goals"),
              value: includeInGoal,
              onChanged: (v) => setState(() => includeInGoal = v),
            ),

            const SizedBox(height: 20),

            // -------- SAVE --------
            ElevatedButton(
              onPressed: _saveIncome,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text("Save Income", style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
