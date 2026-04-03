import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../chatbot_screens/ai_screen.dart';
import 'bottom_nav_function/nav_item.dart';
import 'home_screens.dart';
import 'task_calendar_screen.dart';
import 'money_screen.dart';
import 'profile_screens.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;

  final List<Widget> pages = [
    HomePage(key: HomePage.homeKey,),
    const TaskCalendarScreen(),
    const MoneyScreen(),
    const AiScreen(),
    const ProfileScreens()
  ];

  Future<bool> _showExitDialog(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Exit App", style: TextStyle(color: Colors.white, fontSize: 18)),
        content: const Text("Are you sure you want to exit?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("No", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Yes", style: TextStyle(color: Color(0xFF7B78FF), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _showExitDialog(context);
        if (shouldPop && context.mounted) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0XFF0F0F12),
        body: IndexedStack(
          index: currentIndex,
          children: pages,
        ),
        bottomNavigationBar: Container(
          height: 70,
          decoration: const BoxDecoration(
            color: Color(0xFF1C1C24),
            border: Border(top: BorderSide(color: Colors.white10, width: 0.5)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              NavItem(
                icon: Icons.home_filled,
                index: 0,
                currentIndex: currentIndex,
                onTap: () => setState(() => currentIndex = 0),
              ),
              NavItem(
                icon: Icons.calendar_month_outlined,
                index: 1,
                currentIndex: currentIndex,
                onTap: () => setState(() => currentIndex = 1),
              ),
              NavItem(
                icon: Icons.attach_money_rounded,
                index: 2,
                currentIndex: currentIndex,
                onTap: () => setState(() => currentIndex = 2),
              ),
              NavItem(
                icon: Icons.auto_awesome_outlined,
                index: 3,
                currentIndex: currentIndex,
                onTap: () => setState(() => currentIndex = 3),
              ),
              NavItem(
                icon: Icons.grid_view_rounded,
                index: 4,
                currentIndex: currentIndex,
                onTap: () => setState(() => currentIndex = 4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

