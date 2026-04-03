import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:flutter/material.dart';

class HeaderWidget extends StatelessWidget {
  const HeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;

    String displayName = user?.displayName ?? "User";


    String? photoUrl = user?.photoURL;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10,vertical: 17),
      decoration: BoxDecoration(
        color: Color(0xFF1C1C24),
        borderRadius: BorderRadius.circular(10)
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFFD81B60),
                backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                child: photoUrl == null
                    ? Text(
                    displayName.isNotEmpty ? displayName[0].toUpperCase() : "U",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                )
                    : null,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Hello,", style: TextStyle(color: Colors.grey, fontSize: 14)),
                  Text(
                      displayName,
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)
                  ),
                ],
              ),
            ],
          ),
          const Icon(Icons.notifications_none, color: Color(0xFF4A4B7C), size: 28),
        ],
      ),
    );
  }
}