import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'managebudget.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  double totalBudget = 0;
  double spent = 0;
  double usageRate = 0;
  double allotmentRate = 0;

  double allotted = 0;
  double used = 0;
  double remaining = 0;

  List<Map<String, dynamic>> transactions = [];
  List<double> lastWeekSpending = List.filled(7, 0);
  List<double> pastYear = List.filled(12, 0);

  final List<String> days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
  List<DateTime> weekDates = [];
  int selectedDay = 0;

  // ====== Daily limit & progress ======
  double dailyLimit = 0;
  // ===== DAILY PROGRESS (ERROR FIX ONLY) =====
  double get dailyProgress {
    if (dailyLimit <= 0) return 0;
    return spent / dailyLimit;
  }

  @override
  void initState() {
    super.initState();
    _generateWeekDates();
    _loadData();
  }

  void _generateWeekDates() {
    final now = DateTime.now();
    final sunday = now.subtract(Duration(days: now.weekday % 7));
    weekDates = List.generate(7, (i) => sunday.add(Duration(days: i)));
    selectedDay = now.weekday % 7;
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    allotted = prefs.getDouble('monthly_budget') ?? 0;
    dailyLimit = prefs.getDouble('daily_limit') ?? 0; // ✅ MAIN FIX
    totalBudget = allotted;

    final tx = prefs.getString('transactions');
    if (tx != null) {
      final decoded = jsonDecode(tx);
      if (decoded is List) {
        transactions = List<Map<String, dynamic>>.from(decoded);
      }
    }

    _calculateSpending();
  }

  void _calculateSpending() {
    final now = DateTime.now();
    double today = 0;
    double total = 0;

    lastWeekSpending = List.filled(7, 0);
    pastYear = List.filled(12, 0);

    for (var tx in transactions) {
      if (tx['isIncome'] == true) continue;

      final amount = double.tryParse(tx['amount'].toString()) ?? 0;
      final date = DateTime.tryParse(tx['date'].toString()) ?? now;

      // Today's spending
      if (date.year == now.year &&
          date.month == now.month &&
          date.day == now.day) {
        today += amount;
      }

      // Last week spending
      final diff = now.difference(date).inDays;
      if (diff >= 0 && diff < 7) {
        lastWeekSpending[date.weekday % 7] += amount;
      }

      // Past year spending
      if (date.year == now.year) {
        pastYear[date.month - 1] += amount;
      }

      total += amount;
    }

    spent = today;
    used = total;
    remaining = max(allotted - used, 0);
    usageRate = allotted > 0 ? used / allotted : 0;
    allotmentRate = totalBudget > 0 ? (allotted / totalBudget) : 0;

    setState(() {});
  }

  double _safeMax(List<double> list) {
    if (list.isEmpty) return 1;
    final max = list.reduce((a, b) => a > b ? a : b);
    return max == 0 ? 1 : max;
  }

  double _safeBarHeight(double value, double max) {
    return max > 0 ? (value / max) * 140 : 0;
  }

  @override
  Widget build(BuildContext context) {
    final maxWeek = _safeMax(lastWeekSpending);
    final maxYear = _safeMax(pastYear);

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text("My Budget"),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ManageBudgetScreen()),
                  );
                  if (result == true) _loadData();
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Manage",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // ================= BUDGET GAUGE =================
              Center(
                child: SizedBox(
                  height: 100,
                  width: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(220, 110),
                        painter: _BudgetSemiCirclePainter(
                          progress: min(dailyProgress, 1),
                          color:
                              Colors.green.withAlpha(50), // replaced deprecated
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "${(dailyProgress * 100).toStringAsFixed(0)}%",
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "\$${spent.toStringAsFixed(0)} / \$${dailyLimit.toStringAsFixed(0)}",
                            style: TextStyle(
                              fontSize: 14,
                              color: dailyProgress <= 1
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              // DATE SELECTOR
              SizedBox(
                height: 70,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: weekDates.length,
                  itemBuilder: (_, i) {
                    final selected = i == selectedDay;
                    return GestureDetector(
                      onTap: () => setState(() => selectedDay = i),
                      child: Container(
                        width: 52,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: selected ? Colors.green : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              weekDates[i].day.toString(),
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.black,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              days[i],
                              style: TextStyle(
                                fontSize: 12,
                                color: selected ? Colors.white : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),
              // TODAY CARD
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xffE6FBF6),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(color: Colors.black),
                          children: [
                            const TextSpan(text: "You can spend "),
                            TextSpan(
                              text: spent < dailyLimit
                                  ? "\$${(dailyLimit - spent).toStringAsFixed(0)} "
                                  : "\$0 ",
                              style: const TextStyle(
                                color: Color(0xff00C6A2),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(
                              text: spent < dailyLimit
                                  ? "more today"
                                  : "limit exceeded",
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Text(
                      "Normal",
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              // USAGE RATE & ALLOTMENT RATE
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _rateCard("Usage Rate", usageRate * 100, true),
                  _rateCard("Allotment Rate", allotmentRate * 100, false),
                ],
              ),

              const SizedBox(height: 24),
              // SUMMARY
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _amountColumn("Allotted", allotted),
                    _divider(),
                    _amountColumn("Used", used),
                    _divider(),
                    _amountColumn("Remaining", remaining),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              _lastWeekChart(maxWeek),
              const SizedBox(height: 24),
              _pastYearChart(maxYear),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rateCard(String title, double rate, bool isPositive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(50),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 6),
          Text(
            "${rate.toStringAsFixed(0)}%",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isPositive ? Colors.green : Colors.red,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _lastWeekChart(double maxWeek) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Last Week",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(7, (i) {
            final value = lastWeekSpending[i];
            return Expanded(
              child: Tooltip(
                message: "\$${value.toStringAsFixed(0)}",
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      height: _safeBarHeight(value, maxWeek),
                      width: 18,
                      decoration: BoxDecoration(
                        color: i == selectedDay
                            ? Colors.green
                            : Colors.greenAccent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(days[i], style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _pastYearChart(double maxYear) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec"
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Past Year",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(12, (i) {
            final value = pastYear[i];
            return Expanded(
              child: Tooltip(
                message: "\$${value.toStringAsFixed(0)}",
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      height: _safeBarHeight(value, maxYear),
                      width: 14,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(months[i], style: const TextStyle(fontSize: 10)),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _amountColumn(String title, double value) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 6),
        Text(
          "\$${value.toStringAsFixed(0)}",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _divider() =>
      Container(width: 1, height: 40, color: Colors.grey.shade300);
}

// ================= PAINTER =================
class _BudgetSemiCirclePainter extends CustomPainter {
  final double progress;
  final Color color;

  _BudgetSemiCirclePainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height * 2);

    canvas.drawArc(
      rect,
      pi,
      pi * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
