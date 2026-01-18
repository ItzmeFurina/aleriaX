import 'package:flutter/material.dart';
import 'dart:math';
import 'quizresult.dart';
import 'quizdb.dart';

// Just Audio imports
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';

class QuizQuestionScreen extends StatefulWidget {
  final String title;
  final String difficulty;

  const QuizQuestionScreen({super.key, 
    required this.title,
    required this.difficulty,
  });

  @override
  _QuizQuestionScreenState createState() => _QuizQuestionScreenState();
}

class _QuizQuestionScreenState extends State<QuizQuestionScreen> {
  final bgPlayer = AudioPlayer();  // Persistent BG music
  final sfxPlayer = AudioPlayer(); // For SFX

  int current = 0;
  int score = 0;
  int hearts = 3;
  int? selectedIndex;
  bool answered = false;

  late List<Map<String, dynamic>> questions;

  @override
  void initState() {
    super.initState();
    _initAudioSession();
    loadQuestions();
    playBackgroundMusic();
  }

  // Configure audio session to allow SFX + BG music
  Future<void> _initAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  }

  void loadQuestions() {
    questions = List<Map<String, dynamic>>.from(
      quizDB[widget.title]![widget.difficulty]!,
    );

    questions.shuffle(Random());

    for (var q in questions) {
      List choices = q["choices"];
      String correctText = choices[q["answer"]];
      choices.shuffle(Random());
      q["answer"] = choices.indexOf(correctText);
    }
  }

  // Play background music looped
  Future<void> playBackgroundMusic() async {
    try {
      await bgPlayer.setAsset("assets/audio/bg1.ogg");
      await bgPlayer.setLoopMode(LoopMode.one);
      await bgPlayer.setVolume(0.5);
      await bgPlayer.play();
    } catch (e) {
      print("BG MUSIC ERROR: $e");
    }
  }

  // Play short sound effect without stopping BG music
  Future<void> playSfx(String fileName) async {
    try {
      final tempPlayer = AudioPlayer(); // temporary player for SFX
      await tempPlayer.setAsset("assets/audio/$fileName");
      tempPlayer.play();

      // Dispose temp player when finished
      tempPlayer.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          tempPlayer.dispose();
        }
      });
    } catch (e) {
      print("SFX ERROR: $e");
    }
  }

  @override
  void dispose() {
    bgPlayer.stop();
    bgPlayer.dispose();
    sfxPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = questions[current];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green[700],
        title: Text("${widget.difficulty} - ${widget.title}"),
        actions: [
          Row(children: [
            Icon(Icons.favorite, color: Colors.red),
            Text(" $hearts  ",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))
          ])
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Question ${current + 1} of ${questions.length}",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text(q["question"],
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500)),
            SizedBox(height: 20),
            ...List.generate(q["choices"].length, (index) {
              bool isCorrect = q["answer"] == index;
              Color? color;
              if (answered) {
                if (index == selectedIndex) {
                  color = isCorrect ? Colors.green : Colors.red;
                }
              }

              return GestureDetector(
                onTap: answered
                    ? null
                    : () {
                        setState(() {
                          selectedIndex = index;
                          answered = true;

                          if (isCorrect) {
                            score++;
                            playSfx('right.ogg');
                          } else {
                            hearts--;
                            playSfx('wrong.ogg');
                          }
                        });

                        Future.delayed(Duration(seconds: 1), () {
                          nextQuestion(context);
                        });
                      },
                child: Container(
                  margin: EdgeInsets.only(bottom: 12),
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: color ?? Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
                  ),
                  child: Text(q["choices"][index],
                      style: TextStyle(fontSize: 16)),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void nextQuestion(BuildContext context) {
    if (hearts == 0 || current >= questions.length - 1) {
      bgPlayer.stop();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => QuizResultScreen(
            score: score,
            total: questions.length,
            title: widget.title,
            difficulty: widget.difficulty,
          ),
        ),
      );
      return;
    }

    setState(() {
      current++;
      selectedIndex = null;
      answered = false;
    });
  }
}
