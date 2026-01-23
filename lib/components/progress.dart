import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- THEME COLORS ---
const Color denrDarkGreen = Color(0xFF1B5E20);
const Color denrPrimaryGreen = Color(0xFF2E7D32);
const Color denrLightGreen = Color(0xFFE8F5E9);
const Color denrAccentGold = Color(0xFFF9A825);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DENR Progress Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double progress = 0;
  final int totalLessons = 5;
  bool isGuest = true; // Toggle this based on your Auth state
  String userId = "";

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  /// LOAD PROGRESS LOGIC
  Future<void> _loadProgress() async {
    double tempProgress = 0;
    if (isGuest) {
      final prefs = await SharedPreferences.getInstance();
      int completed = prefs.getInt('lessons_completed') ?? 0;
      tempProgress = completed / totalLessons;
    } else {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? "";
      if (uid.isNotEmpty) {
        userId = uid;
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        int completed = doc.data()?['lessons_completed'] ?? 0;
        tempProgress = completed / totalLessons;
      }
    }
    setState(() => progress = tempProgress.clamp(0.0, 1.0));
  }

  /// UPDATE PROGRESS LOGIC
  Future<void> _completeLesson() async {
    if (progress >= 1.0) return;

    if (isGuest) {
      final prefs = await SharedPreferences.getInstance();
      int completed = prefs.getInt('lessons_completed') ?? 0;
      completed++;
      await prefs.setInt('lessons_completed', completed);
    } else {
      if (userId.isEmpty) return;
      final doc = FirebaseFirestore.instance.collection('users').doc(userId);
      final snapshot = await doc.get();
      int completed = snapshot.data()?['lessons_completed'] ?? 0;
      completed++;
      await doc.set({'lessons_completed': completed}, SetOptions(merge: true));
    }
    _loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      appBar: AppBar(
        title: const Text("Learning Journey", 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: denrDarkGreen,
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Dark Green Header Background
          Container(
            height: 100,
            decoration: const BoxDecoration(
              color: denrDarkGreen,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              children: [
                // THE FIXED PROGRESS CARD
                ProgressCard(progress: progress),
                
                const SizedBox(height: 30),
                
                // MAIN ACTION SECTION
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      Icon(
                        progress >= 1.0 ? Icons.stars_rounded : Icons.menu_book_rounded,
                        size: 60,
                        color: progress >= 1.0 ? denrPrimaryGreen : denrAccentGold,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        progress >= 1.0 ? "Module Completed!" : "Lesson in Progress",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: denrDarkGreen,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "You have finished ${(progress * totalLessons).toInt()} out of $totalLessons lessons.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                      const SizedBox(height: 30),
                      
                      // ACTION BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: progress >= 1.0 ? null : _completeLesson,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: denrPrimaryGreen,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey[300],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            progress >= 1.0 ? "GO TO NEXT MODULE" : "COMPLETE CURRENT LESSON",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// THE FIXED PROGRESS CARD WITH LAYOUTBUILDER
class ProgressCard extends StatelessWidget {
  final double progress;
  const ProgressCard({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [denrPrimaryGreen, Color(0xFF1B5E20)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: denrPrimaryGreen.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Environment Academy",
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                  Text("Current Progress",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.auto_awesome, color: denrAccentGold),
              )
            ],
          ),
          const SizedBox(height: 25),
          
          // FIX: LayoutBuilder ensures constraints are passed to child
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  // Full-width background track
                  Container(
                    height: 12,
                    width: constraints.maxWidth,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  // Animated bar that fills exactly based on progress
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.fastOutSlowIn,
                    height: 12,
                    width: constraints.maxWidth * progress, 
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [denrAccentGold, Colors.orangeAccent],
                      ),
                      borderRadius: BorderRadius.circular(20),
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
                "${(progress * 100).toStringAsFixed(0)}% Completed",
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const Icon(Icons.flag_rounded, color: Colors.white70, size: 18),
            ],
          ),
        ],
      ),
    );
  }
}