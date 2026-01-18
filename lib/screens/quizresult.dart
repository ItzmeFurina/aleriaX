import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'quizquestion.dart'; // make sure to import your quiz screen

class QuizResultScreen extends StatefulWidget {
  final int score;
  final int total;
  final String title;
  final String difficulty;

  const QuizResultScreen({super.key, 
    required this.score,
    required this.total,
    required this.title,
    required this.difficulty,
  });

  @override
  _QuizResultScreenState createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  final AudioPlayer resultPlayer = AudioPlayer();
  final int passingScore = 7; // Example: passing is 7 out of 10

  @override
  void initState() {
    super.initState();
    playResultSound();
  }

  Future<void> playResultSound() async {
    try {
      if (widget.score >= passingScore) {
        await resultPlayer.play(AssetSource('audio/congrats.ogg'));
      } else {
        await resultPlayer.play(AssetSource('audio/Fail.ogg'));
      }
    } catch (e) {
      print("Result sound error: $e");
    }
  }

  @override
  void dispose() {
    resultPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool passed = widget.score >= passingScore;

    return Scaffold(
      backgroundColor: Color(0xFFF4F5F7),
      appBar: AppBar(
        backgroundColor: Colors.green[700],
        title: Text("Results"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("${widget.difficulty} - ${widget.title}",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),

            SizedBox(height: 20),

            Text("Score: ${widget.score} / ${widget.total}",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),

            SizedBox(height: 20),

            Text(
              passed ? "🎉 Congratulations!" : "❌ Failed, Try Again",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: passed ? Colors.green : Colors.red),
            ),

            SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    padding:
                        EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                  ),
                  onPressed: () {
                    Navigator.pop(context); // Back to topics
                  },
                  child: Text("Back",
                      style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
                SizedBox(width: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[700],
                    padding:
                        EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                  ),
                  onPressed: () {
                    // Restart the same quiz
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizQuestionScreen(
                          title: widget.title,
                          difficulty: widget.difficulty,
                        ),
                      ),
                    );
                  },
                  child: Text("Try Again",
                      style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
