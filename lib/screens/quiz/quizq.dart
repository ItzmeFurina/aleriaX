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

    return Scaffold(
      appBar: AppBar(
        title: Text("Module ${widget.moduleId} Quiz"),
        actions: [
          Row(
            children: [
              const Icon(Icons.favorite, color: Colors.red),
              Text(" $hearts"),
              const SizedBox(width: 12),
            ],
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Question ${current + 1} / ${questions.length}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            Text(q["question"], style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            ...List.generate(q["choices"].length, (index) {
              bool isCorrect = q["answer"] == index;
              Color? color;

              if (answered && index == selectedIndex) {
                color = isCorrect ? Colors.green : Colors.red;
              }

              return GestureDetector(
                onTap: answered
                    ? null
                    : () {
                        setState(() {
                          selectedIndex = index;
                          answered = true;

                          if (isCorrect) {
                            score += 10;
                          } else {
                            hearts--;
                          }
                        });

                        Future.delayed(const Duration(seconds: 1), () {
                          nextQuestion();
                        });
                      },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: color ?? Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(q["choices"][index]),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void nextQuestion() {
    if (hearts <= 0) {
      finishQuiz(failed: true);
      return;
    }

    if (current == questions.length - 1) {
      bool failed = score < questions.length * 10;
      finishQuiz(failed: failed);
      return;
    }

    setState(() {
      current++;
      answered = false;
      selectedIndex = null;
    });
  }

  void finishQuiz({required bool failed}) async {
    await stopBG();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        if (widget.isGuest) {
          // Guest dialogs
          if (failed) {
            return AlertDialog(
              title: const Text("❌ You Failed!"),
              content: const Text(
                  "You need to finish this module to proceed to Module 2."),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // close dialog
                    setState(() {
                      current = 0;
                      score = 0;
                      hearts = 3;
                      selectedIndex = null;
                      answered = false;
                      shuffleQuestions();
                    });
                    playBG(); // restart music
                  },
                  child: const Text("Try Again"),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onQuizComplete(passed: false, score: score);
                    Navigator.of(context).pop(); // close quiz
                  },
                  child: const Text("Back"),
                ),
              ],
            );
          } else {
            return AlertDialog(
              title: const Text("🎉 Congratulations!"),
              content: const Text("You may proceed to the next module."),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onQuizComplete(passed: true, score: score);
                    Navigator.of(context).pop();
                  },
                  child: const Text("Back"),
                ),
              ],
            );
          }
        } else {
          // Logged-in users
          return AlertDialog(
            title: Text(failed ? "❌ You Failed!" : "🎉 Congratulations!"),
            content: Text("Your Score: $score / ${questions.length * 10}"),
            actions: [
              if (failed)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    setState(() {
                      current = 0;
                      score = 0;
                      hearts = 3;
                      selectedIndex = null;
                      answered = false;
                      shuffleQuestions();
                    });
                    playBG();
                  },
                  child: const Text("Try Again"),
                ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onQuizComplete(passed: !failed, score: score);
                  Navigator.of(context).pop();
                },
                child: const Text("Back"),
              ),
            ],
          );
        }
      },
    );
  }
}
