import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../widget/task_edit_sheet.dart';
import 'database_helper/database_helper.dart';
import 'home_screens.dart';

class TaskCalendarScreen extends StatefulWidget {
  const TaskCalendarScreen({super.key});

  @override
  State<TaskCalendarScreen> createState() => _TaskCalendarScreenState();
}

class _TaskCalendarScreenState extends State<TaskCalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Future<List<Map<String, dynamic>>>? _tasksFuture;
  bool _isDataChanged = false;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _refreshTasks();
  }

  void _refreshTasks() {
    if (_selectedDay != null) {
      setState(() {
        String formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDay!);
        _tasksFuture = DatabaseHelper.instance.getTasksByDate(formattedDate);
      });
    }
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

  void _openEditSheet(Map<String, dynamic> task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskEditSheet(
        task: task,
        onUpdate: () {
          _isDataChanged = true;
          HomePage.homeKey.currentState?.refreshData();
          _refreshTasks();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, color: Colors.white),
              onPressed: () => setState(() => _focusedDay = DateTime(_focusedDay.year, _focusedDay.month - 1)),
            ),
            Text(
              DateFormat('MMMM yyyy').format(_focusedDay),
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right, color: Colors.white),
              onPressed: () => setState(() => _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + 1)),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildCalendarStrip(),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
              decoration: const BoxDecoration(
                color: Color(0xFF1C1C24),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              ),
              child: _buildTaskList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarStrip() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        calendarFormat: CalendarFormat.month,
        headerVisible: false,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
          _refreshTasks();
        },
        onPageChanged: (focusedDay) => setState(() => _focusedDay = focusedDay),
        calendarStyle: const CalendarStyle(
          defaultTextStyle: TextStyle(color: Colors.white),
          weekendTextStyle: TextStyle(color: Colors.white54),
          outsideDaysVisible: false,
          todayDecoration: BoxDecoration(color: Colors.white10, shape: BoxShape.circle),
          selectedDecoration: BoxDecoration(color: Color(0xFF7B78FF), shape: BoxShape.circle),
        ),
        daysOfWeekStyle: const DaysOfWeekStyle(
          weekdayStyle: TextStyle(color: Colors.white38, fontSize: 12),
          weekendStyle: TextStyle(color: Colors.white38, fontSize: 12),
        ),
      ),
    );
  }

  Widget _buildTaskList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _tasksFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF7B78FF)));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("No tasks for this day", style: TextStyle(color: Colors.white38, fontSize: 14)));
        }
        final tasks = snapshot.data!;
        return ListView.separated(
          itemCount: tasks.length,
          separatorBuilder: (context, index) => const Divider(color: Colors.white10, height: 20),
          itemBuilder: (context, index) {
            final task = tasks[index];
            bool isDone = task['isCompleted'] == 1;
            return Row(
              children: [
                GestureDetector(
                  onTap: () async {
                    bool? confirm = await _showTaskConfirmDialog(isDone);
                    if (confirm == true) {
                      await DatabaseHelper.instance.updateTaskStatus(task['id'], !isDone);
                      _isDataChanged = true;
                      HomePage.homeKey.currentState?.refreshData();
                      _refreshTasks();
                    }
                  },
                  child: Icon(
                    isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: isDone ? const Color(0xFF7B78FF) : Colors.white24,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(task['title'], style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15, decoration: isDone ? TextDecoration.lineThrough : null, decorationColor: Colors.white38)),
                      Text(task['groupName'] ?? "General", style: const TextStyle(color: Color(0xFF7B78FF), fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                GestureDetector(onTap: () => _openEditSheet(task), child: const Icon(Icons.edit_note, color: Colors.white38, size: 28)),
              ],
            );
          },
        );
      },
    );
  }
}