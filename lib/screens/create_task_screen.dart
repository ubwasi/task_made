import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../task_model/task_model.dart';
import '../widget/custom_date_picker.dart';
import '../widget/time_selector_box.dart';
import '../widget/my_custom_textField.dart';
import 'database_helper/database_helper.dart';
import 'create_task_group_screen.dart';

class CreateTaskScreen extends StatefulWidget {
  final int? initialGroupId;

  const CreateTaskScreen({super.key, this.initialGroupId});

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  int? _selectedGroupId;
  Future<List<Map<String, dynamic>>>? _groupsFuture;

  String? _titleError;
  String? _notesError;

  @override
  void initState() {
    super.initState();
    _selectedGroupId = widget.initialGroupId;
    _refreshGroups();

    _titleController.addListener(() {
      if (_titleError != null && _titleController.text.trim().isNotEmpty) {
        setState(() => _titleError = null);
      }
    });

    _notesController.addListener(() {
      if (_notesError != null && _notesController.text.trim().isNotEmpty) {
        setState(() => _notesError = null);
      }
    });
  }

  void _refreshGroups() {
    setState(() {
      _groupsFuture = DatabaseHelper.instance.getGroups().then((value) {
        if (value.isNotEmpty && _selectedGroupId == null) {
          _selectedGroupId = value.first['id'];
        }
        return value;
      });
    });
  }

  void _validateAndSave() async {
    if (_selectedGroupId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          padding: const EdgeInsets.all(10),
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          content: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error, color: Colors.red),
              SizedBox(width: 10),
              Text("Group Name is required!", style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      );
      return;
    }

    final String title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = "Title is required!");
      return;
    }

    final String notes = _notesController.text.trim();
    if (notes.isEmpty) {
      setState(() => _notesError = "Please add some notes!");
      return;
    }

    try {
      String formattedTimeForDb = DateFormat('yyyy-MM-dd HH:mm:ss').format(_selectedDate);

      TaskModel newTask = TaskModel(
        title: title,
        description: notes,
        time: formattedTimeForDb,
        groupId: _selectedGroupId!,
        isCompleted: 0,
      );

      await DatabaseHelper.instance.insertTask(newTask);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    String formattedText = DateFormat('EEEE, MMMM d, yyyy • HH:mm').format(_selectedDate);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Create Task", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Task Group", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            const Text("Choose or create a task group for better organization", style: TextStyle(color: Colors.white38, fontSize: 13)),
            const SizedBox(height: 20),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _groupsFuture,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox();
                final groups = snapshot.data!;
                return Wrap(
                  spacing: 10,
                  runSpacing: 12,
                  children: [
                    ...groups.map((group) {
                      bool isSelected = _selectedGroupId == group['id'];
                      return GestureDetector(
                        onTap: () => setState(() => _selectedGroupId = group['id']),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF7B78FF) : const Color(0xFF1C1C24),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.home_outlined, color: Colors.white, size: 16),
                              const SizedBox(width: 8),
                              Text(group['name'], style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                    GestureDetector(
                      onTap: () async {
                        final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateTaskGroupScreen()));
                        if (result == true) _refreshGroups();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(color: const Color(0xFF1C1C24), borderRadius: BorderRadius.circular(25)),
                        child: const Icon(Icons.add, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 30),
            Expanded(
              child: ListView(
                children: [
                  MyCustomTextField(hint: "Enter a title", controller: _titleController),
                  if (_titleError != null)
                    Padding(padding: const EdgeInsets.only(top: 8, left: 12), child: Text(_titleError!, style: const TextStyle(color: Colors.redAccent, fontSize: 12))),
                  const SizedBox(height: 15),
                  MyCustomTextField(hint: "Add some notes", controller: _notesController),
                  if (_notesError != null)
                    Padding(padding: const EdgeInsets.only(top: 8, left: 12), child: Text(_notesError!, style: const TextStyle(color: Colors.redAccent, fontSize: 12))),
                  const SizedBox(height: 25),
                  TimeSelectorBox(formattedDateTime: formattedText),
                  const SizedBox(height: 15),
                  CustomDatePicker(onDateTimeChanged: (val) => setState(() => _selectedDate = val)),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7B78FF), minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          onPressed: _validateAndSave,
          child: const Text("Create Task", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}