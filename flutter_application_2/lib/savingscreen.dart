import 'package:flutter/material.dart';

class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key});

  final double totalSaving = 0;
  final double targetSaving = 0;

  double getProgress() {
    if (targetSaving == 0) return 0;
    return totalSaving / targetSaving;
  }

  @override
  Widget build(BuildContext context) {
    double progress = getProgress();

    return Scaffold(
      backgroundColor: const Color(0xffF3F4F6),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 10),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "My Savings",
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Text("New Goal",
                            style:
                                TextStyle(color: Colors.white, fontSize: 14)),
                        SizedBox(width: 8),
                        Icon(Icons.pie_chart_outline,
                            color: Colors.white, size: 18)
                      ],
                    ),
                  )
                ],
              ),

              const SizedBox(height: 20),

              // Gradient Saving Card
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: [Color(0xff1DBF9F), Color(0xff39D2B4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Total Saving",
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 14)),
                            const SizedBox(height: 6),
                            Text(
                              "₹${totalSaving.toStringAsFixed(0)}",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("Target Saving",
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 14)),
                            const SizedBox(height: 6),
                            Text(
                              "₹${targetSaving.toStringAsFixed(0)}",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Progress Bar
                    Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Container(
                          height: 14,
                          decoration: BoxDecoration(
                              color: Colors.white30,
                              borderRadius: BorderRadius.circular(20)),
                        ),
                        FractionallySizedBox(
                          widthFactor: progress,
                          child: Container(
                            height: 14,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20)),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Stat Cards
              Row(
                children: [
                  Expanded(
                    child: _smallStatCard(
                        icon: Icons.trending_up,
                        title: "${(progress * 100).toInt()}%",
                        subtitle: "Saving Rate"),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _smallStatCard(
                        icon: Icons.pie_chart, title: "0", subtitle: "Goals"),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text("My Goals",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      Text("Select", style: TextStyle(color: Colors.black54)),
                      Icon(Icons.chevron_right)
                    ],
                  )
                ],
              ),

              const SizedBox(height: 14),

              // Empty State
              const Expanded(
                child: Center(
                  child: Text(
                    "No Goals Yet",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _smallStatCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xff1DBF9F)),
          const SizedBox(height: 6),
          Text(title,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(subtitle, style: const TextStyle(color: Colors.black54))
        ],
      ),
    );
  }
}
