import 'package:flutter/material.dart';
import '../screens/database_helper/database_helper.dart';

class TaskEditSheet extends StatelessWidget {
  final Map<String, dynamic> task;
  final VoidCallback onUpdate;

  const TaskEditSheet({super.key, required this.task, required this.onUpdate});

  void _showDeleteConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1C24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Delete Task?", style: TextStyle(color: Colors.white, fontSize: 18)),
          content: const Text("Are you sure you want to delete this task? This action cannot be undone.",
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.deepPurpleAccent)),
            ),
            GestureDetector(
              onTap: () async {
                await DatabaseHelper.instance.deleteTask(task['id']);
                onUpdate();
                if (context.mounted) {
                  Navigator.pop(context);
                  Navigator.pop(context);
                  _showSnackBar(context, "Task deleted successfully", Colors.red);
                }
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextEditingController titleController = TextEditingController(text: task['title']);
    final TextEditingController noteController = TextEditingController(text: task['description']);

    return Container(
      padding: EdgeInsets.only(
        top: 15, left: 20, right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1C1C24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(10)))),
          const SizedBox(height: 25),

          TextField(
            controller: titleController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Title",
              hintStyle: const TextStyle(color: Colors.white30),
              filled: true,
              fillColor: Colors.white.withOpacity(0.05),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 15),

          TextField(
            controller: noteController,
            style: const TextStyle(color: Colors.white70),
            decoration: InputDecoration(
              hintText: "Notes",
              hintStyle: const TextStyle(color: Colors.white30),
              filled: true,
              fillColor: Colors.white.withOpacity(0.05),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              const Icon(Icons.access_time, color: Color(0xFF7B78FF), size: 20),
              const SizedBox(width: 8),
              Text(task['time'].toString().split('•').last.trim(), style: const TextStyle(color: Colors.white, fontSize: 15)),
              const Spacer(),
              TextButton(
                onPressed: () async {
                  await DatabaseHelper.instance.updateTask(task['id'], titleController.text, noteController.text);
                  onUpdate();
                  if (context.mounted) {
                    Navigator.pop(context);
                    _showSnackBar(context, "Task Update successfully!",  Colors.green);
                  }
                },
                child: const Text("Save", style: TextStyle(color: Color(0xFF7B78FF), fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 30),

          GestureDetector(
            onTap: () => _showDeleteConfirmDialog(context),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text("Delete Task", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}