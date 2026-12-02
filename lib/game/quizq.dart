import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:just_audio/just_audio.dart';
import 'gamedata.dart';

List<Map<String, dynamic>> buildRandomQuestionSet(
  List<Map<String, dynamic>> source, {
  required int limit,
}) {
  final allQuestions = source
      .map((question) => {
            'question': question['question'],
            'choices': List<String>.from(question['choices'] as List),
            'answer': question['answer'],
          })
      .toList();

  allQuestions.shuffle(Random());

  final questionCount = allQuestions.length < limit ? allQuestions.length : limit;
  return allQuestions.take(questionCount).toList();
}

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
  final sfxPlayer = AudioPlayer(); // 🎵 Dinagdag para sa sound effects (Tama/Mali)

  int current = 0;
  int score = 0;
  int hearts = 3;
  int? selectedIndex;
  bool answered = false;
  bool isMusicPlaying = true; // 🎵 Track music state

  late List<Map<String, dynamic>> questions;

  // Premium DENR Design Colors matching Sorting Game
  final Color primaryGreen = const Color(0xFF1B4332);
  final Color lightGreen = const Color(0xFF2D6A4F);
  final Color accentGold = const Color(0xFFFFB703);
  final Color dangerRed = const Color(0xFFD32F2F);
  final Color safeGreen = const Color(0xFF388E3C);

  static const int questionLimit = 10;

  @override
  void initState() {
    super.initState();
    loadQuestions();
    playBG();
  }

  void loadQuestions() {
    questions = buildRandomQuestionSet(
      quizDB[widget.moduleId]![widget.difficulty]!,
      limit: questionLimit,
    );
    shuffleQuestions();
  }

  void shuffleQuestions() {
    for (var q in questions) {
      final choices = List<String>.from(q["choices"] as List);
      final correct = choices[q["answer"] as int];
      choices.shuffle(Random());
      q["choices"] = choices;
      q["answer"] = choices.indexOf(correct);
    }
  }

  Future<void> playBG() async {
    try {
      await bgPlayer.setAsset("assets/audio/bg1.ogg");
      await bgPlayer.setLoopMode(LoopMode.one);
      if (isMusicPlaying) {
        await bgPlayer.play();
      }
    } catch (e) {
      debugPrint("Audio Error: $e");
    }
  }

  Future<void> stopBG() async {
    await bgPlayer.stop();
  }

  // 🎵 Function para i-toggle ang music
  void toggleMusic() {
    setState(() {
      isMusicPlaying = !isMusicPlaying;
      if (isMusicPlaying) {
        bgPlayer.play();
      } else {
        bgPlayer.pause();
      }
    });
  }

  // 🎵 Function para mag-play ng "Ting!" o "Bzzz!"
  Future<void> playSFX(bool isCorrect) async {
    try {
      String audioPath = isCorrect ? "assets/audio/right.ogg" : "assets/audio/wrong.ogg";
      await sfxPlayer.setAsset(audioPath);
      await sfxPlayer.play();
    } catch (e) {
      debugPrint("SFX Error: $e");
    }
  }

  @override
  void dispose() {
    bgPlayer.dispose();
    sfxPlayer.dispose(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = questions[current];
    double progress = (current + 1) / questions.length;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Background Image (Same as Sorting Game)
          Positioned.fill(
            child: Image.asset("assets/image/bg1.jpg",
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Container(color: primaryGreen)),
          ),
          Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.5))), // Darker overlay for readability

          // 2. Main Content
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                _buildProgressBar(progress),
                const SizedBox(height: 15),
                _buildQuestionCounter(),
                const SizedBox(height: 20),

                // Question Area
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // The Question Card
                        Container(
                          padding: const EdgeInsets.all(25),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8))
                            ],
                            border: Border.all(color: accentGold, width: 3),
                          ),
                          child: Text(
                            tr(q["question"] as String),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF2D3436),
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),

                        // The Choices
                        ...List.generate(q["choices"].length, (index) {
                          bool isCorrect = q["answer"] == index;
                          bool isSelected = index == selectedIndex;

                          Color btnColor = Colors.white;
                          Color borderColor = Colors.grey[300]!;
                          Color textColor = const Color(0xFF4E342E);
                          Widget? trailingIcon;

                          if (answered) {
                            if (isCorrect) {
                              btnColor = safeGreen;
                              borderColor = Colors.white;
                              textColor = Colors.white;
                              trailingIcon = const Icon(Icons.check_circle_rounded, color: Colors.white, size: 28);
                            } else if (isSelected) {
                              btnColor = dangerRed;
                              borderColor = Colors.white;
                              textColor = Colors.white;
                              trailingIcon = const Icon(Icons.cancel_rounded, color: Colors.white, size: 28);
                            }
                          } else if (isSelected) {
                            btnColor = Colors.grey[200]!;
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: GestureDetector(
                              onTap: answered ? null : () => _handleAnswer(index, isCorrect),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                                decoration: BoxDecoration(
                                  color: btnColor,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: borderColor, width: 3),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 5),
                                    )
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 35,
                                      height: 35,
                                      decoration: BoxDecoration(
                                        color: answered && (isCorrect || isSelected) ? Colors.white24 : lightGreen.withOpacity(0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          String.fromCharCode(65 + index), // A, B, C, D
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: answered && (isCorrect || isSelected) ? Colors.white : lightGreen,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: Text(
                                        tr(q["choices"][index] as String),
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                      ),
                                    ),
                                    if (trailingIcon != null) trailingIcon,
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleAnswer(int index, bool isCorrect) {
    playSFX(isCorrect);

    setState(() {
      selectedIndex = index;
      answered = true;
      if (isCorrect) {
        score += 10;
      } else {
        hearts--;
      }
    });

    Future.delayed(const Duration(milliseconds: 1500), () {
      nextQuestion();
    });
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

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      pageBuilder: (context, anim1, anim2) {
        final themeColor = failed ? dangerRed : safeGreen;
        
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(25), // Binawasan ng onti para kasya sa maliit na screen
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: themeColor, width: 6),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: themeColor.withOpacity(0.2), shape: BoxShape.circle),
                    child: Icon(failed ? Icons.sentiment_dissatisfied_rounded : Icons.star_rounded,
                        size: 80, color: themeColor),
                  ),
                  const SizedBox(height: 20),
                  Text(failed ? tr('quiz_failed') : tr('quiz_cleared'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: themeColor, letterSpacing: 1.2)),
                  const SizedBox(height: 15),
                  Text(tr('total_score'), style: const TextStyle(letterSpacing: 2.0, color: Color(0xFF4E342E), fontWeight: FontWeight.bold)),
                  Text("$score",
                      style: const TextStyle(fontSize: 60, fontWeight: FontWeight.w900, color: Color(0xFF4E342E))),
                  const SizedBox(height: 30),
                  
                  // ✅ FIX OVERFLOW SA DIALOG: Gumamit ng Expanded at FittedBox
                  Row(
                    children: [
                      if (failed) ...[
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey[600],
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                            onPressed: () {
                              Navigator.of(context).pop(); 
                              Navigator.of(context).pop(); 
                            },
                            icon: const Icon(Icons.exit_to_app_rounded, color: Colors.white, size: 20),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(tr('exit'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: themeColor,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                          onPressed: () {
                            Navigator.of(context).pop(); // Close dialog
                            if (failed) {
                              setState(() {
                                current = 0;
                                score = 0;
                                hearts = 3;
                                selectedIndex = null;
                                answered = false;
                                questions = buildRandomQuestionSet(
                                  quizDB[widget.moduleId]![widget.difficulty]!,
                                  limit: questionLimit,
                                );
                                shuffleQuestions();
                              });
                              // 🎵 Mag-play ulit kung naka-on ang music
                              if (isMusicPlaying) {
                                playBG();
                              }
                            } else {
                              widget.onQuizComplete(passed: true, score: score);
                              Navigator.of(context).pop();
                            }
                          },
                          icon: Icon(failed ? Icons.refresh_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 20),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(failed ? tr('retry') : tr('continue'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- UI Helpers ---
  Widget _buildTopBar() {
    return Padding(
      // ✅ Binawasan ang outer padding para makahinga ang elements sa maliit na screen
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Row para sa Back at Music Buttons
          Row(
            mainAxisSize: MainAxisSize.min, // ✅ Iwas overflow
            children: [
              _buildCircleButton(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
              const SizedBox(width: 6), // Binawasan ng onti ang spacing
              _buildCircleButton(
                isMusicPlaying ? Icons.music_note_rounded : Icons.music_off_rounded, 
                toggleMusic,
              ),
            ],
          ),
          const SizedBox(width: 6),
          
          // ✅ FIX OVERFLOW: Binalot sa Flexible at FittedBox ang Score!
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _buildGlassStat("SCORE: $score", accentGold),
            ),
          ),
          
          const SizedBox(width: 6),
          _buildHeartRow(),
        ],
      ),
    );
  }

  Widget _buildProgressBar(double val) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white24, width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LinearProgressIndicator(
              value: val,
              minHeight: 14,
              backgroundColor: Colors.black45,
              color: accentGold),
        ),
      ),
    );
  }

  Widget _buildCircleButton(IconData icon, VoidCallback tap) {
    return GestureDetector(
      onTap: tap,
      child: Container(
        // ✅ Binawasan ang padding at icon size para makatipid sa space
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: Colors.black45, 
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white30, width: 2)),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildGlassStat(String text, Color color) {
    return Container(
      // ✅ Binawasan ang horizontal padding
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: color.withOpacity(0.5), width: 2),
      ),
      child: Text(text,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1.5)),
    );
  }

  Widget _buildHeartRow() {
    return Container(
      // ✅ Binawasan ang padding para makatipid sa space
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
          color: Colors.black45, 
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white30, width: 2)),
      child: Row(
        mainAxisSize: MainAxisSize.min, // ✅ Iwas overflow
        children: List.generate(
            3,
            (i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Icon(
                    i < hearts ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: dangerRed,
                    size: 20, // ✅ Pinaliit from 24 to 20
                  ),
                )),
      ),
    );
  }

  Widget _buildQuestionCounter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
          color: accentGold.withOpacity(0.9),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black26, offset: const Offset(0, 3), blurRadius: 5)]),
      child: Text(
        "QUESTION ${current + 1} OF ${questions.length}",
        style: const TextStyle(
            color: Color(0xFF4E342E), fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1.2),
      ),
    );
  }
}