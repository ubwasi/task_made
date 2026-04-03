import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AiHeader extends StatelessWidget {
  const AiHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.smart_toy_outlined, size: 70, color: Color(0xFF7B78FF)),
        const SizedBox(height: 24),
        const Text(
          'How can I assist you today?',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            'Try one of the suggestions below or ask your own question.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
          ),
        ),
      ],
    );
  }
}