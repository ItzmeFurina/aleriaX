import 'package:flutter/material.dart';

/// Dialog for litter trivia challenge
/// Shows a question about environmental facts with multiple choice answers
class LitterDialog extends StatelessWidget {
  /// The trivia question to display
  final String question;

  /// List of answer choices
  final List<String> choices;

  /// Index of the correct answer in the choices list
  final int correctAnswerIndex;

  /// Callback when the player answers correctly
  final VoidCallback onCorrect;

  /// Callback when the player answers incorrectly
  final VoidCallback onWrong;

  const LitterDialog({super.key, 
    required this.question,
    required this.choices,
    required this.correctAnswerIndex,
    required this.onCorrect,
    required this.onWrong,
  });

  void _handleChoice(int choiceIndex) {
    if (choiceIndex == correctAnswerIndex) {
      onCorrect();
    } else {
      onWrong();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        "♻️ Clean-Up Quiz",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.brown,
        ),
      ),
      content: Text(
        question,
        style: const TextStyle(fontSize: 16),
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actions: [
        for (int i = 0; i < choices.length; i++)
          ElevatedButton(
            onPressed: () {
              _handleChoice(i);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  i == correctAnswerIndex
                      ? const Color(0xFF388E3C)
                      : Colors.redAccent,
            ),
            child: Text(
              choices[i],
              style: const TextStyle(color: Colors.white),
            ),
          ),
      ],
    );
  }
}
