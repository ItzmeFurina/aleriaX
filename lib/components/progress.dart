import 'package:flutter/material.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Your Progress",
              style: TextStyle(color: Colors.black87, fontSize: 16)),
          const SizedBox(height: 10),

          /// Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: 0.33,
              backgroundColor: Colors.grey[300],
              valueColor:
                  const AlwaysStoppedAnimation(Color(0xFF2d7a4f)),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}
