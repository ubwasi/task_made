import 'package:flutter/material.dart';
class TimeSelectorBox extends StatelessWidget {
  final String formattedDateTime;
  const TimeSelectorBox({super.key, required this.formattedDateTime});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C24),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.access_time, color: Colors.blue, size: 20),
          const SizedBox(width: 10),
          Text(
            formattedDateTime,
            style: const TextStyle(
                color: Colors.blue,
                fontSize: 15,
                fontWeight: FontWeight.normal
            ),
          ),
        ],
      ),
    );
  }
}