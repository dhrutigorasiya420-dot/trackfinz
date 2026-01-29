import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class CreateGoalScreen extends StatefulWidget {
  const CreateGoalScreen({super.key});

  @override
  State<CreateGoalScreen> createState() => _CreateGoalScreenState();
}

class _CreateGoalScreenState extends State<CreateGoalScreen> {
  TextEditingController title = TextEditingController();
  TextEditingController target = TextEditingController();

  create() async {
    await DBHelper.insertGoal({
      "title": title.text,
      "target": double.parse(target.text),
      "saved": 0,
      "startDate": DateTime.now().toString(),
      "endDate": "",
      "image": ""
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Goal")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
                controller: title,
                decoration: const InputDecoration(labelText: "Goal Title")),
            TextField(
                controller: target,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Target Amount")),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: create, child: const Text("Create"))
          ],
        ),
      ),
    );
  }
}
