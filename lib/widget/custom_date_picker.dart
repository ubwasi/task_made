import 'package:flutter/cupertino.dart';
class CustomDatePicker extends StatelessWidget {

  final Function(DateTime) onDateTimeChanged;

  const CustomDatePicker({super.key, required this.onDateTimeChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: CupertinoTheme(
        data: const CupertinoThemeData(
          brightness: Brightness.dark,
        ),
        child: CupertinoDatePicker(
          mode: CupertinoDatePickerMode.dateAndTime,
          initialDateTime: DateTime.now(),
          onDateTimeChanged: onDateTimeChanged,
          use24hFormat: false,
        ),
      ),
    );
  }
}