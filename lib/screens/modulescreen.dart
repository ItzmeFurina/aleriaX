import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:animate_do/animate_do.dart';

// Components
import '../components/module.dart';
import '../components/unlock_dialog.dart';
import '../components/header.dart';
import '../components/dailybonus.dart';
import '../data/modules_data.dart';
import '../components/instructions_dialog.dart';

// Lesson Screens
import '../lesson/lesson_screen.dart';
import '../lesson/lesson_model.dart';

class ModulesScreen extends StatefulWidget {
  final bool isGuest;
  const ModulesScreen({super.key, this.isGuest = false});

  @override
  State<ModulesScreen> createState() => _ModulesScreenState();
}

class _ModulesScreenState extends State<ModulesScreen> {
  int guestUnlockedModule = 1;

  // CONSISTENT COLORS FROM VIDEOS SCREEN
  static const Color denrDarkGreen = Color(0xFF1B5E20);
  static const Color denrPrimaryGreen = Color(0xFF2E7D32);
  static const Color denrAccentGreen = Color(0xFF4CAF50);
  static const Color bgLeaf = Color(0xFFF1F8E9); 

  @override
  void initState() {
    super.initState();
    if (widget.isGuest) {
      _loadGuestProgress();
    }
    // Auto-show instructions once when the app is first opened (persisted).
    _maybeShowInstructionsAuto();
  }

  Future<void> _maybeShowInstructionsAuto() async {
    final prefs = await SharedPreferences.getInstance();
    // Use a modules-screen-specific key so the dialog appears the first
    // time the user opens the Modules screen (not tied to app startup).
    final shown = prefs.getBool('modulescreen_instructions_shown') ?? false;
    if (!shown) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await showInstructionsDialog(context);
        await prefs.setBool('modulescreen_instructions_shown', true);
      });
    }
  }

  Future<void> _loadGuestProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      guestUnlockedModule = prefs.getInt('unlockedModule') ?? 1;
    });
  }

  void _showClaimedDialog(int points) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => FadeInUp(
        duration: const Duration(milliseconds: 400),
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZoomIn(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: bgLeaf,
                      shape: BoxShape.circle,
                      border: Border.all(color: denrAccentGreen.withOpacity(0.3), width: 2),
                    ),
                    child: const Icon(LucideIcons.partyPopper, color: denrPrimaryGreen, size: 50),
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  "STREAK SECURED!",
                  style: TextStyle(
                    color: denrDarkGreen,
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "You've received $points points.\nYour journey continues!",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: denrPrimaryGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 60),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    elevation: 0,
                  ),
                  child: const Text("AWESOME!", style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _claimDailyReward(int currentStreak, int currentPoints) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || widget.isGuest) return;

    DateTime today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    int nextStreak = (currentStreak >= 7) ? 1 : currentStreak + 1;
    int rewardPoints = nextStreak * 5; 

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'points': currentPoints + rewardPoints,
        'streak': nextStreak,
        'lastLogin': Timestamp.fromDate(today),
        'lastClaimDate': Timestamp.fromDate(today),
      });
      _showClaimedDialog(rewardPoints);
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  int _parseProgressId(dynamic id) {
    if (id is int) return id;
    if (id is double) return id.toInt();
    if (id is String) return int.tryParse(id) ?? 0;
    return 0;
  }

  int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is num) return value.toInt();
    return 0;
  }

  void completeModule(int moduleId, {int points = 10}) async {
    bool newlyUnlocked = false;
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
        final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
        final doc = await docRef.get();
        final List progress = doc.data()?['progress'] ?? [];

        if (!progress.any((m) => _parseProgressId(m is Map ? m['id'] : null) == moduleId)) {
          newlyUnlocked = true;
          final moduleMap = kModules.firstWhere((m) => m["id"] == moduleId);
          final title = moduleMap["titleKey"] != null
              ? tr(moduleMap["titleKey"] as String)
              : moduleMap["title"] as String;
          await docRef.set({
            'progress': FieldValue.arrayUnion([{'id': moduleId, 'title': title, 'completed': true}]),
            if (points > 0) 'points': FieldValue.increment(points),
          }, SetOptions(merge: true));
        }
      } catch (e) {
        debugPrint("Error: $e");
      }
    }
    if (newlyUnlocked) {
      final nextModuleId = moduleId < kModules.length ? moduleId + 1 : moduleId;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => UnlockSuccessDialog(
          completedId: moduleId,
          unlockedId: nextModuleId,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (!widget.isGuest && user == null) return const Scaffold(body: Center(child: Text("Please login")));

    return Scaffold(
      backgroundColor: bgLeaf,
      body: StreamBuilder<DocumentSnapshot>(
        stream: widget.isGuest ? null : FirebaseFirestore.instance.collection('users').doc(user!.uid).snapshots(),
        builder: (context, snapshot) {
          int unlockedLevel = widget.isGuest ? guestUnlockedModule : 1;
          int points = 0;
          int streak = 0;
          Timestamp? lastClaimTimestamp;
          String displayName = widget.isGuest ? "Guest Scout" : "Explorer";

          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>?;
            if (data != null) {
              displayName = data['fullName'] ?? "Explorer";
              points = _parseInt(data['points']);
              streak = _parseInt(data['streak']);
              lastClaimTimestamp = data['lastClaimDate'] as Timestamp?;
              final progress = List<dynamic>.from(data['progress'] ?? []);
              if (progress.isNotEmpty) {
                final validIds = progress
                    .map<int>((m) => _parseProgressId(m is Map ? m['id'] : null))
                    .where((id) => id > 0);
                if (validIds.isNotEmpty) {
                  unlockedLevel = validIds.reduce((a, b) => a > b ? a : b) + 1;
                }
              }
            }
          }

          bool canClaim = false;
          DateTime now = DateTime.now();
          DateTime today = DateTime(now.year, now.month, now.day);
          if (lastClaimTimestamp == null) {
            canClaim = true;
          } else {
            DateTime lastDate = lastClaimTimestamp.toDate();
            DateTime lastDateOnly = DateTime(lastDate.year, lastDate.month, lastDate.day);
            canClaim = today.difference(lastDateOnly).inDays >= 1;
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: ModernHeader(
                  name: displayName,
                  pts: points,
                  streak: streak,
                  prog: ((unlockedLevel - 1) / kModules.length).clamp(0.0, 1.0),
                ),
              ),

              if (!widget.isGuest)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 25, 24, 0),
                    child: FadeInUp(
                      duration: const Duration(milliseconds: 600),
                      child: DailyBonusSection(
                        streak: streak, 
                        canClaim: canClaim, 
                        currentPoints: points, 
                        onClaim: () => _claimDailyReward(streak, points)
                      ),
                    ),
                  ),
                ),

              // LEARNING TRAIL HEADER WITH DUOLINGO-STYLE CIRCULAR '!' BUTTON
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 35, 24, 20),
                sliver: SliverToBoxAdapter(
                  child: FadeIn(
                    duration: const Duration(milliseconds: 800),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // LEFT SIDE: Title
                        Row(
                          children: [
                            Container(
                              width: 5,
                              height: 20,
                              decoration: BoxDecoration(
                                color: denrPrimaryGreen,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              tr('learning_trail'), 
                              style: const TextStyle(
                                fontSize: 14, 
                                fontWeight: FontWeight.w900, 
                                color: denrDarkGreen, 
                                letterSpacing: 1.2
                              )
                            ),
                          ],
                        ),
                        
                        // RIGHT SIDE: Level Badge & Circular '!' Button
                        Row(
                          children: [
                            // Level Pill
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white, 
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.shade300)
                              ),
                              child: Text(
                                "LVL $unlockedLevel", 
                                style: const TextStyle(
                                  color: Colors.blueGrey, 
                                  fontWeight: FontWeight.w800, 
                                  fontSize: 10,
                                  letterSpacing: 0.5,
                                )
                              ),
                            ),
                            const SizedBox(width: 12),
                            
                            // PERFECT CIRCULAR '!' BUTTON (Learning App Style)
                            GestureDetector(
                              onTap: () => showInstructionsDialog(context),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.grey.shade300, 
                                    width: 1.5
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Text(
                                    "!",
                                    style: TextStyle(
                                      color: denrDarkGreen, // DENR Green color para bumagay
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final m = kModules[index];
                    final int moduleId = m['id'] as int? ?? 0;
                    final bool isUnlocked = moduleId <= unlockedLevel;
                    
                    return FadeInUp(
                      delay: Duration(milliseconds: 100 * index),
                      child: ModuleCard(
                        title: m["titleKey"] != null ? tr(m["titleKey"] as String) : m["title"] as String? ?? "Module",
                        description: m["descriptionKey"] != null ? tr(m["descriptionKey"] as String) : m["description"] as String? ?? "",
                        time: m["time"] as String? ?? "0 min",
                        imagePath: m["imagePath"] as String?, 
                        topics: (m["topics"] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ["Ecosystems", "Nature"],
                        isUnlocked: isUnlocked,
                        onStart: isUnlocked ? () => _navigateToLesson(moduleId) : () => _showLockedMessage(),
                      ),
                    );
                  }, childCount: kModules.length),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          );
        },
      ),
    );
  }

  void _navigateToLesson(int moduleId) {
    // Get the lesson data based on moduleId
    // moduleId is 1-based, denrLessons is 0-based
    final lessonIndex = moduleId - 1;
    if (lessonIndex < 0 || lessonIndex >= denrLessons.length) {
      _showLockedMessage();
      return;
    }
    
    final lessonData = denrLessons[lessonIndex];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LessonScreen(
          lessonData: lessonData,
          isGuest: widget.isGuest,
          onComplete: completeModule,
        ),
      ),
    );
  }

  void _showLockedMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Trail Locked! Complete the previous module first."),
        backgroundColor: denrDarkGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }
}