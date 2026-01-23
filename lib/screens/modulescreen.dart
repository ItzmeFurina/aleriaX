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
  final bool isGuest; // true = guest, false = online
  const ModulesScreen({super.key, this.isGuest = false});

  @override
  State<ModulesScreen> createState() => _ModulesScreenState();
}

class _ModulesScreenState extends State<ModulesScreen> {
  int unlockedModule = 1;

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
    } else {
      _loadOnlineProgress();
    }
  }

  Future<void> _loadGuestProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      unlockedModule = prefs.getInt('unlockedModule') ?? 1;
    });
  }

  Future<void> _saveGuestProgress(int moduleId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('unlockedModule', moduleId);
  }

  Future<void> _loadOnlineProgress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data();
        final progress =
            List<Map<String, dynamic>>.from(data?['progress'] ?? []);

        setState(() {
          if (progress.isEmpty) {
            unlockedModule = 1;
          } else {
            unlockedModule =
                (progress.map((m) => m['id'] as int).reduce(
                        (a, b) => a > b ? a : b)) +
                    1;
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading online progress: $e');
    }
  }

  Future<void> _saveOnlineProgress(
      int moduleId, int points, String title) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef =
        FirebaseFirestore.instance.collection('users').doc(user.uid);

    await docRef.set({
      'progress': FieldValue.arrayUnion([
        {'id': moduleId, 'title': title, 'completed': true}
      ]),
      'points': FieldValue.increment(points),
    }, SetOptions(merge: true));
  }

  void completeModule(int moduleId, {int points = 0}) {
    if (moduleId >= unlockedModule) {
      setState(() {
        unlockedModule = moduleId + 1;
      });

      if (widget.isGuest) {
        _saveGuestProgress(unlockedModule);
      } else {
        final title = modules
            .firstWhere((m) => m["id"] == moduleId)["title"] as String;
        _saveOnlineProgress(moduleId, points, title);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double progressValue =
        (unlockedModule - 1) / modules.length.clamp(1, modules.length);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// ✅ SCROLLABLE HEADER
            Header(
              title:
                  widget.isGuest ? "Learning Module (Guest)" : "Learning Module",
              logo: Image.asset(
                'assets/cockatoo.png',
                height: 40,
                width: 40,
                 fit: BoxFit.fill,
              ),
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
                    final bool isUnlocked = moduleId <= unlockedModule;

                    return Opacity(
                      opacity: isUnlocked ? 1.0 : 0.4,
                      child: ModuleCard(
                        title: m["title"] as String,
                        description: m["description"] as String,
                        time: m["time"] as String,
                        topics: [],
                        onStart: isUnlocked
                            ? () async {
                                Widget lessonScreen;
                                switch (moduleId) {
                                  case 1:
                                    lessonScreen = Lesson1Screen(
                                      moduleId: moduleId,
                                      isGuest: widget.isGuest,
                                      onComplete: completeModule,
                                    );
                                    break;
                                  case 2:
                                    lessonScreen = Lesson2Screen(
                                      moduleId: moduleId,
                                      isGuest: widget.isGuest,
                                      onComplete: completeModule,
                                    );
                                    break;
                                  case 3:
                                    lessonScreen = Lesson3Screen(
                                      moduleId: moduleId,
                                      isGuest: widget.isGuest,
                                      onComplete: completeModule,
                                    );
                                    break;
                                  default:
                                    lessonScreen = Lesson1Screen(
                                      moduleId: moduleId,
                                      isGuest: widget.isGuest,
                                      onComplete: completeModule,
                                    );
                                }

                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => lessonScreen,
                                  ),
                                );
                              }
                            : () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Finish the previous module to unlock this.",
                                    ),
                                  ),
                                );
                              },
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
}
