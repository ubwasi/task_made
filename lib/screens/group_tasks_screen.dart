import 'package:flutter/material.dart';
import '../widget/task_edit_sheet.dart';
import 'create_task_group_screen.dart';
import 'database_helper/database_helper.dart';
import 'create_task_screen.dart';

class GroupTasksScreen extends StatefulWidget {
  final Map<String, dynamic> groupData;

  const GroupTasksScreen({super.key, required this.groupData});

  @override
  State<GroupTasksScreen> createState() => _GroupTasksScreenState();
}

class _GroupTasksScreenState extends State<GroupTasksScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showDeleteGroupConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1C24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          title: const Text(
            "Delete Task Group",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
          ),
          content: const Text(
            "Are you sure you want to delete this task group? All tasks under this task group will also be deleted.",
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("No", style: TextStyle(color: Color(0xFF7B78FF), fontWeight: FontWeight.bold)),
            ),
            TextButton(
              onPressed: () async {
                await DatabaseHelper.instance.deleteGroup(widget.groupData['id']);
                if (mounted) {
                  Navigator.pop(context);
                  Navigator.pop(context, true);
                }
              },
              child: const Text("Yes", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showTaskConfirmDialog(int taskId, bool newStatus) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1C24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Confirm Task", style: TextStyle(color: Colors.white, fontSize: 18)),
          content: const Text("Do you want to mark this task as completed?",
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.deepPurpleAccent)),
            ),
            GestureDetector(
              onTap: () async {
                await DatabaseHelper.instance.updateTaskStatus(taskId, newStatus);
                if (mounted) {
                  Navigator.pop(context);
                  setState(() {});
                }
              },
              child: const Text("Complete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _openEditSheet(Map<String, dynamic> task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskEditSheet(
        task: task,
        onUpdate: () => setState(() {}),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F12),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F12),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Text(widget.groupData['name'], style: const TextStyle(color: Colors.white)),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            color: const Color(0xFF1C1C24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            offset: const Offset(0, 50),
            onSelected: (value) async {
              if (value == 'update') {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateTaskGroupScreen(
                      groupData: widget.groupData,
                    ),
                  ),
                );
                if (result == true && mounted) {
                  Navigator.pop(context, true); // Reflect changes in previous screen
                }
              } else if (value == 'delete') {
                _showDeleteGroupConfirmation();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'update',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, color: Colors.white70, size: 18),
                    SizedBox(width: 12),
                    Text("Update", style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                    SizedBox(width: 12),
                    Text("Delete", style: TextStyle(color: Colors.redAccent)),
                  ],
                ),
              ),
            ],
          )
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF7B78FF),
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white38,
          tabs: const [Tab(text: "Remaining"), Tab(text: "Completed")],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CreateTaskScreen(initialGroupId: widget.groupData['id'])),
          );
          if (result == true) setState(() {});
        },
        backgroundColor: const Color(0xFF7B78FF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildTaskList(0), _buildTaskList(1)],
      ),
    );
  }

  Widget _buildTaskList(int status) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DatabaseHelper.instance.getTasksByStatus(widget.groupData['id'], status),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final tasks = snapshot.data!;
        if (tasks.isEmpty) {
          return Center(child: Text(status == 0 ? "No Remaining Tasks" : "No Completed Tasks",
              style: const TextStyle(color: Colors.white38)));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C24),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () async {
                      if (status == 0) {
                        _showTaskConfirmDialog(task['id'], true);
                      } else {
                        await DatabaseHelper.instance.updateTaskStatus(task['id'], false);
                        setState(() {});
                      }
                    },
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: status == 1 ? const Color(0xFF7B78FF) : Colors.white38, width: 2),
                        color: status == 1 ? const Color(0xFF7B78FF) : Colors.transparent,
                      ),
                      child: status == 1 ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(task['title'],
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                decoration: status == 1 ? TextDecoration.lineThrough : null)),
                        const SizedBox(height: 5),
                        Text(task['description'] ?? "", style: const TextStyle(color: Colors.white54, fontSize: 13)),
                        Text(task['description'] ?? "", style: const TextStyle(color: Colors.white54, fontSize: 13)),
                        const SizedBox(height: 10),
                        const Text("In 59m", style: TextStyle(color: Color(0xFF7B78FF), fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text("at ${task['time'].toString().split('•').last.trim()}",
                          style: const TextStyle(color: Colors.white38, fontSize: 11)),
                      const SizedBox(height: 15),
                      GestureDetector(
                        onTap: () => _openEditSheet(task),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(border: Border.all(color: Colors.white12), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.edit_note_outlined, color: Colors.white70, size: 22),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}