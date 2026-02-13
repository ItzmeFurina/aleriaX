import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

class DailyBonusSection extends StatelessWidget {
  final int streak;
  final bool canClaim;
  final int currentPoints;
  final VoidCallback onClaim;

  const DailyBonusSection({
    super.key,
    required this.streak,
    required this.canClaim,
    required this.currentPoints,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            // Ginamit ang simple fixed values para iwas error sa rendering
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20.0,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Title and Claim Button
          Row(
            children: [
              _buildHeaderIcon(),
              const SizedBox(width: 12),
              Expanded(child: _buildHeaderText()),
              if (canClaim) _buildClaimButton(),
            ],
          ),
          const SizedBox(height: 25),
          
          // Day Bubbles Row: Scrollable para iwas bottom/side overflow
          SizedBox(
            height: 110, // Fixed height container para sa bubbles
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: List.generate(7, (index) {
                  int dayNum = index + 1;
                  bool isClaimed = dayNum <= streak;
                  bool isCurrent = dayNum == (streak + 1) && canClaim;
                  return _buildDayItem(dayNum, isClaimed, isCurrent);
                }),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildHeaderIcon() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Icon(
        LucideIcons.flame,
        color: canClaim ? Colors.orange : const Color(0xFF10B981),
        size: 22,
      ),
    );
  }

  Widget _buildHeaderText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Daily Bonus",
          style: TextStyle(
            color: Color(0xFF064E3B),
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        Text(
          canClaim ? "Ready to harvest!" : "See you tomorrow",
          style: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildClaimButton() {
    return GestureDetector(
      onTap: onClaim,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF10B981), Color(0xFF059669)],
          ),
          borderRadius: BorderRadius.circular(14),
          // Inalis ang complex shadow calculation para iwas BlurRadius error
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10B981).withValues(alpha: 0.3),
              blurRadius: 8.0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "CLAIM",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 11,
                letterSpacing: 1,
              ),
            ),
            SizedBox(width: 4),
            Icon(LucideIcons.sparkles, color: Colors.white, size: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildDayItem(int day, bool isClaimed, bool isCurrent) {
    return Container(
      margin: const EdgeInsets.only(right: 14),
      child: Column(
        children: [
          Text(
            "Day $day",
            style: TextStyle(
              fontSize: 10,
              fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
              color: isCurrent ? const Color(0xFF10B981) : Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 8),
          
          // Bubble Icon
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isClaimed
                  ? const Color(0xFF10B981)
                  : (isCurrent ? Colors.orange.withValues(alpha: 0.12) : const Color(0xFFF8FAFC)),
              border: Border.all(
                color: isCurrent 
                    ? Colors.orange 
                    : (isClaimed ? const Color(0xFF10B981) : Colors.grey.shade200),
                width: isCurrent ? 2 : 1,
              ),
            ),
            child: Icon(
              isClaimed ? LucideIcons.check : (isCurrent ? LucideIcons.flame : LucideIcons.lock),
              color: isClaimed 
                  ? Colors.white 
                  : (isCurrent ? Colors.orange : Colors.grey.shade300),
              size: 20,
            ),
          ),
          const SizedBox(height: 8),
          
          // Points Label
          Text(
            "+${day * 5}",
            style: TextStyle(
              color: isCurrent ? Colors.orange : (isClaimed ? const Color(0xFF064E3B) : Colors.grey.shade400),
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}