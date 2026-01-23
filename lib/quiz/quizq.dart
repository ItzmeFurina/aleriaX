import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'quiz.dart';

class QuizQuestionScreen extends StatefulWidget {
  final int moduleId;
  final String difficulty;
  final bool isGuest;

  final Function({
    required bool passed,
    required int score,
  }) onQuizComplete;

  const QuizQuestionScreen({
    super.key,
    required this.moduleId,
    required this.difficulty,
    required this.isGuest,
    required this.onQuizComplete,
  });

  @override
  State<QuizQuestionScreen> createState() => _QuizQuestionScreenState();
}

class _QuizQuestionScreenState extends State<QuizQuestionScreen> {
  final bgPlayer = AudioPlayer();

  int current = 0;
  int score = 0;
  int hearts = 3;
  int? selectedIndex;
  bool answered = false;

  late List<Map<String, dynamic>> questions;

  // DENR Design Colors
  final Color denrDarkGreen = const Color(0xFF1B5E20);
  final Color denrPrimaryGreen = const Color(0xFF2E7D32);
  final Color denrAccentGold = const Color(0xFFF9A825);

  @override
  void initState() {
    super.initState();
    loadQuestions();
    playBG();
  }

  void loadQuestions() {
    questions = List<Map<String, dynamic>>.from(
      quizDB[widget.moduleId]![widget.difficulty]!,
    );
    shuffleQuestions();
  }

  void shuffleQuestions() {
    questions.shuffle(Random());
    for (var q in questions) {
      List choices = q["choices"];
      String correct = choices[q["answer"]];
      choices.shuffle(Random());
      q["answer"] = choices.indexOf(correct);
    }
  }

  Future<void> playBG() async {
    await bgPlayer.setAsset("assets/audio/bg1.ogg");
    await bgPlayer.setLoopMode(LoopMode.one);
    await bgPlayer.play();
  }

  Future<void> stopBG() async {
    await bgPlayer.stop();
  }

  @override
  void dispose() {
    bgPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = questions[current];
    double progress = (current + 1) / questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F0), // Nature-tinted background
      appBar: AppBar(
        backgroundColor: denrDarkGreen,
        elevation: 0,
        title: Text("Module ${widget.moduleId} Assessment", 
          style: const TextStyle(color:Colors.white,  fontSize: 18, fontWeight: FontWeight.bold)),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.favorite, color: Colors.redAccent, size: 20),
                const SizedBox(width: 4),
                Text("$hearts", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          )
        ],
      ),
      body: Column(
        children: [
          // Progress Bar
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            color: denrAccentGold,
            minHeight: 6,
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question Counter
                  Text(
                    "QUESTION ${current + 1} OF ${questions.length}",
                    style: TextStyle(
                      color: denrPrimaryGreen,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Question Text
                  Text(
                    q["question"],
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3436),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Choices List
                  ...List.generate(q["choices"].length, (index) {
                    bool isCorrect = q["answer"] == index;
                    bool isSelected = index == selectedIndex;
                    
                    Color cardColor = Colors.white;
                    Color borderColor = Colors.transparent;
                    Widget icon = const SizedBox.shrink();

                    if (answered) {
                      if (isCorrect) {
                        cardColor = const Color(0xFFE8F5E9);
                        borderColor = Colors.green;
                        icon = const Icon(Icons.check_circle, color: Colors.green);
                      } else if (isSelected) {
                        cardColor = const Color(0xFFFFEBEE);
                        borderColor = Colors.red;
                        icon = const Icon(Icons.cancel, color: Colors.red);
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GestureDetector(
                        onTap: answered ? null : () {
                          setState(() {
                            selectedIndex = index;
                            answered = true;
                            if (isCorrect) {
                              score += 10;
                            } else {
                              hearts--;
                            }
                          });

                          Future.delayed(const Duration(milliseconds: 1200), () {
                            nextQuestion();
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: borderColor, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  q["choices"][index],
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              icon,
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void nextQuestion() {
    if (hearts <= 0) {
      finishQuiz(failed: true);
      return;
    }

    if (current == questions.length - 1) {
      finishQuiz(failed: false);
      return;
    }

    if (mounted) {
      setState(() {
        current++;
        answered = false;
        selectedIndex = null;
      });
    }
  }

  void finishQuiz({required bool failed}) async {
    await stopBG();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        final title = failed ? "Assessment Failed" : "Assessment Complete";
        final icon = failed ? Icons.sentiment_very_dissatisfied : Icons.verified_user;
        final themeColor = failed ? Colors.red[700]! : denrPrimaryGreen;

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 60, color: themeColor),
              const SizedBox(height: 16),
              Text(title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: themeColor)),
              const SizedBox(height: 8),
              Text(
                failed 
                  ? "Don't give up! Nature needs your knowledge. Try again to proceed." 
                  : "Excellent work! You've demonstrated great understanding of our environment.",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
              const Divider(height: 32),
              Text("SCORE: $score", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            if (failed)
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[200], foregroundColor: Colors.black),
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onQuizComplete(passed: false, score: score);
                  Navigator.of(context).pop();
                },
                child: const Text("Exit"),
              ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor,
                padding: const EdgeInsets.symmetric(horizontal: 32),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
              ),
              onPressed: () {
                Navigator.of(context).pop();
                if (failed) {
                  setState(() {
                    current = 0;
                    score = 0;
                    hearts = 3;
                    selectedIndex = null;
                    answered = false;
                    shuffleQuestions();
                  });
                  playBG();
                } else {
                  widget.onQuizComplete(passed: true, score: score);
                  Navigator.of(context).pop();
                }
              },
              child: Text(failed ? "Try Again" : "Continue", style: const TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}