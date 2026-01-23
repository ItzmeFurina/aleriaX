import 'package:flutter/material.dart';

class QuizResultScreen extends StatelessWidget {
  final int score;
  final int total;
  final int moduleId;
  final bool failedByHearts;

  const QuizResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.moduleId,
    required this.failedByHearts,
  });

  @override
  Widget build(BuildContext context) {
    bool passed = !failedByHearts;

    return Scaffold(
      appBar: AppBar(title: const Text("Quiz Result")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Score: $score / $total",
                style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 20),
            Text(
              passed ? "🎉 PASSED" : "❌ FAILED",
              style: TextStyle(
                fontSize: 22,
                color: passed ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Back"),
            )
          ],
        ),
      ),
    );
  }
}
