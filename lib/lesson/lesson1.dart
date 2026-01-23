import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../quiz/quizq.dart';

class Lesson1Screen extends StatefulWidget {
  final int moduleId;
  final bool isGuest;
  final Function(int moduleId, {int points}) onComplete;
  final bool alreadyPassed;

  const Lesson1Screen({
    super.key,
    required this.moduleId,
    required this.isGuest,
    required this.onComplete,
    this.alreadyPassed = false,
  });

  @override
  State<Lesson1Screen> createState() => _Lesson1ScreenState();
}

class _Lesson1ScreenState extends State<Lesson1Screen>
    with SingleTickerProviderStateMixin {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;

  bool lessonFinished = false;
  bool dialogShown = false;

  late AnimationController _animationController;
  late Animation<double> _fadeIn;

  // DENR Colors
  final Color denrDarkGreen = const Color(0xFF1B5E20);
  final Color denrPrimaryGreen = const Color(0xFF2E7D32);
  final Color denrLightGreen = const Color(0xFFE8F5E9);
  final Color denrAccentGold = const Color(0xFFF9A825);

  @override
  void initState() {
    super.initState();

    // Video setup
    _videoController = VideoPlayerController.asset("assets/mp4/kokoro.mp4")
      ..initialize().then((_) {
        if (mounted) setState(() {});
      })
      ..addListener(_videoListener);

    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: false,
      looping: false,
      materialProgressColors: ChewieProgressColors(
        playedColor: denrPrimaryGreen,
        handleColor: denrAccentGold,
        backgroundColor: Colors.grey,
        bufferedColor: Colors.white70,
      ),
    );

    // Animation setup
    _animationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _fadeIn = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeIn));
    _animationController.forward();

    // Load completion state
    _loadCompletionStatus();
  }

  Future<void> _loadCompletionStatus() async {
    if (widget.isGuest) {
      final prefs = await SharedPreferences.getInstance();
      final completed =
          prefs.getBool('module_${widget.moduleId}_passed') ?? false;
      if (completed) setState(() => lessonFinished = true);
    } else {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();
        final completed = doc.data()?['module_${widget.moduleId}_passed'] ?? false;
        if (completed) setState(() => lessonFinished = true);
      }
    }
  }

  void _videoListener() {
    if (_videoController.value.isInitialized &&
        _videoController.value.position >= _videoController.value.duration &&
        !lessonFinished) {
      setState(() => lessonFinished = true);
      _showFinishedDialog();
    }
  }

  @override
  void dispose() {
    _videoController.removeListener(_videoListener);
    _videoController.dispose();
    _chewieController?.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _takeQuiz() {
    if (!lessonFinished) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizQuestionScreen(
          moduleId: widget.moduleId,
          difficulty: "Easy",
          isGuest: widget.isGuest,
          onQuizComplete: ({required bool passed, required int score}) async {
            if (!passed) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    "❌ You must PASS the quiz to unlock the next module.",
                  ),
                ),
              );
              return;
            }

            // Save completion state
            if (widget.isGuest) {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('module_${widget.moduleId}_passed', true);
            } else {
              final uid = FirebaseAuth.instance.currentUser?.uid;
              if (uid != null) {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .set({'module_${widget.moduleId}_passed': true},
                        SetOptions(merge: true));
              }
            }

            setState(() => lessonFinished = true);

            final points = widget.isGuest ? 0 : score;
            widget.onComplete(widget.moduleId, points: points);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  void _showFinishedDialog() {
    if (dialogShown || widget.alreadyPassed) return;
    dialogShown = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "🎉 Congratulations!",
          style: TextStyle(color: denrDarkGreen, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "You have finished this module.\n\nTake the quiz to proceed to Module 2.",
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _takeQuiz();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: denrPrimaryGreen,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              "Take Quiz",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quizEnabled = lessonFinished;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        backgroundColor: denrDarkGreen,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "LESSON ${widget.moduleId}",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            fontSize: 18,
            color: Colors.white
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeIn,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [denrDarkGreen, denrPrimaryGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Mt. Palay-Palay Module",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Protecting biodiversity for a sustainable future.",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Video Player
                    Transform.translate(
                      offset: const Offset(0, 10),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _videoController.value.isInitialized
                            ? AspectRatio(
                                aspectRatio: _videoController.value.aspectRatio,
                                child: Chewie(controller: _chewieController!),
                              )
                            : Container(
                                height: 200,
                                color: Colors.black12,
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    _buildSectionHeader(Icons.info_outline, "Module Overview"),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: const Text(
                        "Mt. Palay-Palay is a protected forest area in the Philippines, "
                        "known for its rich biodiversity including endemic flora and fauna. "
                        "This lesson will guide you through its ecological significance, "
                        "conservation efforts, and sustainable tourism practices.",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.6,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    // Quiz Button
                    Center(
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: quizEnabled ? _takeQuiz : null,
                              icon: Icon(
                                widget.alreadyPassed || lessonFinished
                                    ? Icons.check_circle
                                    : Icons.play_lesson,
                                color: Colors.white,
                              ),
                              label: Text(
                                widget.alreadyPassed || lessonFinished
                                    ? "MODULE COMPLETED"
                                    : "TAKE QUIZ",
                                style: const TextStyle(
                                  letterSpacing: 1.1,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: denrPrimaryGreen,
                                disabledBackgroundColor: Colors.grey[400],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 4,
                              ),
                            ),
                          ),
                          if (!quizEnabled)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                "🔒 Complete the video to unlock",
                                style: TextStyle(
                                    color: Colors.grey[600], fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                    // Eco Tips
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: denrLightGreen,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: denrPrimaryGreen.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.eco, color: denrDarkGreen, size: 24),
                              const SizedBox(width: 8),
                              Text(
                                "Eco Tips 🌱",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: denrDarkGreen,
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: Divider(),
                          ),
                          _buildBulletPoint("Respect wildlife habitats"),
                          _buildBulletPoint("Avoid littering"),
                          _buildBulletPoint("Stick to marked trails"),
                          _buildBulletPoint("Support local conservation efforts"),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper: Section Header
  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: denrPrimaryGreen, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: denrDarkGreen,
          ),
        ),
      ],
    );
  }

  // Helper: Bullet point
  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("•",
              style: TextStyle(
                  color: denrPrimaryGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
