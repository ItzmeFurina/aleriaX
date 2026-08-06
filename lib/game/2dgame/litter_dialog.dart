import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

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
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr('clean_up_quiz_title'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  tr(question),
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                  softWrap: true,
                ),
                const SizedBox(height: 16),
                ...List.generate(choices.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          _handleChoice(i);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              i == correctAnswerIndex
                                  ? const Color(0xFF388E3C)
                                  : Colors.redAccent,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          tr(choices[i]),
                          style: const TextStyle(color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
