import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:just_audio/just_audio.dart';
import 'gamedata.dart';

class SortingGameScreen extends StatefulWidget {
  final int moduleId;
  final bool isGuest;
  final Function({required bool passed, required int score}) onGameComplete;

  const SortingGameScreen({
    super.key,
    required this.moduleId,
    required this.isGuest,
    required this.onGameComplete,
  });

  @override
  State<SortingGameScreen> createState() => _SortingGameScreenState();
}

class _LetterTile {
  final String id;
  final String value;
  bool isUsed;

  _LetterTile({required this.id, required this.value, this.isUsed = false});
}

class _SortingGameScreenState extends State<SortingGameScreen> {
  final bgPlayer = AudioPlayer();
  final sfxPlayer = AudioPlayer();

  int current = 0;
  int score = 0;
  int hearts = 3;
  bool isMusicPlaying = false;
  bool _hasStarted = false;

  final Color primaryGreen = const Color(0xFF8EBB8C);
  final Color deepGreen = const Color(0xFF1F4F3A);
  final Color accentGold = const Color(0xFFE7D8A8);
  final Color lightCard = const Color(0xFFF1F0EA);
  final Color slotGreen = const Color(0xFFDBE5D3);
  final Color buttonGreen = const Color(0xFFE8EEDE);
  final Color dangerRed = const Color(0xFFD32F2F);

  late List<Map<String, String>> birds;
  late List<String> answerLetters;
  late List<_LetterTile?> answerSlots;
  late List<_LetterTile> letterTiles;

  @override
  void initState() {
    super.initState();
    _loadBirds();
    _startRound();
  }

  @override
  void dispose() {
    bgPlayer.stop();
    bgPlayer.dispose();
    sfxPlayer.dispose();
    super.dispose();
  }

  void _loadBirds() {
    final rawItems = birdIdentificationDB[widget.moduleId];
    birds = (rawItems != null && rawItems.isNotEmpty)
        ? List<Map<String, String>>.from(rawItems)
        : [
            {
              "name": "Philippine Eagle",
              "description":
                  "Known for its massive ivory-white casque and resonant 'tik-tik' calls, this is the official bird of Aurora province.",
              "image": "assets/birds/eagle.png",
              "answer": "PHILIPPINE EAGLE",
            },
          ];
    // Randomize order so each playthrough is different
    birds.shuffle();
  }

  void _startRound() {
    final bird = birds[current];
    final answer = bird['answer']!.toUpperCase();
    final letters = answer.replaceAll(RegExp(r'\s+'), '').split('');
    final fillerCount = max(0, 18 - letters.length);
    final filler = List<String>.generate(
      fillerCount,
      (index) => 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'[Random().nextInt(26)],
    );

    answerLetters = letters;
    answerSlots = List<_LetterTile?>.filled(answerLetters.length, null);
    letterTiles = [
      ...List.generate(
        answerLetters.length,
        (index) =>
            _LetterTile(id: 'answer-$index', value: answerLetters[index]),
      ),
      ...List.generate(
        filler.length,
        (index) => _LetterTile(id: 'filler-$index', value: filler[index]),
      ),
    ]..shuffle();
  }

  Future<void> playBG() async {
    try {
      await bgPlayer.setAsset("assets/audio/bg1.ogg");
      await bgPlayer.setLoopMode(LoopMode.one);
      await bgPlayer.setVolume(0.35);
      if (isMusicPlaying) {
        await bgPlayer.play();
      }
    } catch (e) {
      debugPrint('Audio Error: $e');
    }
  }

  void toggleMusic() {
    setState(() {
      isMusicPlaying = !isMusicPlaying;
      if (isMusicPlaying) {
        bgPlayer.play();
      } else {
        bgPlayer.pause();
      }
    });
  }

  Future<void> playSFX(bool isCorrect) async {
    try {
      final audioPath = isCorrect
          ? 'assets/audio/right.ogg'
          : 'assets/audio/wrong.ogg';
      await sfxPlayer.setAsset(audioPath);
      await sfxPlayer.play();
    } catch (e) {
      debugPrint('SFX Error: $e');
    }
  }

  Future<void> playActionSFX(String fileName) async {
    try {
      await sfxPlayer.setAsset('assets/audio/$fileName');
      await sfxPlayer.play();
    } catch (e) {
      debugPrint('Action SFX Error: $e');
    }
  }

  void _showGameInstructions() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AlertDialog(
          backgroundColor: const Color(0xFFFFF7ED),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          title: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE3D5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lightbulb_rounded,
                  color: Color(0xFFD32F2F),
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'How to Play',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2E4D35),
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _instructionRow(
                '📝',
                'Select the correct letters to form the hidden word.',
              ),
              const SizedBox(height: 12),
              _instructionRow(
                '🔤',
                'Arrange the letters in the correct order.',
              ),
              const SizedBox(height: 12),
              _instructionRow('❤️', 'An incorrect word costs 1 Heart.'),
              const SizedBox(height: 12),
              _instructionRow(
                '🏆',
                'Complete all the words to finish the challenge and earn your reward!',
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  setState(() {
                    _hasStarted = true;
                    isMusicPlaying = true;
                  });
                  await playBG();
                  Navigator.pop(ctx);
                },
                icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                label: const Text(
                  'Start Game',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1F4F3A),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _instructionRow(String icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF3C4A3E),
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStartOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black87,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'How to Play',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1F4F3A),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _instructionRow(
                    '📝',
                    'Select the correct letters to form the hidden word.',
                  ),
                  const SizedBox(height: 12),
                  _instructionRow(
                    '🔤',
                    'Arrange the letters in the right order in the slots.',
                  ),
                  const SizedBox(height: 12),
                  _instructionRow('❤️', 'An incorrect word costs 1 Heart.'),
                  const SizedBox(height: 12),
                  _instructionRow(
                    '🏆',
                    'Finish all words to complete the challenge.',
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        setState(() {
                          _hasStarted = true;
                          isMusicPlaying = true;
                        });
                        await playBG();
                      },
                      icon: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Start Game',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1F4F3A),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _isSolved() {
    for (int i = 0; i < answerSlots.length; i++) {
      final slotLetter = answerSlots[i];
      if (slotLetter == null || slotLetter.value != answerLetters[i]) {
        return false;
      }
    }
    return true;
  }

  void _handleLetterTap(_LetterTile tile) {
    if (tile.isUsed) return;

    final emptyIndex = answerSlots.indexOf(null);
    if (emptyIndex == -1) return;

    setState(() {
      tile.isUsed = true;
      answerSlots[emptyIndex] = tile;
    });

    playActionSFX('placing.ogg');

    // If all slots are filled, check the assembled word
    final isFull = !answerSlots.contains(null);
    if (isFull) {
      final assembled = answerSlots.map((s) => s?.value ?? '').join('');
      final correct = assembled == answerLetters.join('');
      if (correct) {
        _handleCorrectGuess();
      } else {
        _handleWrongGuessWord();
      }
    }
  }

  void _handleWrongGuessWord() {
    setState(() {
      hearts--;
    });

    playSFX(false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Wrong word! ${hearts > 0 ? 'Try again.' : 'Game over!'}',
          textAlign: TextAlign.center,
        ),
        backgroundColor: dangerRed,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 28),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );

    final placedTiles = List<_LetterTile?>.from(answerSlots);

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;

      // Clear slots and mark tiles as unused so player can try again
      setState(() {
        for (final t in placedTiles) {
          if (t != null) t.isUsed = false;
        }
        answerSlots = List<_LetterTile?>.filled(answerLetters.length, null);
      });
      if (hearts <= 0) {
        // Stop sounds when showing the failure dialog
        try {
          bgPlayer.pause();
          sfxPlayer.stop();
        } catch (e) {
          debugPrint('Error stopping audio: $e');
        }

        // Show retry/exit dialog similar to quiz mechanics
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => _ResultDialog(
            failed: true,
            score: score,
            onRetry: () {
              Navigator.of(ctx).pop(); // close dialog
              // Reset game state for retry
              setState(() {
                hearts = 3;
                score = 0;
                current = 0;
                birds.shuffle();
                _startRound();
              });

              // Restart background music if user had it on
              if (isMusicPlaying) {
                playBG();
              }
            },
            onExit: () {
              Navigator.of(ctx).pop(); // close dialog
              try {
                bgPlayer.stop();
                sfxPlayer.stop();
              } catch (e) {
                debugPrint('Error stopping audio on exit: $e');
              }
              widget.onGameComplete(passed: false, score: score);
              Navigator.pop(context); // exit game screen
            },
          ),
        );
      }
    });
  }

  void _handleSlotTap(int index) {
    final tile = answerSlots[index];
    if (tile == null) return;

    setState(() {
      tile.isUsed = false;
      answerSlots[index] = null;
    });

    playActionSFX('taking.ogg');
  }

  void _handleCorrectGuess() {
    score += 10;
    playSFX(true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Correct! You identified the bird!',
          textAlign: TextAlign.center,
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 28),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;

      if (current < birds.length - 1) {
        setState(() {
          current++;
          _startRound();
        });
        return;
      }

      widget.onGameComplete(passed: true, score: score);
      Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bird = birds[current];
    final displayWord = bird['answer']!.toUpperCase();

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/image/bg1.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('BG image load error: $error');
                return Container(color: primaryGreen);
              },
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.44)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),
                  _buildTopBar(),
                  const SizedBox(height: 6),
                  _buildProgressBar(),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            'WHO AM I?',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 1.1,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.28),
                                  offset: const Offset(0, 3),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: 260,
                            height: 200,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.6),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.26),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                bird['image'] ?? 'assets/birds/eagle.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  debugPrint(
                                    'Bird image load error (${bird['image']}): $error',
                                  );
                                  return Container(
                                    color: Colors.green[200],
                                    child: const Center(
                                      child: Icon(
                                        Icons.image_not_supported_rounded,
                                        size: 60,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.92),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Text(
                              bird['description'] != null &&
                                      (bird['description']!.startsWith(
                                            'desc_',
                                          ) ||
                                          bird['description']!.startsWith(
                                            'bird_',
                                          ))
                                  ? tr(bird['description']!)
                                  : bird['description'] ?? '',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2A3A35),
                                height: 1.3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildWordSlots(displayWord),
                          const SizedBox(height: 8),
                          _buildLetterTiles(),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!_hasStarted) _buildStartOverlay(),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _buildCircleButton(
                Icons.arrow_back_ios_new_rounded,
                () => Navigator.pop(context),
              ),
              const SizedBox(width: 8),
              _buildCircleButton(
                isMusicPlaying
                    ? Icons.music_note_rounded
                    : Icons.music_off_rounded,
                toggleMusic,
              ),
            ],
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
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
            ),
          ),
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
        children: List.generate(
          3,
          (index) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              index < hearts
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: dangerRed,
              size: 18,
            ),
          ),
        ),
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
        widthFactor: (current + 1) / birds.length,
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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black45,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white30, width: 2),
        ),
        child: Icon(icon, color: Colors.white, size: 21),
      ),
    );
  }

  Widget _buildWordSlots(String answer) {
    final normalized = answer.trim();
    if (normalized.isEmpty) return const SizedBox.shrink();

    final screenWidth = MediaQuery.of(context).size.width;
    final totalLetters = normalized.replaceAll(RegExp(r'\s+'), '').length;
    final slotSize = ((screenWidth - 88) / totalLetters.clamp(6, 11)).clamp(
      20.0,
      28.0,
    );
    final slotGap = slotSize < 24 ? 4.0 : 5.0;

    final words = normalized.split(RegExp(r'\s+'));
    final rows = <List<int>>[];
    int currentIndex = 0;

    for (final word in words) {
      final wordIndexes = List<int>.generate(
        word.length,
        (offset) => currentIndex + offset,
      );
      currentIndex += word.length;
      rows.add(wordIndexes);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFD9E4C9).withOpacity(0.18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.18), width: 1.2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: rows.map((rowIndexes) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: slotGap,
              runSpacing: slotGap,
              children: rowIndexes.asMap().entries.map((entry) {
                final slotLetter = answerSlots[entry.value];

                return GestureDetector(
                  onTap: () => _handleSlotTap(entry.value),
                  child: Container(
                    width: slotSize,
                    height: slotSize + 5,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: slotLetter == null
                          ? slotGreen.withOpacity(0.85)
                          : const Color(0xFFE6E1D0),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.42),
                        width: 1.1,
                      ),
                    ),
                    child: slotLetter == null
                        ? null
                        : Text(
                            slotLetter.value,
                            style: TextStyle(
                              color: const Color(0xFF2C3A35),
                              fontWeight: FontWeight.w900,
                              fontSize: screenWidth < 360 ? 14 : 16,
                            ),
                          ),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLetterTiles() {
    final screenWidth = MediaQuery.of(context).size.width;
    final tileSize = screenWidth < 360
        ? 30.0
        : screenWidth < 420
        ? 34.0
        : 36.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.35), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 7,
        runSpacing: 7,
        children: letterTiles.map((tile) {
          final isUsed = tile.isUsed;

          return GestureDetector(
            onTap: isUsed ? null : () => _handleLetterTap(tile),
            child: AnimatedOpacity(
              opacity: isUsed ? 0.28 : 1.0,
              duration: const Duration(milliseconds: 120),
              child: Container(
                width: tileSize,
                height: tileSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFF6F2E8), Color(0xFFE8E0C5)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.7),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  tile.value,
                  style: TextStyle(
                    color: const Color(0xFF24352E),
                    fontSize: screenWidth < 360 ? 14 : 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ResultDialog extends StatelessWidget {
  final bool failed;
  final int score;
  final VoidCallback onRetry, onExit;

  const _ResultDialog({
    required this.failed,
    required this.score,
    required this.onRetry,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final color = failed ? const Color(0xFFD32F2F) : const Color(0xFF388E3C);
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3E0),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: color, width: 6),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  failed
                      ? Icons.sentiment_dissatisfied_rounded
                      : Icons.star_rounded,
                  size: 80,
                  color: color,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                failed ? 'Try Again' : 'Great Job!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: color,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'Total Score',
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
                  if (failed) ...[
                    Expanded(
                      child: _buildDialogBtn(
                        Icons.exit_to_app_rounded,
                        'Exit',
                        Colors.grey[600]!,
                        onExit,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: _buildDialogBtn(
                      failed ? Icons.refresh_rounded : Icons.play_arrow_rounded,
                      failed ? 'Retry' : 'Continue',
                      color,
                      onRetry,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDialogBtn(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 5,
      ),
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white, size: 20),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
