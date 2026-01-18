import 'package:flutter/material.dart';
import 'quizquestion.dart';
import '../components/header.dart';

class QuizTopicsScreen extends StatelessWidget {
  final List<Map<String, dynamic>> quizzes = [
    {"title": "Biodiversity Basics", "easy": 10, "medium": 10, "hard": 10},
    {"title": "Bird Identification", "easy": 10, "medium": 10, "hard": 10},
    {"title": "Conservation", "easy": 10, "medium": 10, "hard": 10},
  ];

   QuizTopicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4F5F7),
      appBar:  PreferredSize(
        preferredSize: Size.fromHeight(105.0),
        child: Header(
          title: "Test Your Knowledge",
          subtitle: "You Can Do it",
           logo: Image.asset(
      'assets/cockatoo.png', // your logo path here
      height: 40, // adjust size as needed
    ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          sectionTitle("Easy", Colors.green[800]),
          ...quizzes.map((quiz) => quizCard(context, quiz, "Easy")),

          SizedBox(height: 24),
          sectionTitle("Medium", Colors.orange[800]),
          ...quizzes.map((quiz) => quizCard(context, quiz, "Medium")),

          SizedBox(height: 24),
          sectionTitle("Hard", Colors.red[800]),
          ...quizzes.map((quiz) => quizCard(context, quiz, "Hard")),
        ],
      ),
    );
  }

  Widget sectionTitle(String title, Color? color) {
    return Text(
      title,
      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
    );
  }

  Widget quizCard(
    BuildContext context,
    Map<String, dynamic> quiz,
    String difficulty,
  ) {
    int questionCount = quiz[difficulty.toLowerCase()];

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            quiz["title"],
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 6),
          Text(
            "$questionCount questions",
            style: TextStyle(color: Colors.grey[600]),
          ),
          SizedBox(height: 12),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[700],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => QuizQuestionScreen(
                    title: quiz["title"],
                    difficulty: difficulty,
                  ),
                ),
              );
            },
            child: Text(
              "Start $difficulty Quiz",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
