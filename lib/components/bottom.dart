import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

class BottomNav extends StatelessWidget {
  final int activeIndex;
  final Function(int) onTap;

  const BottomNav({
    super.key,
    required this.activeIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final navItems = [
      {"icon": LucideIcons.bookOpen, "label": "Modules"},
      {"icon": LucideIcons.video, "label": "Videos"},
      {"icon": LucideIcons.image, "label": "Images"},
      {"icon": LucideIcons.clipboardList, "label": "Quiz"},
      {"icon": LucideIcons.map, "label": "Maps"},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(navItems.length, (index) {
          final isActive = index == activeIndex;

          return GestureDetector(
            onTap: () => onTap(index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  navItems[index]["icon"] as IconData,
                  color: isActive ? const Color(0xFF2d7a4f) : Colors.grey,
                  size: 22,
                ),
                const SizedBox(height: 2),
                Text(
                  navItems[index]["label"] as String,
                  style: TextStyle(
                    color: isActive ? const Color(0xFF2d7a4f) : Colors.grey,
                    fontSize: 11,
                  ),
                )
              ],
            ),
          );
        }),
      ),
    );
  }
}
