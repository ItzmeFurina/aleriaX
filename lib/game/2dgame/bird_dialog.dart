import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class BirdDialog extends StatefulWidget {
  final String imagePath;
  final List<String> acceptedAnswers;
  final String trivia;
  final VoidCallback onCorrect;
  final VoidCallback onWrong;
  final String birdName;

  const BirdDialog({
    super.key,
    required this.imagePath,
    required this.acceptedAnswers,
    required this.trivia,
    required this.onCorrect,
    required this.onWrong,
    required this.birdName,
  });

  @override
  State<BirdDialog> createState() => _BirdDialogState();
}

class _BirdDialogState extends State<BirdDialog> {
  late TextEditingController _answerController;

  @override
  void initState() {
    super.initState();
    _answerController = TextEditingController();
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  void _checkAnswer() {
    final userAnswer = _answerController.text.trim().toLowerCase();
    final isCorrect = widget.acceptedAnswers.any((answer) => answer.toLowerCase() == userAnswer);

    Navigator.pop(context);

    if (isCorrect) {
      widget.onCorrect();
      _showTriviaDialog();
    } else {
      widget.onWrong();
    }
  }

  void _showTriviaDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          tr('bird_correct_title'),
          style: const TextStyle(color: Color(0xFF388E3C), fontWeight: FontWeight.bold),
        ),
        content: Text(
          tr(widget.trivia),
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
            },
            child: Text(tr('awesome')),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 🔥 Kukunin natin ang height ng keyboard para i-push pataas ang dialog
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Dialog(
      backgroundColor: Colors.transparent, // Gagawin nating transparent ang base dialog
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Padding(
        // 🔥 Ito ang magpu-push sa dialog pataas kapag lumabas ang keyboard
        padding: EdgeInsets.only(bottom: bottomInset),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tr('identify_bird_title'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  
                  // 🔥 Pinaliit natin lalo ang image para tipid sa space kapag naka-landscape
                  Image.asset(
                    widget.imagePath,
                    height: 60, 
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 60,
                        width: 60,
                        color: Colors.grey[300],
                        child: const Center(child: Icon(Icons.image_not_supported)),
                      );
                    },
                  ),
                  const SizedBox(height: 15),
                  
                  TextField(
                    controller: _answerController,
                    decoration: InputDecoration(
                      isDense: true, // Ginawang manipis
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      hintText: tr('bird_hint'),
                      filled: true,
                      fillColor: Colors.grey.shade200,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                        child: Text(tr('cancel'), style: const TextStyle(color: Colors.white)),
                      ),
                      ElevatedButton(
                        onPressed: _checkAnswer,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF388E3C)),
                        child: Text(tr('submit'), style: const TextStyle(color: Colors.white)),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}