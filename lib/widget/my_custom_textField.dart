import 'package:flutter/material.dart';

class MyCustomTextField extends StatelessWidget {
  final String hint;
  final int maxLines;
  final VoidCallback? onSend;
  final TextEditingController controller;
  const MyCustomTextField({super.key,this.onSend,required this.controller, required this.hint, this.maxLines = 1});
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 15),
        filled: true,
        fillColor: const Color(0xFF1C1C24),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}