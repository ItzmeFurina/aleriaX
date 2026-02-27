import 'package:flutter/material.dart';

// Instructions dialog extracted to a separate file to keep screens clean.
// Usage: import this file and call `showInstructionsDialog(context)` or
// include `InstructionsDialog()` as the dialog widget.

const Color _denrDarkGreen = Color(0xFF1B5E20);
const Color _denrPrimaryGreen = Color(0xFF2E7D32);

class InstructionsDialog extends StatelessWidget {
  const InstructionsDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24), 
      ),
      backgroundColor: Colors.white,
      elevation: 8,
      // FIX HERE: Binalot natin yung Padding at Column sa SingleChildScrollView
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0), 
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. IMAGE SA TAAS
              Image.asset(
                'assets/birds/learn_bird.png', 
                height: 120,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.menu_book_rounded, size: 80, color: _denrPrimaryGreen),
              ),
              const SizedBox(height: 20),

              // 2. TITLE
              const Text(
                'How to use the AleriaX',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22, 
                  fontWeight: FontWeight.w900, 
                  color: _denrDarkGreen,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 20),

              // 3. INSTRUCTIONS
              _buildInstructionRow(Icons.touch_app, 'Tap a module card to open its lessons.'),
              _buildInstructionRow(Icons.lock_open, 'Complete lessons to unlock the next module and earn points.'),
              _buildInstructionRow(Icons.trending_up, 'Watch your progress and streak at the top of the screen.'),
              _buildInstructionRow(Icons.card_giftcard, 'Claim the daily bonus to maintain your streak and earn rewards.'),
              
              const SizedBox(height: 16),
              
              // TIP BOX
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _denrPrimaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: _denrDarkGreen, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tip: Follow modules in order to unlock more content.',
                        style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: _denrDarkGreen),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // 4. PILL-SHAPED BUTTON
              SizedBox(
                width: double.infinity,
                height: 56, 
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _denrDarkGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30), 
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'GOT IT',
                    style: TextStyle(
                      fontSize: 16, 
                      fontWeight: FontWeight.w900, 
                      letterSpacing: 1
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget para sa instruction rows
  Widget _buildInstructionRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _denrPrimaryGreen, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14, 
                height: 1.4, 
                color: Colors.black87
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showInstructionsDialog(BuildContext context) async {
  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) => const InstructionsDialog(),
  );
}