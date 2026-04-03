import 'package:flutter/material.dart';

class HurrayCardWidget extends StatelessWidget {
  const HurrayCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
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
                const Text("Hurray! 🎉",
                    style: TextStyle(color: Color(0xFF6B7AFE), fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text("No tasks for today!",
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 5),
                const Text("Enjoy your free time or plan something fun!",
                    style: TextStyle(color: Colors.white54, fontSize: 13)),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF282837),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Text("Time to relax! ☕", style: TextStyle(color: Color(0xFF8B94FF), fontSize: 12)),
                ),
              ],
            ),
          ),
          const Icon(Icons.celebration, color: Color(0xFF3B3D66), size: 45),
        ],
      ),
    );
  }
}