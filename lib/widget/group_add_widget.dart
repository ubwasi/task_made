import 'package:flutter/material.dart';
import 'package:task_mate/screens/create_task_group_screen.dart';
class GroupAddWidget extends StatelessWidget {
  const GroupAddWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (){
        Navigator.push(context,
            MaterialPageRoute(
                builder: (context) =>CreateTaskGroupScreen() ));
      },
      child: Container(
        height: 48,
        width: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C24),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.add, color: Color(0xFF7B78FF)),
      ),
    );
  }
}