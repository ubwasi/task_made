import 'package:flutter/material.dart';

class CreateGroupWidget extends StatelessWidget {
  const CreateGroupWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C24),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: const Text(
        "Create New\nGroup",
        style: TextStyle(color: Color(0xFF6B7AFE), fontWeight: FontWeight.w600, height: 1.4),
      ),
    );
  }
}