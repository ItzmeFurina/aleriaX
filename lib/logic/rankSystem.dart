import 'package:flutter/material.dart';

class RankSystem {
  // --- RANK NAMES & LOGIC (Updated Thresholds) ---
  static String calculateRank(int modulesDone) {
    if (modulesDone >= 8) return "Legendary Guardian"; // 🔥 Module 8
    if (modulesDone >= 5) return "Expert Explorer";    // 🔥 Module 5
    if (modulesDone >= 3) return "Silver Scout";       // 🔥 Module 3
    if (modulesDone >= 1) return "Bronze Novice";
    return "Eco Newbie";
  }

  // --- PROGRESS TRACKER (Para sa text sa Profile) ---
  static String getNextRankRequirement(int modulesDone) {
    if (modulesDone < 1) return "Complete 1 module for Bronze";
    if (modulesDone < 3) return "Complete ${3 - modulesDone} more for Silver";
    if (modulesDone < 5) return "Complete ${5 - modulesDone} more for Expert";
    if (modulesDone < 8) return "Complete ${8 - modulesDone} more for Legend";
    return "Maximum Rank Reached!";
  }

  // --- POPUP DIALOG KAPAG NAG-RANK UP ---
  static void showRankUpDialog(BuildContext context, String newRank) {
    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        backgroundColor: Colors.white,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.workspace_premium, 
              size: 100, 
              color: Color(0xFFF9A825), 
            ),
            const SizedBox(height: 20),
            
            const Text(
              "RANK UP!",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w900, 
                fontSize: 24, 
                letterSpacing: 1.5,
                color: Color(0xFF2E7D32), 
              ),
            ),
            
            const SizedBox(height: 12),
            
            const Text(
              "Your environmental expertise is growing! You've unlocked a new rank:",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            
            const SizedBox(height: 20),
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9A825).withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xFFF9A825), width: 2.5),
              ),
              child: Text(
                newRank.toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.w900, 
                  fontSize: 20, 
                  color: Color(0xFFF9A825)
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "AWESOME!",
                  style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}