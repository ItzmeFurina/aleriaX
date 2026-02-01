import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../components/header.dart';
import '../components/progress.dart';
import '../components/module.dart';
import '../lesson/lesson1.dart';
import '../lesson/lesson2Screen.dart';
import '../lesson/lesson3screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ModulesScreen extends StatefulWidget {
  final bool isGuest;
  const ModulesScreen({super.key, this.isGuest = false});

  @override
  State<ModulesScreen> createState() => _ModulesScreenState();
}

class _ModulesScreenState extends State<ModulesScreen> {
  int guestUnlockedModule = 1;

  final List<Map<String, Object>> modules = [
    {
      "id": 1,
      "title": "Mounts Palay-Palay–Mataas-na-Gulod Protected Landscape",
      "description": "Learn about this important area in Cavite and Batangas.",
      "time": "25 min",
    },
    {
      "id": 2,
      "title": "Introduction to Avian Biodiversity",
      "description": "Learn about the importance of birds in ecosystems.",
      "time": "15 min",
    },
    {
      "id": 3,
      "title": "Bird Identification Basics",
      "description": "Master the fundamentals of identifying species.",
      "time": "20 min",
    },
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isGuest) {
      _loadGuestProgress();
    }
  }

  // --- GUEST LOGIC ---
  Future<void> _loadGuestProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      guestUnlockedModule = prefs.getInt('unlockedModule') ?? 1;
    });
  }

  Future<void> _saveGuestProgress(int moduleId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('unlockedModule', moduleId);
  }

  // --- ONLINE LOGIC ---
  Future<void> _saveOnlineProgress(int moduleId, int points, String title) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);

    // ✅ FieldValue.arrayUnion ensures na hindi magdu-duplicate ang same module object sa progress list.
    await docRef.set({
      'progress': FieldValue.arrayUnion([
        {'id': moduleId, 'title': title, 'completed': true}
      ]),
      'points': FieldValue.increment(points),
    }, SetOptions(merge: true));
  }

  // 🔹 FIXED: COMPLETE MODULE LOGIC
  void completeModule(int moduleId, {int points = 0}) async {
    if (widget.isGuest) {
      if (moduleId >= guestUnlockedModule) {
        setState(() => guestUnlockedModule = moduleId + 1);
        _saveGuestProgress(guestUnlockedModule);
      }
    } else {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      try {
        // 1. Check muna natin sa DB kung tapos na ba talaga ang module na ito.
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        
        if (doc.exists) {
          final List progress = doc.data()?['progress'] ?? [];
          
          // 2. Hanapin kung ang moduleId ay nandun na sa progress array.
          bool isAlreadyCompleted = progress.any((m) => m['id'] == moduleId);

          if (!isAlreadyCompleted) {
            // 3. KUNG WALA PA: Save progress at dagdag points.
            final title = modules.firstWhere((m) => m["id"] == moduleId)["title"] as String;
            await _saveOnlineProgress(moduleId, points, title);
            debugPrint("Module $moduleId completed for the first time. Points added!");
          } else {
            // 4. KUNG NANDUN NA: Wag na magdagdag ng points.
            debugPrint("Module $moduleId already done. Skipping point increment.");
          }
        }
      } catch (e) {
        debugPrint("Error completing module: $e");
      }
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
            // Logic: Unlocked module is the highest completed ID + 1
            onlineUnlocked = (progress.map((m) => m['id'] as int).reduce((a, b) => a > b ? a : b)) + 1;
          }
        }

        return _buildModuleList(onlineUnlocked);
      },
    );
  }

  Widget _buildModuleList(int unlockedLevel) {
    // Progress bar value: (completed modules / total modules)
    final double progressValue = (unlockedLevel - 1) / modules.length;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Header(
              title: widget.isGuest ? "Learning Module (Guest)" : "Learning Module",
              logo: Image.asset('assets/cockatoo.png', height: 40, width: 40, fit: BoxFit.fill),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  ProgressCard(progress: progressValue),
                  const SizedBox(height: 16),
                  ...modules.map((m) {
                    final int moduleId = m["id"] as int;
                    final bool isUnlocked = moduleId <= unlockedLevel;

                    return Opacity(
                      opacity: isUnlocked ? 1.0 : 0.4,
                      child: ModuleCard(
                        title: m["title"] as String,
                        description: m["description"] as String,
                        time: m["time"] as String,
                        topics: const [],
                        onStart: isUnlocked
                            ? () => _navigateToLesson(moduleId)
                            : () => _showLockedMessage(),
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
      const SnackBar(content: Text("Finish the previous module to unlock this.")),
    );
  }
}