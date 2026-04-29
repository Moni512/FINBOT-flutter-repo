import 'package:flutter/material.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final List<Map<String, String>> reminders = [];
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  void _addReminder() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Reminder"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: "Reminder Title",
                hintText: "Eg: Pay electricity bill",
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _dateController,
              decoration: const InputDecoration(
                labelText: "Due Date",
                hintText: "Eg: 20-Aug-2025",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (_titleController.text.isNotEmpty &&
                  _dateController.text.isNotEmpty) {
                setState(() {
                  reminders.add({
                    "title": _titleController.text,
                    "date": _dateController.text,
                  });
                });

                Navigator.pop(context);
                _titleController.clear();
                _dateController.clear();

                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text("Reminder added successfully!")));
              }
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  void _deleteReminder(int index) {
    setState(() {
      reminders.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Reminder deleted")),
    );
  }

  void _showReminderPopup(Map<String, String> reminder) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reminder Alert"),
        content: Text(
          "${reminder["title"]}\nDue: ${reminder["date"]}",
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Dismiss"))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reminders"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_alert),
            onPressed: _addReminder,
          )
        ],
      ),
      body: reminders.isEmpty
          ? const Center(
              child: Text(
                "No reminders yet.\nTap + to add one.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            )
          : ListView.builder(
              itemCount: reminders.length,
              itemBuilder: (context, index) {
                final reminder = reminders[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.notifications_active,
                        color: Colors.orange),
                    title: Text(reminder["title"] ?? ""),
                    subtitle: Text("Due: ${reminder["date"]}"),
                    onTap: () => _showReminderPopup(reminder),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteReminder(index),
                    ),
                  ),
                );
              },
            ),
    );
  }
}