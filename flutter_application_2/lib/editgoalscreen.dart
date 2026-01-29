import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class EditGoalScreen extends StatefulWidget {
  final Map goal;
  const EditGoalScreen({super.key, required this.goal});

  @override
  State<EditGoalScreen> createState() => _EditGoalScreenState();
}

class _EditGoalScreenState extends State<EditGoalScreen> {
  late TextEditingController title;
  late TextEditingController target;

  @override
  void initState() {
    title = TextEditingController(text: widget.goal["title"]);
    target = TextEditingController(text: widget.goal["target"].toString());
    super.initState();
  }

  update() async {
    await DBHelper.updateGoal(widget.goal["id"], {
      "title": title.text,
      "target": double.parse(target.text),
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Goal")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: title),
            TextField(controller: target),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: update, child: const Text("Update"))
          ],
        ),
      ),
    );
  }
}
