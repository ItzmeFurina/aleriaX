import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String title;
  final String desc;
  final IconData icon;
  final int reward;
  // 🔥 FIX: Gagamit na tayo ng modulesDone (int) para hindi maapektuhan ng pagbili sa shop
  final bool Function(int modulesDone, List<dynamic> progress) checkUnlock;

  Achievement({
    required this.id,
    required this.title,
    required this.desc,
    required this.icon,
    required this.reward,
    required this.checkUnlock,
  });
}

final List<Achievement> kAchievements = [
  Achievement(
    id: "early_bird",
    title: "Early Bird",
    desc: "Logged in successfully",
    icon: Icons.wb_sunny,
    reward: 5,
    checkUnlock: (modulesDone, prog) => true, // Always unlocked for logged users
  ),
  Achievement(
    id: "nature_scholar",
    title: "Nature Scholar",
    desc: "Finished Module 1",
    icon: Icons.school,
    reward: 5,
    // Chine-check kung ang id: 1 ay nasa progress list
    checkUnlock: (modulesDone, prog) => prog.any((m) => m['id'] == 1),
  ),
  Achievement(
    id: "module_2_complete",
    title: "Module 2 Complete",
    desc: "Finished Module 2",
    icon: Icons.school,
    reward: 5,
    checkUnlock: (modulesDone, prog) => prog.any((m) => m['id'] == 2),
  ),
  Achievement(
    id: "module_3_complete",
    title: "Module 3 Complete",
    desc: "Finished Module 3",
    icon: Icons.school,
    reward: 5,
    checkUnlock: (modulesDone, prog) => prog.any((m) => m['id'] == 3),
  ),
  Achievement(
    id: "module_4_complete",
    title: "Module 4 Complete",
    desc: "Finished Module 4",
    icon: Icons.school,
    reward: 5,
    checkUnlock: (modulesDone, prog) => prog.any((m) => m['id'] == 4),
  ),
];