import 'package:flutter/material.dart';
import 'database_helper/database_helper.dart';

class CreateTaskGroupScreen extends StatefulWidget {
  final Map<String, dynamic>? groupData;

  const CreateTaskGroupScreen({super.key, this.groupData});

  @override
  State<CreateTaskGroupScreen> createState() => _CreateTaskGroupScreenState();
}

class _CreateTaskGroupScreenState extends State<CreateTaskGroupScreen> {
  final TextEditingController _groupNameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  String? errorText;

  final List<Map<String, dynamic>> categories = [
    {'name': 'Home', 'icon': Icons.home_outlined},
    {'name': 'Work', 'icon': Icons.work_outline},
    {'name': 'Shopping', 'icon': Icons.shopping_bag_outlined},
    {'name': 'Personal', 'icon': Icons.person_outline},
    {'name': 'Family', 'icon': Icons.family_restroom_outlined},
    {'name': 'Other', 'icon': Icons.more_horiz_outlined},
  ];
  String? selectedCategory;

  @override
  void initState() {
    super.initState();
    if (widget.groupData != null) {
      _groupNameController.text = widget.groupData!['name'] ?? "";
      _descController.text = widget.groupData!['description'] ?? "";
      selectedCategory = widget.groupData!['category'];
    }
  }

  void _saveGroup() async {
    String groupName = _groupNameController.text.trim();
    String groupDesc = _descController.text.trim();

    if (groupName.isEmpty) {
      setState(() {
        errorText = "Task Group Name is required";
      });
      return;
    }

    setState(() {
      errorText = null;
    });

    try {
      if (widget.groupData != null) {
        // Update existing group
        await DatabaseHelper.instance.updateGroup(
          widget.groupData!['id'],
          groupName,
          selectedCategory ?? "Other",
          groupDesc,
        );
      } else {
        // Insert new group
        await DatabaseHelper.instance.insertGroup(
          groupName,
          selectedCategory ?? "Other",
          groupDesc,
        );
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Text(
          widget.groupData != null ? "Update Task Group" : "Create Task Group",
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: _saveGroup,
            child: Text(
              widget.groupData != null ? "Update" : "Save",
              style: const TextStyle(color: Color(0xFF7B78FF), fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C24),
                borderRadius: BorderRadius.circular(15),
              ),
              child: TextField(
                controller: _groupNameController,
                style: const TextStyle(color: Colors.white),
                onChanged: (value) {
                  if (errorText != null) setState(() => errorText = null);
                },
                decoration: const InputDecoration(
                  hintText: "Enter Task Group Name",
                  hintStyle: TextStyle(color: Colors.white24),
                  prefixIcon: Icon(Icons.assignment_outlined, color: Colors.white54),
                  border: InputBorder.none,
                ),
              ),
            ),
            if (errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 12),
                child: Text(
                  errorText!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            const SizedBox(height: 25),
            const Text("Category", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: categories.map((cat) {
                bool isSelected = selectedCategory == cat['name'];
                return GestureDetector(
                  onTap: () => setState(() => selectedCategory = cat['name']),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF7B78FF).withOpacity(0.2) : const Color(0xFF1C1C24),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: isSelected ? const Color(0xFF7B78FF) : Colors.transparent),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(cat['icon'], size: 18, color: isSelected ? const Color(0xFF7B78FF) : Colors.white54),
                        const SizedBox(width: 8),
                        Text(cat['name'], style: TextStyle(color: isSelected ? const Color(0xFF7B78FF) : Colors.white70)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 30),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C24),
                borderRadius: BorderRadius.circular(15),
              ),
              child: TextField(
                controller: _descController,
                maxLines: 4,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Short description...",
                  hintStyle: TextStyle(color: Colors.white24),
                  contentPadding: EdgeInsets.all(15),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}