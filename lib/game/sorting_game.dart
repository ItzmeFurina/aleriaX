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

class _SortingGameScreenState extends State<SortingGameScreen> {
  final bgPlayer = AudioPlayer();
  final sfxPlayer = AudioPlayer(); 

  int current = 0;
  int score = 0;
  int hearts = 3;

  bool _showHappyEndangered = false;
  bool _showHappySafe = false;
  bool isMusicPlaying = true; // 🎵 Track music state

  final Color primaryGreen = const Color(0xFF1B4332);
  final Color accentGold = const Color(0xFFFFB703);
  final Color dangerRed = const Color(0xFFD32F2F); 
  final Color safeGreen = const Color(0xFF388E3C);

  late List<Map<String, String>> items;

  @override
  void initState() {
    super.initState();
    _loadItems();
    playBG();
  }

  @override
  void dispose() {
    bgPlayer.stop();
    bgPlayer.dispose();
    sfxPlayer.dispose(); 
    super.dispose();
  }

  void _loadItems() {
    var rawItems = sortingDB[widget.moduleId];
    items = (rawItems != null && rawItems.isNotEmpty)
        ? List<Map<String, String>>.from(rawItems)
        : [{"name": tr('no_data_found'), "type": "Safe"}];
    items.shuffle(Random());
  }

  Future<void> playBG() async {
    try {
      await bgPlayer.setAsset("assets/audio/bg1.ogg");
      await bgPlayer.setLoopMode(LoopMode.one);
      if (isMusicPlaying) {
        await bgPlayer.play();
      }
    } catch (e) {
      debugPrint("Audio Error: $e");
    }
  }

  // 🎵 Function para i-toggle ang music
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
      String audioPath = isCorrect ? "assets/audio/right.ogg" : "assets/audio/wrong.ogg";
      await sfxPlayer.setAsset(audioPath);
      await sfxPlayer.play();
    } catch (e) {
      debugPrint("SFX Error: $e");
    }
  }

  void _handleDrop(String category) {
    bool isCorrect = items[current]["type"] == category;

    playSFX(isCorrect);

    setState(() {
      if (isCorrect) {
        score += 10;
        _triggerSnackBar(tr('sorting_perfect'), Colors.green);

        if (category == "Endangered") {
          _showHappyEndangered = true;
          Future.delayed(const Duration(milliseconds: 600),
              () => setState(() => _showHappyEndangered = false));
        } else {
          _showHappySafe = true;
          Future.delayed(const Duration(milliseconds: 600),
              () => setState(() => _showHappySafe = false));
        }
      } else {
        hearts--;
        _triggerSnackBar(tr('sorting_try_again'), dangerRed);
      }

      if (hearts <= 0) {
        finishGame(failed: true);
      } else if (current == items.length - 1) {
        finishGame(failed: false);
      } else {
        current++;
      }
    });
  }

  void _triggerSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: color.withOpacity(0.95),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
        duration: const Duration(milliseconds: 800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  void finishGame({required bool failed}) async {
    await bgPlayer.stop();
    if (!mounted) return;

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      pageBuilder: (context, anim1, anim2) => _ResultDialog(
        failed: failed,
        score: score,
        onRetry: () {
          Navigator.pop(context);
          if (!failed) {
            Navigator.pop(context);
            widget.onGameComplete(passed: true, score: score);
          } else {
            setState(() {
              current = 0;
              score = 0;
              hearts = 3;
              _loadItems();
            });
            if (isMusicPlaying) {
              playBG();
            }
          }
        },
        onExit: () {
          Navigator.pop(context); 
          Navigator.pop(context); 
          
          if (!failed) {
            widget.onGameComplete(passed: true, score: score);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double progress = (current + 1) / items.length;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset("assets/image/bg1.jpg",
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(color: primaryGreen)),
          ),
          Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.4))),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                double h = constraints.maxHeight;

                return Column(
                  children: [
                    _buildTopBar(),
                    _buildProgressBar(progress),
                    SizedBox(height: h * 0.01),
                    _buildBirdCounter(),
                    
                    Expanded(
                      flex: 4, 
                      child: Center(
                        child: Draggable<String>(
                          data: items[current]["type"],
                          feedback: _buildPremiumCard(items[current]["name"]!, h, isFeedback: true),
                          childWhenDragging: Opacity(
                              opacity: 0.3,
                              child: _buildPremiumCard(items[current]["name"]!, h)),
                          child: _buildPremiumCard(items[current]["name"]!, h),
                        ),
                      ),
                    ),

                    Expanded(
                      flex: 3, 
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: _buildZoneWithImage("Endangered", tr('sort_category_endangered'), "assets/image/birdmasco1.png", _showHappyEndangered, dangerRed, h),
                            ),
                            const SizedBox(width: 15), 
                            Expanded(
                              child: _buildZoneWithImage("Safe", tr('sort_category_safe'), "assets/image/birdmasco2.png", _showHappySafe, safeGreen, h),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: h * 0.05),
                  ],
                );
              }
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumCard(String name, double screenHeight, {bool isFeedback = false}) {
    double cardSize = screenHeight * 0.28; 

    return Material(
      color: Colors.transparent,
      child: Container(
        width: cardSize, 
        height: cardSize,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)], 
          ),
          borderRadius: BorderRadius.circular(30), 
          border: Border.all(color: Colors.white, width: 5), 
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: isFeedback ? 25 : 15,
                offset: Offset(0, isFeedback ? 15 : 10))
          ],
        ),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25)),
                ),
                child: Center(
                  child: Icon(Icons.flutter_dash_rounded, size: cardSize * 0.35, color: const Color(0xFF2E7D32)),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: const BoxDecoration(
                  color: Color(0xFF1B5E20), 
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(25), bottomRight: Radius.circular(25)),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown, 
                    child: Text(name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 22, 
                            fontWeight: FontWeight.w900,
                            color: Colors.white, 
                            letterSpacing: 1.2)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildZoneWithImage(
      String type, String label, String imagePath, bool isHappy, Color binColor, double h) {
    double mascotSize = h * 0.18; 

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none, 
          children: [
            AnimatedSlide(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              offset: isHappy ? const Offset(0, -0.4) : Offset.zero,
              child: Padding(
                padding: EdgeInsets.only(bottom: mascotSize * 0.35),
                child: Image.asset(
                  imagePath,
                  width: mascotSize,  
                  height: mascotSize, 
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 80, height: 80, color: Colors.grey,
                    child: Center(child: Text(tr('image_error'))),
                  ),
                ),
              ),
            ),
            _buildChunkyBin(type, label, binColor, h),
          ],
        ),
      ],
    );
  }

  Widget _buildChunkyBin(String type, String label, Color color, double h) {
    return Container(
      width: double.infinity, 
      height: h * 0.12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
        border: Border.all(color: Colors.white.withOpacity(0.5), width: 3),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: DragTarget<String>(
        onAcceptWithDetails: (data) => _handleDrop(type),
        builder: (context, candidate, rejected) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, 
                          color: Colors.white, 
                          fontSize: 16, 
                          letterSpacing: 1.1)),
                ),
              ),
              Icon(Icons.keyboard_double_arrow_down_rounded, color: Colors.white.withOpacity(0.8), size: h * 0.03),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ✅ FIX: Row para magkatabi yung Back Button at Music Toggle
          Row(
            children: [
              _buildCircleButton(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
              const SizedBox(width: 10),
              // 🎵 Music Toggle Button
              _buildCircleButton(
                isMusicPlaying ? Icons.music_note_rounded : Icons.music_off_rounded, 
                toggleMusic,
              ),
            ],
          ),
          _buildGlassStat(tr('score_label', namedArgs: {'score': score.toString()}), accentGold),
          _buildHeartRow(),
        ],
      ),
    );
  }

  Widget _buildProgressBar(double val) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        height: 14,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white24, width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LinearProgressIndicator(
              value: val,
              backgroundColor: Colors.black45,
              color: accentGold),
        ),
      ),
    );
  }

  Widget _buildCircleButton(IconData icon, VoidCallback tap) {
    return GestureDetector(
      onTap: tap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: Colors.black45, 
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white30, width: 2)),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildGlassStat(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: color.withOpacity(0.5), width: 2),
      ),
      child: Text(text,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1.5)),
    );
  }

  Widget _buildHeartRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
          color: Colors.black45, 
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white30, width: 2)),
      child: Row(
        children: List.generate(
            3,
            (i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Icon(
                    i < hearts ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: dangerRed,
                    size: 20,
                  ),
                )),
      ),
    );
  }

  Widget _buildBirdCounter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
          color: accentGold.withOpacity(0.9),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black26, offset: const Offset(0, 3), blurRadius: 5)]),
      child: Text(
        tr('sorting_species_counter', namedArgs: {'current': '${current + 1}', 'total': '${items.length}'}),
        style: const TextStyle(
            color: Color(0xFF4E342E), fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.2),
      ),
    );
  }
}

class _ResultDialog extends StatelessWidget {
  final bool failed;
  final int score;
  final VoidCallback onRetry, onExit;

  const _ResultDialog(
      {required this.failed,
      required this.score,
      required this.onRetry,
      required this.onExit});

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
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: color.withOpacity(0.2), shape: BoxShape.circle),
                child: Icon(failed ? Icons.sentiment_dissatisfied_rounded : Icons.star_rounded,
                    size: 80, color: color),
              ),
              const SizedBox(height: 20),
              Text(failed ? tr('sorting_level_failed') : tr('sorting_level_cleared'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: color, letterSpacing: 1.2)),
              const SizedBox(height: 15),
              Text(tr('total_score'), style: const TextStyle(letterSpacing: 2.0, color: Color(0xFF4E342E), fontWeight: FontWeight.bold)),
              Text("$score",
                  style: const TextStyle(fontSize: 60, fontWeight: FontWeight.w900, color: Color(0xFF4E342E))),
              const SizedBox(height: 30),
              
              Row(
                children: [
                  if (failed) ...[
                    Expanded(
                      child: _buildDialogBtn(Icons.exit_to_app_rounded, tr('exit'), Colors.grey[600]!, onExit),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: _buildDialogBtn(
                        failed ? Icons.refresh_rounded : Icons.play_arrow_rounded, 
                        failed ? tr('retry') : tr('continue'), 
                        color, 
                        onRetry
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDialogBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 12), 
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 5),
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white, size: 20),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
      ),
    );
  }
}