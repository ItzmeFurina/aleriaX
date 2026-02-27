import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'progress.dart';

class ModernHeader extends StatelessWidget {
  final String name;
  final int pts;
  final int streak;
  final double prog;

  const ModernHeader({
    super.key,
    required this.name,
    required this.pts,
    required this.streak,
    required this.prog,
  });

  // DENR Nature Palette
  static const Color denrDarkGreen = Color(0xFF064E3B);
  static const Color denrPrimaryGreen = Color(0xFF065F46);

  // Greeting Logic based on time
  String _getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) return 'MAGANDANG UMAGA';
    if (hour < 18) return 'MAGANDANG HAPON';
    return 'MAGANDANG GABI';
  }

  // Random Nature Taglines
  String _getRandomTagline() {
    final phrases = [
      "Let's protect our mountains!",
      "Nature is calling, Explorer.",
      "Small steps, big impact.",
      "Keep the trail green!",
      "Adventure awaits in the wild."
    ];
    return phrases[Random().nextInt(phrases.length)];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [denrDarkGreen, denrPrimaryGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(45),
          bottomRight: Radius.circular(45),
        ),
        boxShadow: [
          BoxShadow(
            color: denrDarkGreen.withValues(alpha: 0.25),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // --- TOP ROW: GREETING & STATS ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: FadeInLeft(
                      duration: const Duration(milliseconds: 600),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                _getGreeting(),
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(LucideIcons.sparkles, color: Colors.amber, size: 12),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _getRandomTagline(),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildGlassStats(),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 35),

              // --- PROGRESS SECTION (DASHBOARD STYLE) ---
              FadeInUp(
                duration: const Duration(milliseconds: 700),
                delay: const Duration(milliseconds: 200),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(LucideIcons.mapPin, color: Colors.orangeAccent.withValues(alpha: 0.8), size: 14),
                              const SizedBox(width: 8),
                              const Text(
                                "CURRENT EXPEDITION",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            "${(prog * 100).toInt()}%",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      // Iyong hiwalay na ProgressCard
                      ProgressCard(progress: prog),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Modern Glassmorphism Stats Capsule
  Widget _buildGlassStats() {
    return FadeInRight(
      duration: const Duration(milliseconds: 600),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _statItem(LucideIcons.flame, streak.toString(), Colors.orangeAccent),
            const SizedBox(width: 12),
            Container(width: 1, height: 15, color: Colors.white12), // Subtle Divider
            const SizedBox(width: 12),
            _statItem(LucideIcons.sparkles, pts.toString(), Colors.amber),
          ],
        ),
      ),
    );
  }

  Widget _statItem(IconData icon, String val, Color col) {
    return Row(
      children: [
        Icon(icon, color: col, size: 16),
        const SizedBox(width: 6),
        Text(
          val,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}