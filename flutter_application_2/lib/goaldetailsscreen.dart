import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import 'editgoalscreen.dart';

class GoalDetailsScreen extends StatelessWidget {
  final Map goal;
  const GoalDetailsScreen({super.key, required this.goal});

  @override
  Widget build(BuildContext context) {
    double rate = goal["target"] == 0 ? 0 : goal["saved"] / goal["target"];

    return Scaffold(
      appBar: AppBar(title: Text(goal["title"])),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            LinearProgressIndicator(value: rate),
            const SizedBox(height: 20),
            Text("Saved ₹${goal["saved"]}"),
            Text("Target ₹${goal["target"]}"),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await DBHelper.deleteGoal(goal["id"]);
                      Navigator.pop(context);
                    },
                    child: const Text("Delete"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => EditGoalScreen(goal: goal)));
                      Navigator.pop(context);
                    },
                    child: const Text("Edit"),
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
