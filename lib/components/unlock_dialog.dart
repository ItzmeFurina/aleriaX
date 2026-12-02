import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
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
  String _getHeaderTextKey() {
    switch (completedId) {
      case 1:
        return 'unlock_header_1';
      case 2:
        return 'unlock_header_2';
      case 3:
        return 'unlock_header_3';
      case 4:
        return 'unlock_header_4';
      default:
        return 'unlock_header_default';
    }
  }

  String _getSubMessageKey() {
    switch (completedId) {
      case 1:
        return 'unlock_submessage_1';
      case 2:
        return 'unlock_submessage_2';
      case 3:
        return 'unlock_submessage_3';
      case 4:
        return 'unlock_submessage_4';
      default:
        return 'unlock_submessage_default';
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
              tr(_getHeaderTextKey()), // TATAWAGIN ANG DYNAMIC HEADER
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              tr(_getSubMessageKey()), // TATAWAGIN ANG DYNAMIC MESSAGE
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            if (completedId < 4)
              Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    tr('module_unlocked', namedArgs: {'id': unlockedId.toString()}),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  tr('continue_journey'),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}