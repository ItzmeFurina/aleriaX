import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../quiz/quizq.dart';

class Lesson1Screen extends StatefulWidget {
  final int moduleId;
  final bool isGuest;
  final Function(int moduleId, {int points}) onComplete;

  const Lesson1Screen({
    super.key,
    required this.moduleId,
    required this.isGuest,
    required this.onComplete,
  });

  @override
  State<Lesson1Screen> createState() => _Lesson1ScreenState();
}

class _Lesson1ScreenState extends State<Lesson1Screen> {
  late VideoPlayerController _video;
  ChewieController? _chewie;

  @override
  void initState() {
    super.initState();

    _video = VideoPlayerController.asset("assets/mp4/kokoro.mp4")
      ..initialize().then((_) {
        if (mounted) setState(() {});
      });

    _chewie = ChewieController(
      videoPlayerController: _video,
      autoPlay: false,
      looping: false,
    );
  }

  @override
  void dispose() {
    _video.dispose();
    _chewie?.dispose();
    super.dispose();
  }

  // ===============================
  // TAKE QUIZ
  // ===============================
  void _takeQuiz() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizQuestionScreen(
          moduleId: widget.moduleId,
          difficulty: "Easy",
          isGuest: widget.isGuest,

          // ✅ IMPORTANT: PASS / FAIL LOGIC HERE
          onQuizComplete: ({
            required bool passed,
            required int score,
          }) {
            if (!passed) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    "❌ You must PASS the quiz to unlock the next module.",
                  ),
                ),
              );
              return; // 🚫 STOP — DO NOT UNLOCK
            }

            final points = widget.isGuest ? 0 : score;

            // ✅ UNLOCK NEXT MODULE ONLY IF PASSED
            widget.onComplete(widget.moduleId, points: points);

            // Close quiz + lesson
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Lesson ${widget.moduleId}"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Lesson Content Here",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // VIDEO
            _video.value.isInitialized
                ? AspectRatio(
                    aspectRatio: _video.value.aspectRatio,
                    child: Chewie(controller: _chewie!),
                  )
                : const Center(child: CircularProgressIndicator()),

            const SizedBox(height: 30),

            // QUIZ BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _takeQuiz,
                child: const Text(
                  "Take Quiz",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
