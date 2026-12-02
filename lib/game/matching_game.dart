import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'gamedata.dart';

class MatchingCategoryGameScreen extends StatefulWidget {
  final int moduleId;
  final bool isGuest;
  final Function({required bool passed, required int score}) onGameComplete;

  const MatchingCategoryGameScreen({
    super.key,
    required this.moduleId,
    required this.isGuest,
    required this.onGameComplete,
  });

  @override
  State<MatchingCategoryGameScreen> createState() => _MatchingCategoryGameScreenState();
}

class _MatchItem {
  final String id;
  final String term;
  final String description;
  bool matched;

  _MatchItem({
    required this.id,
    required this.term,
    required this.description,
    this.matched = false,
  });
}

class _MatchingCategoryGameScreenState extends State<MatchingCategoryGameScreen> {
  final bgPlayer = AudioPlayer();
  final sfxPlayer = AudioPlayer();

  final Color primaryGreen = const Color(0xFF1B5E20);
  final Color accentGold = const Color(0xFFF9A825);
  final Color cardGreen = const Color(0xFFE8F5E9);
  final Color dangerRed = const Color(0xFFD32F2F);
  final Color successGreen = const Color(0xFF2E7D32);
  final Color lightCard = const Color(0xFFF8F5EC);

  late List<_MatchItem> items;
  late List<_MatchItem> shuffledDescriptions;
  int score = 0;
  int hearts = 3;
  int matchedCount = 0;
  bool isMusicPlaying = true;
  String? activeDraggedId;

  @override
  void initState() {
    super.initState();
    _loadItems();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _showGameInstructions();
      }
    });
  }

  @override
  void dispose() {
    bgPlayer.stop();
    bgPlayer.dispose();
    sfxPlayer.dispose();
    super.dispose();
  }

  Future<void> _playBackgroundMusic() async {
    try {
      await bgPlayer.setAsset('assets/audio/bg1.ogg');
      await bgPlayer.setLoopMode(LoopMode.one);
      if (isMusicPlaying) {
        await bgPlayer.play();
      }
    } catch (e) {
      debugPrint('Audio Error: $e');
    }
  }

  Future<void> _playSfx(bool isCorrect) async {
    try {
      final audioPath = isCorrect ? 'assets/audio/right.ogg' : 'assets/audio/wrong.ogg';
      await sfxPlayer.setAsset(audioPath);
      await sfxPlayer.play();
    } catch (e) {
      debugPrint('SFX Error: $e');
    }
  }

  void _loadItems() {
    final source = matchingGameDB[widget.moduleId] ?? [];
    items = source
        .map((entry) => _MatchItem(
              id: entry['id'] as String,
              term: entry['term'] as String,
              description: entry['description'] as String,
            ))
        .toList();
    items.shuffle(Random());
    
    // Create a separate shuffled list for descriptions
    shuffledDescriptions = List.from(items);
    shuffledDescriptions.shuffle(Random());
  }

  void _handleDrop(_MatchItem target, String draggedId) {
    if (target.matched) return;

    final dragged = items.firstWhere((item) => item.id == draggedId);

    if (dragged.id == target.id) {
      _playSfx(true);

      setState(() {
        dragged.matched = true;
        target.matched = true;
        matchedCount++;
        score += 10;
        activeDraggedId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Correct match!'),
          backgroundColor: successGreen,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        ),
      );

      if (matchedCount == items.length) {
        Future.delayed(const Duration(milliseconds: 600), () {
          if (!mounted) return;
          _showGameWonScreen();
        });
      }
    } else {
      _playSfx(false);

      setState(() {
        hearts = (hearts - 1).clamp(0, 3);
        activeDraggedId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(hearts > 0 ? 'Try again!' : 'Game over!'),
          backgroundColor: dangerRed,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        ),
      );

      if (hearts <= 0) {
        Future.delayed(const Duration(milliseconds: 600), () {
          if (!mounted) return;
          _showGameOverScreen();
        });
      }
    }
  }

  void _showGameOverScreen() {
    // Stop background music when the player fails.
    if (isMusicPlaying) {
      bgPlayer.stop();
    }

    final themeColor = dangerRed;

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: themeColor, width: 6),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: themeColor.withOpacity(0.2), shape: BoxShape.circle),
                    child: Icon(
                      Icons.sentiment_very_dissatisfied_rounded,
                      size: 80,
                      color: themeColor,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'MATCHING FAILED',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: themeColor,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'TOTAL SCORE',
                    style: const TextStyle(
                      letterSpacing: 2.0,
                      color: Color(0xFF4E342E),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$score',
                    style: const TextStyle(
                      fontSize: 60,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF4E342E),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[600],
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.exit_to_app_rounded, color: Colors.white, size: 20),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('EXIT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeColor,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                            setState(() {
                              hearts = 3;
                              score = 0;
                              matchedCount = 0;
                            });
                            _loadItems();
                            if (isMusicPlaying) {
                              bgPlayer.play();
                            }
                          },
                          icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 20),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('RETRY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showGameWonScreen() {
    final themeColor = successGreen;

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F4EA),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: themeColor, width: 6),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: themeColor.withOpacity(0.2), shape: BoxShape.circle),
                    child: Icon(
                      Icons.emoji_events_rounded,
                      size: 80,
                      color: themeColor,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'MATCHING PASSED',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: themeColor,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'TOTAL SCORE',
                    style: const TextStyle(
                      letterSpacing: 2.0,
                      color: Color(0xFF4E342E),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$score',
                    style: const TextStyle(
                      fontSize: 60,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF4E342E),
                    ),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onGameComplete(passed: true, score: score);
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('CONTINUE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showRetryDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Try Again'),
          content: const Text('You used all your hearts. Do you want to retry this game?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                widget.onGameComplete(passed: false, score: score);
                Navigator.pop(context);
              },
              child: const Text('Exit'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  hearts = 3;
                  score = 0;
                  matchedCount = 0;
                });
                _loadItems();
              },
              style: ElevatedButton.styleFrom(backgroundColor: primaryGreen),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleMusic() {
    setState(() {
      isMusicPlaying = !isMusicPlaying;
      if (isMusicPlaying) {
        bgPlayer.play();
      } else {
        bgPlayer.pause();
      }
    });
  }

  void _showGameInstructions() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 24, offset: const Offset(0, 12)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'How to Play',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: primaryGreen,
                  ),
                ),
                const SizedBox(height: 18),
                _instructionRow('📝', 'Select the correct terms from the left side.'),
                const SizedBox(height: 14),
                _instructionRow('🔗', 'Match each term to the correct description.'),
                const SizedBox(height: 14),
                _instructionRow('❤️', 'A wrong match costs 1 heart.'),
                const SizedBox(height: 14),
                _instructionRow('🏆', 'Finish all pairs to complete the game.'),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _playBackgroundMusic();
                    },
                    icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                    label: const Text(
                      'Start Game',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _instructionRow(String icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF444444), height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _instructionStep(String step, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: primaryGreen,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              step,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final unmatchedItems = items.where((item) => !item.matched).toList();

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/image/bg1.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(color: primaryGreen),
            ),
          ),
          Positioned.fill(child: Container(color: Colors.black.withOpacity(0.45))),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTopBar(),
                  const SizedBox(height: 20),
                  _buildProgressBar(),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildTermColumn(unmatchedItems)),
                        const SizedBox(width: 10),
                        Expanded(child: _buildDescriptionColumn()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: Row(
        children: [
          _buildCircleButton(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
          const SizedBox(width: 8),
          _buildCircleButton(isMusicPlaying ? Icons.music_note_rounded : Icons.music_off_rounded, _toggleMusic),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white30, width: 1.5),
            ),
            child: Text(
              'Score: $score',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 14,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildHeartRow(),
        ],
      ),
    );
  }

  Widget _buildHeartRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white30, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              index < hearts ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: dangerRed,
              size: 18,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      height: 12,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        color: Colors.black45,
        border: Border.all(color: Colors.white30, width: 1),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: items.isEmpty ? 0 : (matchedCount / items.length).clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            color: accentGold,
          ),
        ),
      ),
    );
  }

  Widget _buildCircleButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black45,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white30, width: 2),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildTermColumn(List<_MatchItem> unmatchedItems) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose a term',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: primaryGreen),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: unmatchedItems.map((item) {
                  final isSelected = activeDraggedId == item.id;
                  return Draggable<String>(
                    data: item.id,
                    feedback: Material(
                      color: Colors.transparent,
                      child: SizedBox(
                        width: 220,
                        child: _termCard(item, isDragging: true),
                      ),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.45,
                      child: _termCard(item, isDragging: true),
                    ),
                    onDragStarted: () {
                      setState(() {
                        activeDraggedId = item.id;
                      });
                    },
                    onDragCompleted: () {
                      setState(() {
                        activeDraggedId = null;
                      });
                    },
                    onDraggableCanceled: (_, __) {
                      setState(() {
                        activeDraggedId = null;
                      });
                    },
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          activeDraggedId = item.id;
                        });
                      },
                      child: Opacity(
                        opacity: isSelected ? 0.85 : 1.0,
                        child: Container(
                          decoration: BoxDecoration(
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.16),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: _termCard(item, isDragging: isSelected),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionColumn() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tap a description',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: primaryGreen),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: shuffledDescriptions.map((item) {
                  // Find the corresponding item in the original list to get the matched state
                  final originalItem = items.firstWhere((i) => i.id == item.id);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: DragTarget<String>(
                      builder: (context, candidateData, rejectedData) {
                        final isHovering = candidateData.isNotEmpty;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: originalItem.matched
                                ? const Color(0xFFE8F5E9)
                                : (isHovering ? const Color(0xFFFDE9C8) : lightCard),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: originalItem.matched
                                  ? successGreen
                                  : (isHovering ? accentGold : Colors.grey.shade300),
                              width: originalItem.matched ? 2 : (isHovering ? 2.0 : 1.2),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                originalItem.matched ? Icons.check_circle_rounded : Icons.description_outlined,
                                color: originalItem.matched ? successGreen : primaryGreen,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.description,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: originalItem.matched ? successGreen : const Color(0xFF3E3E3E),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      onWillAcceptWithDetails: (details) => !originalItem.matched,
                      onAcceptWithDetails: (details) {
                        _handleDrop(originalItem, details.data);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _termCard(_MatchItem item, {bool isDragging = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: isDragging ? const Color(0xFFFDE9C8) : cardGreen,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentGold.withOpacity(0.7), width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.drag_indicator_rounded, color: primaryGreen, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              item.term,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
