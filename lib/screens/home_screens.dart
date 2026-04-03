import 'package:flutter/material.dart';
import 'package:task_mate/screens/group_tasks_screen.dart';
import '../home_page_function/header_widget.dart';
import '../home_page_function/hurray_card_widget.dart';
import '../widget/task_edit_sheet.dart';
import 'create_task_screen.dart';
import 'database_helper/database_helper.dart';
import 'create_task_group_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static final GlobalKey<_HomePageState> homeKey =
  GlobalKey<_HomePageState>();

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Future<List<Map<String, dynamic>>>? _groupsFuture;
  Future<List<Map<String, dynamic>>>? _todayTasksFuture;

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    refreshData();
  }

  void refreshData() {
    if (!mounted) return;
    setState(() {
      _groupsFuture = DatabaseHelper.instance.getGroups();
      _todayTasksFuture = DatabaseHelper.instance.getTodayTasks();
    });
  }

  void _openEditSheet(Map<String, dynamic> task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskEditSheet(
        task: task,
        onUpdate: () => refreshData(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F12),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          bool? result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateTaskScreen()),
          );
          if (result == true) refreshData();
        },
        backgroundColor: const Color(0xFF7B78FF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HeaderWidget(),
            const SizedBox(height: 20),
            const Text("Task Groups",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _buildGroupListSection(),
            const SizedBox(height: 25),
            _buildTodayTasksSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupListSection() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.12,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _groupsFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox();
          final groups = snapshot.data!;
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: groups.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return GestureDetector(
                  onTap: () async {
                    final result = await Navigator.push(
                        context, MaterialPageRoute(builder: (context) => const CreateTaskGroupScreen()));
                    if (result == true) refreshData();
                  },
                  child: Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                        color: const Color(0xFF1C1C24),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: Colors.blue, width: 0.3)),
                    child: const Center(
                      child: Text("Create\nNew\nGroup",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Color(0xFF7B78FF), fontWeight: FontWeight.bold)),
                    ),
                  ),
                );
              }
              final group = groups[index - 1];
              return FutureBuilder<Map<String, dynamic>>(
                future: DatabaseHelper.instance.getGroupTaskStats(group['id']),
                builder: (context, statsSnapshot) {
                  int total = 0;
                  int completed = 0;
                  double progress = 0.0;
                  if (statsSnapshot.hasData) {
                    total = statsSnapshot.data!['total'];
                    completed = statsSnapshot.data!['completed'];
                    progress = statsSnapshot.data!['progress'];
                  }
                  return GestureDetector(
                    onTap: () async {
                      await Navigator.push(
                          context, MaterialPageRoute(builder: (context) => GroupTasksScreen(groupData: group)));
                      refreshData();
                    },
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.35,
                      margin: const EdgeInsets.only(right: 9),
                      padding: const EdgeInsets.only(bottom: 12, left: 9, right: 9, top: 15),
                      decoration: BoxDecoration(
                          color: const Color(0xFF1C1C24),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.blue, width: 0.3)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.work_outline, color: Color(0xFF7B78FF), size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(group['name'],
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                    const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${(progress * 100).toInt()}% Complete",
                                  style: const TextStyle(color: Color(0xFF7B78FF), fontSize: 11)),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: Colors.white10,
                                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                  minHeight: 4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text("$completed/$total tasks",
                                  style: const TextStyle(color: Colors.white38, fontSize: 10)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTodayTasksSection() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _todayTasksFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        final allTasks = snapshot.data!;

        if (allTasks.isEmpty) {
          return const HurrayCardWidget();
        }

        final remainingTasks = allTasks.where((t) => t['isCompleted'] == 0).toList();

        if (remainingTasks.isEmpty) {
          return _buildAwesomeCompletedCard(allTasks.length);
        }

        int totalCount = allTasks.length;
        int completedCount = totalCount - remainingTasks.length;
        double progress = totalCount == 0 ? 0 : completedCount / totalCount;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1C1C24),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Today's Tasks",
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text("You have $totalCount tasks today",
                          style: const TextStyle(color: Colors.white38, fontSize: 13)),
                      Text("${remainingTasks.length} remaining",
                          style: const TextStyle(color: Color(0xFF7B78FF), fontSize: 13)),
                    ],
                  ),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 55,
                        height: 55,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 5,
                          backgroundColor: Colors.white10,
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF7B78FF)),
                        ),
                      ),
                      Text("${(progress * 100).toInt()}%",
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  )
                ],
              ),
              const SizedBox(height: 20),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: allTasks.length,
                separatorBuilder: (context, index) => const Divider(color: Colors.white10, thickness: 1),
                itemBuilder: (context, index) {
                  final task = allTasks[index];
                  bool isDone = task['isCompleted'] == 1;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            bool? confirm = await _showTaskConfirmDialog(isDone);
                            if (confirm == true) {
                              await DatabaseHelper.instance.updateTaskStatus(task['id'], !isDone);
                              refreshData();
                            }
                          },
                          child: Icon(
                            isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                            color: isDone ? const Color(0xFF7B78FF) : Colors.white24,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task['title'],
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  decoration: isDone ? TextDecoration.lineThrough : null,
                                  decorationColor: Colors.white38,
                                ),
                              ),
                              Text(
                                task['groupName'] ?? "No Group",
                                style: const TextStyle(color: Colors.white38, fontSize: 10),
                              ),
                              const SizedBox(height: 2),
                              Text(isDone ? "Completed" : "In 59m",
                                  style: const TextStyle(color: Color(0xFF7B78FF), fontSize: 11)),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _openEditSheet(task),
                          child: const Icon(Icons.edit_note, color: Colors.white24, size: 22),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAwesomeCompletedCard(int total) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C24),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Awesome! 🏆",
                    style: TextStyle(color: Color(0xFF6B7AFE), fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text("All tasks completed!",
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 5),
                Text("You've crushed all $total tasks for today!",
                    style: const TextStyle(color: Colors.white54, fontSize: 13)),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF282837),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Text("Productivity Champion! 🚀",
                      style: TextStyle(color: Color(0xFF8B94FF), fontSize: 12)),
                ),
              ],
            ),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              const SizedBox(
                width: 65,
                height: 65,
                child: CircularProgressIndicator(
                  value: 1.0,
                  strokeWidth: 7,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7B78FF)),
                ),
              ),
              const Icon(Icons.check, color: Color(0xFF7B78FF), size: 30),
            ],
          ),
        ],
      ),
    );
  }

  Future<bool?> _showTaskConfirmDialog(bool isDone) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1C24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            isDone ? "Unmark Task?" : "Complete Task?",
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: Text(
            isDone
                ? "Are you sure you want to mark this task as incomplete?"
                : "Are you sure you want to mark this task as completed?",
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel", style: TextStyle(color: Colors.deepPurpleAccent)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                isDone ? "Unmark" : "Complete",
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }
}