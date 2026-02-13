import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RewardService {
  static const Color denrPrimaryGreen = Color(0xFF2E7D32);

  // 1. IPAPAKITA ANG FLOATING XP SA HARAP NG LAHAT
  static void showFloatingXP(BuildContext context, int reward) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).size.height * 0.15,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 500),
            tween: Tween(begin: 0.0, end: 1.0),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, (1 - value) * -20),
                  child: child,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: BoxDecoration(
                color: denrPrimaryGreen,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bolt, color: Colors.amber, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    "+$reward XP CLAIMED!",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 2), () {
      if (overlayEntry.mounted) overlayEntry.remove();
    });
  }

  // 2. GLOBAL CLAIM LOGIC (DATABASE + UI ANIMATION)
  static Future<void> claimAchievement({
    required BuildContext context,
    required String id,
    required int reward,
    VoidCallback? onSuccess,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      await userRef.update({
        'points': FieldValue.increment(reward),
        'claimedAchievements': FieldValue.arrayUnion([id]),
      });

      if (context.mounted) {
        showFloatingXP(context, reward); // Lalabas sa harap ng modal
        if (onSuccess != null) onSuccess();
      }
    } catch (e) {
      debugPrint("Reward Service Error: $e");
    }
  }
}