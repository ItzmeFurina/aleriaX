import 'package:flutter/material.dart';

class AchievementBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isUnlocked;
  final bool isClaimed;
  final Color accentColor;

  const AchievementBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.isUnlocked,
    required this.isClaimed,
    this.accentColor = const Color(0xFFF9A825),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(15),
      width: 100,
      decoration: BoxDecoration(
        color: isUnlocked ? Colors.white : Colors.grey[200],
        borderRadius: BorderRadius.circular(24),
        border: isClaimed
            ? Border.all(color: Colors.green, width: 2)
            : (isUnlocked ? Border.all(color: accentColor, width: 2) : null),
        boxShadow: isUnlocked ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)] : null,
      ),
      child: Column(
        children: [
          Icon(
            icon, 
            color: isClaimed ? Colors.green : (isUnlocked ? accentColor : Colors.grey[400]), 
            size: 30
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10, 
              fontWeight: FontWeight.w900, 
              color: isUnlocked ? Colors.black87 : Colors.grey
            ),
          ),
        ],
      ),
    );
  }
}