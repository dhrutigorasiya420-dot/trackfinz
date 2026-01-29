import 'package:flutter/material.dart';

class AddSpendScreen extends StatefulWidget {
  const AddSpendScreen({super.key});

  @override
  State<AddSpendScreen> createState() => _AddSpendScreenState();
}

class _AddSpendScreenState extends State<AddSpendScreen> {
  final TextEditingController amountCtrl = TextEditingController();
  final TextEditingController noteCtrl = TextEditingController();

  bool isRepetitive = false;
  bool includeInGoal = false;

  int repeatEvery = 1;
  String repeatUnit = "Day";
  String endType = "Forever";
  int endTimes = 1;
  DateTime? endDate;

  final List<Map<String, dynamic>> categories = [
    {"name": "General", "icon": Icons.grid_view, "color": Colors.green},
    {"name": "Food", "icon": Icons.fastfood, "color": Colors.orange},
    {"name": "Party", "icon": Icons.cake, "color": Colors.purple},
    {"name": "Charity", "icon": Icons.favorite, "color": Colors.pink},
    {"name": "Movies", "icon": Icons.movie, "color": Colors.black},
    {"name": "Shopping", "icon": Icons.shopping_bag, "color": Colors.blue},
  ];

  Map<String, dynamic>? selectedCategory;

  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    selectedCategory = categories.first;
  }

  void _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => selectedDate = date);
  }

  void _pickTime() async {
    final time =
        await showTimePicker(context: context, initialTime: selectedTime);
    if (time != null) setState(() => selectedTime = time);
  }

  // ---------- SAVE SPEND (FIXED) ----------
  void _saveSpend() {
    if (amountCtrl.text.trim().isEmpty) return;

    Navigator.pop(context, {
      'title': selectedCategory!['name'],
      'amount': double.parse(amountCtrl.text),
      'isIncome': false,
      'date': DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      ).toIso8601String(),
      'icon': selectedCategory!['icon'].codePoint,
      'includeInGoals': includeInGoal,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text("Add Spend"),
        leading: const BackButton(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // -------- TOGGLE --------
              LayoutBuilder(
                builder: (context, constraints) {
                  return ToggleButtons(
                    constraints: BoxConstraints(
                      minWidth: constraints.maxWidth / 2 - 4,
                      minHeight: 42,
                    ),
                    borderRadius: BorderRadius.circular(30),
                    isSelected: [!isRepetitive, isRepetitive],
                    onPressed: (index) {
                      setState(() => isRepetitive = index == 1);
                    },
                    selectedColor: Colors.white,
                    fillColor: Colors.black,
                    children: const [
                      Text("One Time"),
                      Text("Repetitive"),
                    ],
                  );
                },
              ),

              if (isRepetitive) const SizedBox(height: 16),

              // -------- AMOUNT --------
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: "Enter amount",
                  filled: true,
                  fillColor: Colors.grey.shade200,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // -------- CATEGORY --------
              SizedBox(
                height: 82,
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
                            radius: 28,
                            backgroundColor:
                                isSelected ? cat['color'] : Colors.grey[300],
                            child: Icon(
                              cat['icon'],
                              color: isSelected ? Colors.white : Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(cat['name'],
                              style: const TextStyle(fontSize: 12)),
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
                decoration: const InputDecoration(
                  labelText: "Note",
                  prefixIcon: Icon(Icons.edit),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              // -------- GOALS --------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Include in Goals"),
                  Switch(
                    value: includeInGoal,
                    onChanged: (v) => setState(() => includeInGoal = v),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // -------- DATE & TIME --------
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                          "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.access_time),
                      label: Text(selectedTime.format(context)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // -------- SAVE --------
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: _saveSpend,
                  child: const Text(
                    "Save Spend",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
