import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class UnlockSuccessDialog extends StatelessWidget {
  final int completedId;
  final int unlockedId;

  const UnlockSuccessDialog({
    super.key,
    required this.completedId,
    required this.unlockedId,
  });

  // Dito natin ilalagay ang dynamic messages
  String _getHeaderText() {
    switch (completedId) {
      case 1: return "Nice Job!";
      case 2: return "Great Job!";
      case 3: return "Wow, Amazing!";
      default: return "Awesome!";
    }
  }

  String _getSubMessage() {
    switch (completedId) {
      case 1:
        return "You've completed the first module. You're getting more knowledgeable already!";
      case 2:
        return "I didn't expect you to be this fast! You're becoming a real bird expert!";
      case 3:
        return "Look at you go! You've mastered the basics. I'm so proud of your progress!";
      default:
        return "You're on fire! Keep up the fantastic work, Explorer!";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 180,
              width: 180,
              child: Lottie.asset(
                'assets/animation/birdieCongrats.json',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => 
                    const Icon(Icons.star, size: 100, color: Colors.orange),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _getHeaderText(), // TATAWAGIN ANG DYNAMIC HEADER
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              _getSubMessage(), // TATAWAGIN ANG DYNAMIC MESSAGE
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "Module $unlockedId is now Unlocked! 🔓",
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "CONTINUE THE JOURNEY",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}