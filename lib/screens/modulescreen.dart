import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Import your lesson screens
import '../lesson/lesson1.dart';
import '../lesson/lesson2Screen.dart';
import '../lesson/lesson3screen.dart';

// Import your custom components
import '../components/module.dart';
import '../components/unlock_dialog.dart'; // <--- Ito yung bagong hiwalay na file
import '../data/modules_data.dart';

class ModulesScreen extends StatefulWidget {
  final bool isGuest;
  const ModulesScreen({super.key, this.isGuest = false});

  @override
  State<ModulesScreen> createState() => _ModulesScreenState();
}

class _ModulesScreenState extends State<ModulesScreen> {
  int guestUnlockedModule = 1;

  // Module data moved to `lib/data/modules_data.dart` as `kModules`

  @override
  void initState() {
    super.initState();
    if (widget.isGuest) {
      _loadGuestProgress();
    }
  }

  // --- PERSISTENCE LOGIC ---
  Future<void> _loadGuestProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      guestUnlockedModule = prefs.getInt('unlockedModule') ?? 1;
    });
  }

  // --- COMPLETION & UNLOCK POP-UP LOGIC ---
  void completeModule(int moduleId, {int points = 10}) async {
    bool newlyUnlocked = false;
    debugPrint('completeModule called: moduleId=$moduleId, isGuest=${widget.isGuest}, points=$points');

    if (widget.isGuest) {
      if (moduleId >= guestUnlockedModule) {
        newlyUnlocked = true;
        guestUnlockedModule = moduleId + 1;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('unlockedModule', guestUnlockedModule);
        setState(() {});
      }
    } else {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.exists) {
          final List progress = doc.data()?['progress'] ?? [];
          bool isAlreadyCompleted = progress.any((m) => m['id'] == moduleId);

          debugPrint('User progress found: ${progress.length} entries, alreadyCompleted=$isAlreadyCompleted');

          if (!isAlreadyCompleted) {
            newlyUnlocked = true;
            final moduleMap = kModules.firstWhere(
              (m) => m["id"] == moduleId,
              orElse: () => kModules.first,
            );
            final title = moduleMap["title"] as String;

            await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
              'progress': FieldValue.arrayUnion([
                {'id': moduleId, 'title': title, 'completed': true}
              ]),
              'points': FieldValue.increment(points),
            }, SetOptions(merge: true));
            debugPrint('Progress updated on firestore for user ${user.uid}, module $moduleId');
          }
        }
      } catch (e) {
        debugPrint("Error: $e");
      }
    }

    // TRIGGER ANG POP-UP KUNG MAY BAGONG UNLOCK (at hindi pa last module)
    if (newlyUnlocked && moduleId < kModules.length) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => UnlockSuccessDialog(
          completedId: moduleId,
          unlockedId: moduleId + 1,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isGuest) {
      return _buildModuleList(guestUnlockedModule);
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text("Please login")));

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        int onlineUnlocked = 1;
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>?;
          final progress = List<dynamic>.from(data?['progress'] ?? []);
          if (progress.isNotEmpty) {
            onlineUnlocked = (progress.map((m) => m['id'] as int).reduce((a, b) => a > b ? a : b)) + 1;
          }
        }
        return _buildModuleList(onlineUnlocked, snapshot: snapshot);
      },
    );
  }

  Widget _buildModuleList(int unlockedLevel, {AsyncSnapshot<DocumentSnapshot>? snapshot}) {
    final double progressValue = ((unlockedLevel - 1) / kModules.length).clamp(0.0, 1.0);
    
    String displayName = "Explorer";
    int points = 0;
    if (snapshot != null && snapshot.hasData && snapshot.data!.exists) {
      final data = snapshot.data!.data() as Map<String, dynamic>?;
      displayName = data?['fullName'] ?? "Explorer";
      points = data?['points'] ?? 0;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. HEADER SECTION
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 60, left: 25, right: 25, bottom: 25),
              decoration: const BoxDecoration(
                color: Color(0xFF1B5E20),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Welcome back,", style: TextStyle(color: Colors.white70, fontSize: 14)),
                          Text(
                            widget.isGuest ? "Guest User" : displayName,
                            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.stars, color: Color(0xFFF9A825), size: 20),
                            const SizedBox(width: 5),
                            Text("$points pts", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  ProgressCard(progress: progressValue),
                ],
              ),
            ),

            // 2. LEARNING PATH SECTION
            Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Your Learning Path",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
                  ),
                  const SizedBox(height: 15),
                  ...kModules.map((m) {
                    final int moduleId = m["id"] as int;
                    final bool isUnlocked = moduleId <= unlockedLevel;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Opacity(
                        opacity: isUnlocked ? 1.0 : 0.5,
                        child: ModuleCard(
                          title: m["title"] as String,
                          description: m["description"] as String,
                          time: m["time"] as String,
                          topics: const [],
                          onStart: isUnlocked
                              ? () => _navigateToLesson(moduleId)
                              : () => _showLockedMessage(),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToLesson(int moduleId) {
    Widget lessonScreen;
    switch (moduleId) {
      case 1: lessonScreen = Lesson1Screen(moduleId: moduleId, isGuest: widget.isGuest, onComplete: completeModule); break;
      case 2: lessonScreen = Lesson2Screen(moduleId: moduleId, isGuest: widget.isGuest, onComplete: completeModule); break;
      case 3: lessonScreen = Lesson3Screen(moduleId: moduleId, isGuest: widget.isGuest, onComplete: completeModule); break;
      default: lessonScreen = Lesson1Screen(moduleId: moduleId, isGuest: widget.isGuest, onComplete: completeModule);
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => lessonScreen));
  }

  void _showLockedMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Locked! Complete previous modules to unlock."),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

// --- ANIMATED PROGRESS CARD ---
class ProgressCard extends StatelessWidget {
  final double progress;
  const ProgressCard({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: Color(0xFFF9A825), size: 18),
              SizedBox(width: 8),
              Text("Environment Academy", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 15),
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Container(
                    height: 10,
                    width: constraints.maxWidth,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.fastOutSlowIn,
                    height: 10,
                    width: constraints.maxWidth * progress,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF9A825), Colors.orangeAccent],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${(progress * 100).toInt()}% Journey Completed",
                style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const Icon(Icons.flag_circle, color: Colors.white70, size: 16),
            ],
          ),
        ],
      ),
    );
  }
}