import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_screen.dart';
import '../components/header.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
  return Scaffold(
    backgroundColor: Colors.grey[100],
    appBar: PreferredSize(
      preferredSize: const Size.fromHeight(90.0),
      child: Header(
        title: "Profile",
        logo: Image.asset(
          'assets/cockatoo.png',
          height: 40,
        ),
      ),
    ),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_off, size: 70, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              "Guest Mode",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "You are not logged in.",
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),

            // 🔹 Button to AuthScreen
            ElevatedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                "GO TO LOGIN / SIGN UP",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

    final uid = user.uid;

    // Define all modules
    final List<Map<String, dynamic>> modules = [
      {"id": 1, "title": "Mounts Palay-Palay–Mataas-na-Gulod Protected Landscape"},
      {"id": 2, "title": "Introduction to Avian Biodiversity"},
      {"id": 3, "title": "Bird Identification Basics"},
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: Header(
          title: "Profile",
          logo: Image.asset(
            'assets/cockatoo.png',
            height: 40,
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("User data not found"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final name = data['name'] ?? 'No Name';
          final points = data['points'] ?? 0;

          // Handle progress
          final rawProgress = data['progress'] ?? [];
          List<Map<String, dynamic>> progress = [];

          if (rawProgress.isNotEmpty) {
            if (rawProgress.first is int) {
              progress = (rawProgress as List).map((id) {
                final module = modules.firstWhere(
                  (m) => m['id'] == id,
                  orElse: () => {"id": id, "title": "Unknown Module"},
                );
                return {
                  'id': id,
                  'title': module['title'],
                  'completed': true,
                };
              }).toList();
            } else if (rawProgress.first is Map) {
              progress = List<Map<String, dynamic>>.from(rawProgress);
            }
          }

          final completedModules = progress.where((m) => m['completed'] == true).toList();
          final notCompletedModules =
              modules.where((m) => !completedModules.any((c) => c['id'] == m['id'])).toList();

          // Achievements
          List<_Achievement> achievements = [];
          if (points >= 100) achievements.add(_Achievement('Mt Palay-Palay Beginner', Icons.emoji_events, Colors.amber));
          if (completedModules.length >= 2) achievements.add(_Achievement('Module Finisher', Icons.check_circle, Colors.green));
          if (completedModules.length == modules.length && modules.isNotEmpty) achievements.add(_Achievement('All Modules Done', Icons.star, Colors.blue));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ───── User Info Card ─────
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis, // prevents overflow
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Silver Learner",
                              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.green[100],
                        child: const Icon(Icons.person, size: 28, color: Colors.green),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ───── Stats Cards ─────
                Row(
                  children: [
                    _buildStatCard("TOTAL POINTS", "$points XP", Colors.blue, gradient: true),
                    const SizedBox(width: 12),
                    _buildStatCard("MODULES FINISHED",
                        "${completedModules.length} / ${modules.length}", Colors.green, gradient: true),
                  ],
                ),

                const SizedBox(height: 24),

                // ───── Achievements ─────
                Text("MY ACHIEVEMENTS",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green[800])),
                const SizedBox(height: 12),
                if (achievements.isNotEmpty)
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: achievements
                        .map((a) => _AchievementWidget(icon: a.icon, label: a.label, color: a.color))
                        .toList(),
                  )
                else
                  const Text("No achievements yet."),

                const SizedBox(height: 24),

                // ───── Current Module ─────
                Text("CURRENT MODULE",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green[800])),
                const SizedBox(height: 8),
                if (notCompletedModules.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(notCompletedModules.first['title'] ?? 'Unknown Module',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        const Text("Not yet completed",
                            style: TextStyle(fontSize: 14, color: Colors.red)),
                      ],
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: const Text("All modules completed! 🎉",
                        style: TextStyle(fontSize: 16, color: Colors.green)),
                  ),

                const SizedBox(height: 24),

                // ───── Completed Modules ─────
                Text("COMPLETED MODULES",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green[800])),
                const SizedBox(height: 8),
                if (completedModules.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: completedModules
                        .map((m) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.green.shade200),
                                ),
                                child: Text(m['title'] ?? 'Unknown Module',
                                    style: const TextStyle(fontSize: 16, color: Colors.green)),
                              ),
                            ))
                        .toList(),
                  )
                else
                  const Text("No modules completed yet.", style: TextStyle(fontSize: 16)),

                const SizedBox(height: 32),

                // ───── Logout Button ─────
                Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      final GoogleSignIn googleSignIn = GoogleSignIn();

                      // Sign out from Firebase
                      await FirebaseAuth.instance.signOut();

                      // Sign out from Google (forces account picker next time)
                      if (await googleSignIn.isSignedIn()) {
                        await googleSignIn.disconnect();
                        await googleSignIn.signOut();
                      }

                      // Navigate to AuthScreen
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const AuthScreen()),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: const Text("LOGOUT", style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ───── Stat Card with Gradient ─────
  Widget _buildStatCard(String title, String value, Color color, {bool gradient = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: gradient
              ? LinearGradient(
                  colors: [color.withOpacity(0.7), color],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: gradient ? null : color.withOpacity(0.1),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: gradient ? Colors.white : color)),
            const SizedBox(height: 4),
            Text(title, style: TextStyle(fontSize: 14, color: gradient ? Colors.white70 : Colors.black54)),
          ],
        ),
      ),
    );
  }
}

// ───── Achievement Model ─────
class _Achievement {
  final String label;
  final IconData icon;
  final Color color;
  _Achievement(this.label, this.icon, this.color);
}

// ───── Achievement Widget ─────
class _AchievementWidget extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _AchievementWidget({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
