import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:chewie/chewie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Siguraduhin na tama ang paths mo dito:
import '../game/quizq.dart';
import 'lesson_model.dart';
import '../game/sorting_game.dart';
import '../game/matching_game.dart';
import 'package:aleriax/game/2dgame/bird_spotting.dart';

class LessonScreen extends StatefulWidget {
  final LessonData lessonData;
  final bool isGuest;
  final Function(int moduleId, {int points}) onComplete;
  final bool alreadyPassed;

  const LessonScreen({
    super.key,
    required this.lessonData,
    required this.isGuest,
    required this.onComplete,
    this.alreadyPassed = false,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen>
    with SingleTickerProviderStateMixin {
  late RestrictiveVideoPlayerController _videoController;
  ChewieController? _chewieController;

  // 👉 DITO TAYO NAGHIWALAY NG STATE
  bool lessonFinished = false; // Naging true lang kapag tapos na panoorin ang video
  bool activityPassed = false; // Magiging true lang kapag naipasa na yung Quiz/Game
  bool dialogShown = false;

  late AnimationController _animationController;
  late Animation<double> _fadeIn;

  // DENR Colors
  final Color denrDarkGreen = const Color(0xFF1B5E20);
  final Color denrPrimaryGreen = const Color(0xFF2E7D32);
  final Color denrLightGreen = const Color(0xFFE8F5E9);
  final Color denrAccentGold = const Color(0xFFF9A825);

  @override
  void initState() {
    super.initState();

    _videoController = RestrictiveVideoPlayerController.asset(widget.lessonData.videoPath)
      ..initialize().then((_) {
        if (mounted) setState(() {});
      })
      ..addListener(_videoListener);

    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: false,
      looping: false,
      materialProgressColors: ChewieProgressColors(
        playedColor: denrPrimaryGreen,
        handleColor: denrAccentGold,
        backgroundColor: Colors.grey,
        bufferedColor: Colors.white70,
      ),
    );

    _animationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _fadeIn = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeIn));
    _animationController.forward();

    _loadCompletionStatus();
  }

  Future<void> _saveVideoCompletionStatus() async {
    if (widget.isGuest) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('module_${widget.lessonData.moduleId}_video_completed', true);
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({'module_${widget.lessonData.moduleId}_video_completed': true}, SetOptions(merge: true));
    }
  }

  Future<void> _loadCompletionStatus() async {
    if (widget.isGuest) {
      final prefs = await SharedPreferences.getInstance();
      final videoCompleted =
          prefs.getBool('module_${widget.lessonData.moduleId}_video_completed') ?? false;
      final activityCompleted =
          prefs.getBool('module_${widget.lessonData.moduleId}_passed') ?? false;

      if (videoCompleted || activityCompleted) {
        setState(() {
          lessonFinished = videoCompleted || activityCompleted;
          activityPassed = activityCompleted;
        });
      }
    } else {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();
        final videoCompleted =
            doc.data()?['module_${widget.lessonData.moduleId}_video_completed'] ?? false;
        final activityCompleted =
            doc.data()?['module_${widget.lessonData.moduleId}_passed'] ?? false;

        if (videoCompleted || activityCompleted) {
          setState(() {
            lessonFinished = videoCompleted || activityCompleted;
            activityPassed = activityCompleted;
          });
        }
      }
    }
  }

  void _markLessonCompleted() {
    if (lessonFinished || !mounted) {
      return;
    }

    setState(() => lessonFinished = true);
    _saveVideoCompletionStatus();
    _showFinishedDialog();
  }

  void _videoListener() {
    if (!_videoController.value.isInitialized) {
      return;
    }

    final position = _videoController.value.position;
    final duration = _videoController.value.duration;

    if (duration <= Duration.zero) {
      return;
    }

    final naturallyCompleted = RestrictiveVideoPlayerController.hasNaturallyCompleted(
      currentPosition: position,
      duration: duration,
    );

    if (naturallyCompleted && !lessonFinished) {
      _markLessonCompleted();
    }
  }

  @override
  void dispose() {
    _videoController.removeListener(_videoListener);
    _videoController.dispose();
    _chewieController?.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _applyOrientationForActivity() {
    if (widget.lessonData.moduleId == 3) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      return;
    }

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  // 👉 START ACTIVITY FUNCTION (DYNAMIC ROUTING)
  void _startActivity() {
    if (!lessonFinished) return;
    _videoController.pause();
    _applyOrientationForActivity();

    // Shared callback para i-save ang progress kapag pumasa
    Future<void> handleActivityComplete({required bool passed, required int score}) async {
      if (!passed) {
        // Kapag bumagsak o nag-back, magpapakita ito at hindi ise-set ang activityPassed sa true
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr('must_pass_activity')),
            backgroundColor: Colors.redAccent,
          ),
        );
        return; // Huminto na dito
      }

      // Kapag PASADO, i-save ang state:
      if (widget.isGuest) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('module_${widget.lessonData.moduleId}_passed', true);
      } else {
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid != null) {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .set({'module_${widget.lessonData.moduleId}_passed': true},
                  SetOptions(merge: true));
        }
      }

      setState(() => activityPassed = true); // 👉 Dito lang siya magiging TRUE kapag pumasa
      final points = widget.isGuest ? 0 : score;
      widget.onComplete(widget.lessonData.moduleId, points: points);
      Navigator.pop(context); // Bumalik sa modules list
    }

    Widget nextScreen;

    switch (widget.lessonData.moduleId) {
      case 1:
        nextScreen = QuizQuestionScreen(
          moduleId: widget.lessonData.moduleId,
          isGuest: widget.isGuest,
          difficulty: "Easy",
          onQuizComplete: handleActivityComplete,
          // 👉 Pwede mo itong gawing dynamic based sa moduleId o lessonData
        );
        break;
      case 2:
        nextScreen = SortingGameScreen(
          moduleId: widget.lessonData.moduleId,
          isGuest: widget.isGuest,
          onGameComplete: handleActivityComplete, 
        );
        break;
        case 3: // 🕊️ Heto ang para sa Module 3
        nextScreen = BirdSpottingScreen(
          moduleId: widget.lessonData.moduleId,
          onComplete: ({required bool passed, required int score}) {
            handleActivityComplete(passed: passed, score: score);
          },
        );
        break;
      case 4:
        nextScreen = MatchingCategoryGameScreen(
          moduleId: widget.lessonData.moduleId,
          isGuest: widget.isGuest,
          onGameComplete: handleActivityComplete,
        );
        break;
      default:
        nextScreen = QuizQuestionScreen(
          moduleId: widget.lessonData.moduleId,
          isGuest: widget.isGuest,
          difficulty: "Easy",
          onQuizComplete: handleActivityComplete,
          
          
        );
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => nextScreen));
  }

  // 👉 DYNAMIC BUTTON TEXT
  String _getActivityName() {
    if (widget.alreadyPassed || activityPassed) return tr('module_completed');
    switch (widget.lessonData.moduleId) {
      case 1:
        return tr('take_quiz');
      case 2:
        return tr('letter_selection_game');
      case 3:
        return tr('explore');
      case 4:
        return tr('match_the_correct_category');
      default:
        return tr('start_activity');
    }
  }

  // 👉 DYNAMIC BUTTON ICON
  IconData _getActivityIcon() {
    // 👉 Tinitingnan na niya yung activityPassed imbes na lessonFinished
    if (widget.alreadyPassed || activityPassed) return Icons.check_circle;
    switch (widget.lessonData.moduleId) {
      case 1: return Icons.quiz;
      case 2: return Icons.category; 
      case 3: return Icons.sort_by_alpha;
      case 4: return Icons.category_outlined;
      default: return Icons.play_lesson;
    }
  }

  void _showFinishedDialog() {
    if (dialogShown || widget.alreadyPassed || activityPassed) return;
    dialogShown = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          tr('congratulations'),
          style: TextStyle(color: denrDarkGreen, fontWeight: FontWeight.bold),
        ),
        content: Text(
          tr('finished_activity', namedArgs: {
            'lesson': tr(widget.lessonData.titleKey),
          }),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startActivity();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: denrPrimaryGreen,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              tr('start_activity'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 👉 Dito pinagkaiba natin, kailangan lang matapos ang video (lessonFinished) para ma-click ang button.
    final canStartActivity = lessonFinished; 

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        backgroundColor: denrDarkGreen,
        elevation: 0,
        centerTitle: true,
        title: Text(
          tr('lesson_number', namedArgs: {
            'lessonId': widget.lessonData.moduleId.toString(),
          }),
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              fontSize: 18,
              color: Colors.white),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeIn,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [denrDarkGreen, denrPrimaryGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(widget.lessonData.titleKey),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr('protecting_biodiversity'),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Video Player
                    Transform.translate(
                      offset: const Offset(0, 10),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _videoController.value.isInitialized
                            ? AspectRatio(
                                aspectRatio: _videoController.value.aspectRatio,
                                child: Chewie(controller: _chewieController!),
                              )
                            : Container(
                                height: 200,
                                color: Colors.black12,
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    _buildSectionHeader(Icons.info_outline, tr('module_overview')),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Text(
                        tr(widget.lessonData.descriptionKey),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.6,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    // 👉 DYNAMIC BUTTON 
                    Center(
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: canStartActivity ? _startActivity : null,
                              icon: Icon(
                                _getActivityIcon(),
                                color: Colors.white,
                              ),
                              label: Text(
                                _getActivityName(),
                                style: const TextStyle(
                                  letterSpacing: 1.1,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: denrPrimaryGreen,
                                disabledBackgroundColor: Colors.grey[400],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 4,
                              ),
                            ),
                          ),
                          if (!canStartActivity)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                tr('complete_video_unlock'),
                                style: TextStyle(
                                    color: Colors.grey[600], fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                    // Eco Tips
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: denrLightGreen,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: denrPrimaryGreen.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.eco, color: denrDarkGreen, size: 24),
                              const SizedBox(width: 8),
                              Text(
                                tr('eco_tips_header'),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: denrDarkGreen,
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: Divider(),
                          ),
                          ...widget.lessonData.ecoTipsKeys
                              .map((tipKey) => _buildBulletPoint(tr(tipKey))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: denrPrimaryGreen, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: denrDarkGreen,
          ),
        ),
      ],
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("•",
              style: TextStyle(
                  color: denrPrimaryGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}