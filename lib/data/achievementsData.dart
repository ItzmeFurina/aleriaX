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
    reward: 10,
    // Chine-check kung ang id: 1 ay nasa progress list
    checkUnlock: (modulesDone, prog) => prog.any((m) => m['id'] == 1),
  ),
  Achievement(
    id: "seedling",
    title: "Seedling",
    desc: "Finished 3 Modules",
    icon: Icons.eco,
    reward: 20,
    // 🔥 Base na sa dami ng modules na natapos
    checkUnlock: (modulesDone, prog) => modulesDone >= 3,
  ),
  Achievement(
    id: "forest_warden",
    title: "Forest Warden",
    desc: "Finished 7 Modules",
    icon: Icons.forest,
    reward: 50,
    checkUnlock: (modulesDone, prog) => modulesDone >= 7,
  ),
  Achievement(
    id: "hero",
    title: "Biodiversity Hero",
    desc: "Finished all 10 Modules",
    icon: Icons.workspace_premium,
    reward: 100,
    checkUnlock: (modulesDone, prog) => modulesDone >= 10,
  ),
];