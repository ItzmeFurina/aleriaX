import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:easy_localization/easy_localization.dart';

import 'game_models.dart';
import '../gamedata.dart';
import 'result_dialog.dart';
import 'game_joystick.dart';
import 'litter_dialog.dart';

class BirdSpottingScreen extends StatefulWidget {
  final int moduleId;
  final Function({required bool passed, required int score}) onComplete;
  const BirdSpottingScreen({super.key, required this.moduleId, required this.onComplete});

  @override
  State<BirdSpottingScreen> createState() => _BirdSpottingScreenState();
}

class _BirdSpottingScreenState extends State<BirdSpottingScreen> {
  double playerX = 0; 
  double playerY = 0;
  double walkableBoundary = 1000.0; 
  
  Offset joystickOffset = Offset.zero;
  Timer? movementTimer;
  
  int spriteColumn = 0; 
  int spriteRow = 0;    
  int walkFrameTimer = 0; 

  int playerHealth = 3;
  int litterCleaned = 0;
  int score = 0;
  bool isMissionOpen = false;
  bool npcIntroDone = false;
  bool npcQuestCompleted = false;
  bool cleanupPhaseCompleted = false;
  int npcCurrentQuestion = 0;
  int npcCorrectAnswers = 0;
  List<Map<String, dynamic>> shuffledNpcQuestions = [];
  final List<Map<String, dynamic>> npcQuestions = [
    {
      'question': 'What do forests provide for endemic birds?',
      'options': ['Roads and buildings', 'Food, nesting sites, and shelter', 'Factories and farms', 'Large lakes'],
      'answerIndex': 1,
    },
    {
      'question': 'What happens when forests are cleared for agriculture, urban development, or illegal logging?',
      'options': ['Bird populations increase', 'Many bird species lose the habitat they need to survive', 'Birds build more nests', 'Forests become healthier'],
      'answerIndex': 1,
    },
    {
      'question': 'Why are some birds captured from the wild?',
      'options': ['For educational programs', 'For the illegal pet trade or hunted for food', 'For scientific research', 'For birdwatching'],
      'answerIndex': 1,
    },
    {
      'question': 'What can climate change affect?',
      'options': ['Food availability, nesting sites, and suitable habitats', 'Bird feather colors', 'Mountain height', 'Forest size only'],
      'answerIndex': 0,
    },
    {
      'question': 'Which extreme weather events mentioned in the lesson can damage forest ecosystems?',
      'options': ['Earthquakes and landslides', 'Typhoons and prolonged droughts', 'Tornadoes and hailstorms', 'Floods only'],
      'answerIndex': 1,
    },
    {
      'question': 'How can pollution affect birds?',
      'options': ['It helps birds find food', 'It damages bird habitats and threatens their health', 'It improves nesting sites', 'It increases bird populations'],
      'answerIndex': 1,
    },
    {
      'question': 'Which activity may cause birds to abandon their nests?',
      'options': ['Quiet birdwatching', 'Excessive tourism, loud noise, and disturbing nesting areas', 'Tree planting', 'Cleaning hiking trails'],
      'answerIndex': 1,
    },
    {
      'question': 'Which hiking practice can damage vegetation and bird habitats?',
      'options': ['Staying on designated trails', 'Leaving designated trails', 'Bringing your trash home', 'Observing wildlife quietly'],
      'answerIndex': 1,
    },
    {
      'question': 'Why should people avoid feeding wild birds?',
      'options': ['It can alter their natural behavior', 'It makes them stronger', 'It helps them migrate', 'It improves their eyesight'],
      'answerIndex': 0,
    },
    {
      'question': 'What is the purpose of protected areas like MPPMNGPL?',
      'options': ['To promote tourism', 'To conserve forests that provide food, shelter, and breeding grounds for wildlife', 'To allow wildlife collection', 'To build hiking facilities'],
      'answerIndex': 1,
    },
    {
      'question': 'What is Republic Act No. 9147 also known as?',
      'options': ['National Parks Act', 'Wildlife Resources Conservation and Protection Act of 2001', 'Clean Air Act', 'Ecological Solid Waste Management Act'],
      'answerIndex': 1,
    },
    {
      'question': 'What is the purpose of research and monitoring?',
      'options': ['To understand bird populations and improve conservation strategies', 'To increase tourism', 'To build more trails', 'To relocate birds'],
      'answerIndex': 0,
    },
    {
      'question': 'What is the goal of environmental education?',
      'options': ['To increase hunting', 'To encourage communities to appreciate wildlife and participate in conservation', 'To reduce biodiversity', 'To expand cities'],
      'answerIndex': 1,
    },
    {
      'question': 'According to the lesson, conservation is most effective when...',
      'options': ['Only scientists work together', 'Only the government participates', 'Local communities, government agencies, researchers, and volunteers work together', 'Only park rangers protect wildlife'],
      'answerIndex': 2,
    },
    {
      'question': 'Which action can help protect endemic birds?',
      'options': ['Capture wild birds', 'Bring your trash home after hiking', 'Feed wild animals', 'Leave designated trails'],
      'answerIndex': 1,
    },
  ];
  final List<String> randomFacts = [
    'Litter can hurt animals and pollute rivers.',
    'Cleaning up small trash helps keep parks and forests safe.',
    'A single clean area can make people more careful about the environment.',
    'Picking up litter also helps prevent pests and disease.',
  ];
  WorldObject? nearbyObject; 

  List<WorldObject> depthSortedObjects = []; 
  List<FloorPatch> dirtPockets = []; 

  final bgPlayer = AudioPlayer(); 
  final sfxPlayer = AudioPlayer();
  bool isMusicPlaying = true; 

  @override
  void initState() {
    super.initState();
    _initAudio();
    _generateMtPalayPalay();
    _setupNpcQuestions();
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    
    // 🔥 NEW: Trigger the start pop-up dialog after the screen renders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showStartDialog();
    });

    movementTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (playerHealth > 0 && !isMissionOpen) { 
        if (joystickOffset != Offset.zero) {
          _updateMovement();
        } else if (spriteColumn != 0) setState(() => spriteColumn = 0); 
        _checkProximity();
      }
    });
  }

  Future<void> _initAudio() async {
    try {
      await bgPlayer.setAsset("assets/audio/bg2d.ogg");
      await bgPlayer.setLoopMode(LoopMode.one);
      if (isMusicPlaying) {
        await bgPlayer.play();
      }
    } catch (e) {
      debugPrint("BGM Error: $e");
    }
  }

  void _setupNpcQuestions() {
    final randomizedQuestions = npcQuestions.map((question) {
      final questionData = Map<String, dynamic>.from(question);
      final options = List<String>.from(question['options'] as List);
      final correctAnswer = options[question['answerIndex'] as int];
      options.shuffle(math.Random());
      questionData['options'] = options;
      questionData['answerIndex'] = options.indexOf(correctAnswer);
      return questionData;
    }).toList();

    randomizedQuestions.shuffle(math.Random());
    shuffledNpcQuestions = randomizedQuestions;
    npcCurrentQuestion = 0;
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

  Future<void> _playSFX(String fileName) async {
    try {
      await sfxPlayer.setAsset("assets/audio/$fileName");
      await sfxPlayer.play();
    } catch (e) {
      debugPrint("SFX Error: $e");
    }
  }

  void _generateMtPalayPalay() {
    final random = math.Random();

    // Generate floor patches
    for (int p = 0; p < 15; p++) {
      double pw = 500 + random.nextInt(500).toDouble();
      double ph = 500 + random.nextInt(500).toDouble();
      double px = (random.nextDouble() * (walkableBoundary * 2 - pw)) - walkableBoundary;
      double py = (random.nextDouble() * (walkableBoundary * 2 - ph)) - walkableBoundary;
      dirtPockets.add(FloorPatch(position: math.Point(px, py), width: pw, height: ph));
    }

    // Generate static objects for a new riverside-style map
    for (int i = 0; i < 180; i++) {
      double rx = (random.nextDouble() * walkableBoundary * 2) - walkableBoundary;
      double ry = (random.nextDouble() * walkableBoundary * 2) - walkableBoundary;
      math.Point<double> pos = math.Point(rx, ry);
      double picker = random.nextDouble();

      if (picker < 0.25) {
        depthSortedObjects.add(WorldObject(
          position: pos, asset: 'assets/Tiles/trees.png', size: 150 + random.nextInt(40).toDouble(),
          type: ObjType.tree, spriteType: random.nextInt(2),
        ));
      } else if (picker < 0.65) {
        depthSortedObjects.add(WorldObject(
          position: pos, asset: 'assets/Tiles/bushes.png', size: 80 + random.nextInt(20).toDouble(),
          type: ObjType.bush,
        ));
      } else {
        depthSortedObjects.add(WorldObject(
          position: pos, asset: 'assets/Tiles/stones.png', size: 55 + random.nextInt(25).toDouble(),
          type: ObjType.stone,
        ));
      }
    }

    // Litter objects appear only after the NPC intro is done.
    final totalLitter = getTotalLitterTrivia();
    final numLitterToSpawn = math.min(totalLitter, 10);

    for (int i = 0; i < numLitterToSpawn; i++) {
      double rx = (random.nextDouble() * walkableBoundary * 1.2) - walkableBoundary * 0.6;
      double ry = (random.nextDouble() * walkableBoundary * 1.2) - walkableBoundary * 0.6;
      depthSortedObjects.add(WorldObject(
        position: math.Point(rx, ry), asset: 'litter', size: 40,
        type: ObjType.litter, dbIndex: i % totalLitter,
      ));
    }

    depthSortedObjects.add(WorldObject(
      position: const math.Point(220, -220), asset: 'npc', size: 85,
      type: ObjType.npc,
    ));

    depthSortedObjects.sort((a, b) => a.position.y.compareTo(b.position.y));
  }

  void _updateMovement() {
    setState(() {
      double baseSpeed = 5.0; 
      double analogMultiplier = joystickOffset.distance.clamp(0.0, 1.0); 
      
      Offset dir = joystickOffset;
      if (joystickOffset.distance > 0) dir = joystickOffset / joystickOffset.distance;

      playerX -= dir.dx * baseSpeed * analogMultiplier;
      playerY -= dir.dy * baseSpeed * analogMultiplier;

      if (joystickOffset.dy > 0.4) {
        spriteRow = 0;
      } else if (joystickOffset.dy < -0.4) spriteRow = 1; 
      else if (joystickOffset.dx < -0.3) spriteRow = 2; 
      else if (joystickOffset.dx > 0.3) spriteRow = 3; 

      playerX = playerX.clamp(-walkableBoundary, walkableBoundary);
      playerY = playerY.clamp(-walkableBoundary, walkableBoundary);

      if (analogMultiplier > 0.1) {
        walkFrameTimer++;
        if (walkFrameTimer > (8 - (analogMultiplier * 4)).toInt()) { 
          walkFrameTimer = 0;
          spriteColumn = (spriteColumn + 1) % 4;
        }
      }
    });
  }

  void _checkProximity() {
    WorldObject? closest;
    double minDistanceSq = 15000; 

    for (var obj in depthSortedObjects) {
      if (!obj.isActive) continue;
      if (obj.type == ObjType.litter && !npcIntroDone) continue;
      if (obj.type != ObjType.litter && obj.type != ObjType.npc) continue;

      double dx = (-playerX) - obj.position.x;
      double dy = (-playerY) - obj.position.y;
      double distSq = (dx * dx) + (dy * dy);

      if (distSq < minDistanceSq) {
        minDistanceSq = distSq;
        closest = obj;
      }
    }
    if (nearbyObject != closest) setState(() => nearbyObject = closest);
  }

  bool _isVisible(math.Point<double> pos, Size screenSize) {
    double screenX = screenSize.width / 2 + playerX + pos.x;
    double screenY = screenSize.height / 2 + playerY + pos.y;
    return screenX > -200 && screenX < screenSize.width + 200 &&
           screenY > -200 && screenY < screenSize.height + 200;
  }

  void _resetGame() {
    if (mounted) {
      final navigator = Navigator.of(context, rootNavigator: true);
      navigator.pushReplacement(
        MaterialPageRoute(
          builder: (_) => BirdSpottingScreen(
            moduleId: widget.moduleId,
            onComplete: widget.onComplete,
          ),
        ),
      );
    }
  }

  void _handleWrongAnswer() {
    _playSFX("wrong.ogg");
    if (playerHealth > 0) {
      setState(() {
        playerHealth--;
      });
      if (playerHealth <= 0) {
        _showGameOver();
      }
    }
  }

  void _handleQuizWrongAnswer() {
    _handleWrongAnswer();
  }

  void _showGameOver() async {
    await bgPlayer.stop();
    if (!mounted) return;
      showGeneralDialog(
        context: context,
        barrierDismissible: false,
        pageBuilder: (context, anim1, anim2) => ResultDialog(
          failed: true,
          score: score,
          onRetry: () {
            Navigator.pop(context);
            _resetGame();
          },
          onExit: () {
            final navigator = Navigator.of(context);
            if (navigator.canPop()) {
              navigator.pop();
            }
            if (navigator.canPop()) {
              navigator.pop();
            }
          },
        ),
      );
  }

  // 🔥 UPDATED: Dynamic Scoring for Winning
  void _checkWin() async {
    final totalLitterRequired = getTotalLitterTrivia();
    if (litterCleaned >= totalLitterRequired) {
      setState(() {
        cleanupPhaseCompleted = true;
      });
      _showCleanupCompleteDialog();
    }
  }

  void _showCleanupCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (c) => AlertDialog(
        title: const Text('Mission complete'),
        content: const Text('You cleaned the litter and made the place safe and clean. The NPC is ready for you again.'),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
      ),
    );
  }

  // 🔥 NEW: Start-Up Tutorial/Mission Dialog Method
  void _showStartDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF4E342E), width: 4),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'RANGER MISSION',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF4E342E)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Welcome to the forest!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF4E342E)),
                  ),
                  const Divider(color: Colors.brown, thickness: 2),
                  const SizedBox(height: 10),
                  const Text(
                    '• 🗑️ Help the Park Ranger clean the trail.\n\n• 📝 Answer 15 conservation questions.\n\n• ❤️ Wrong answers cost 1 Heart.\n\n• 🏆 Complete the mission to earn rewards!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87, height: 1.4),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF388E3C),
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('START MISSION', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showRandomFact(String? fact) {
    final message = fact ?? randomFacts[math.Random().nextInt(randomFacts.length)];
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (c) => AlertDialog(
        title: const Text('Fun fact'),
        content: Text(tr(message)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK')),
        ],
      ),
    );
  }

  void _openLitterTrivia(WorldObject litter) {
    joystickOffset = Offset.zero;

    if (litter.dbIndex == null || litter.dbIndex! < 0) {
      debugPrint("Invalid litter dbIndex");
      return;
    }

    final litterData = getLitterData(litter.dbIndex!);
    if (litterData == null) {
      debugPrint("Litter data not found for index ${litter.dbIndex}");
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => LitterDialog(
        question: litterData['question'] as String,
        choices: List<String>.from(litterData['choices'] as List),
        correctAnswerIndex: litterData['correct_answer'] as int,
        onCorrect: () {
          Navigator.pop(c);
          _playSFX("right.ogg");
          setState(() {
            litter.isActive = false;
            litterCleaned++;
            score += 2;
            nearbyObject = null;
          });
          _showRandomFact(litterData['fun_fact'] as String?); 
          _checkWin();
        },
        onWrong: () {
          Navigator.pop(c);
          _handleWrongAnswer();
        },
      ),
    );
  }

  void _showNpcQuestionDialog() {
    if (shuffledNpcQuestions.isEmpty) {
      _setupNpcQuestions();
    }

    final question = shuffledNpcQuestions[npcCurrentQuestion];
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Ranger NPC',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tr(question['question'] as String),
                    softWrap: true,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate((question['options'] as List).length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _handleNpcAnswer(index, c),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            tr(question['options'][index] as String),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openNpcDialogue() {
    joystickOffset = Offset.zero;

    if (!npcIntroDone) {
      setState(() => npcIntroDone = true);
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (c) => AlertDialog(
          title: Text(tr('ranger_npc_title')),
          content: Text(tr('npc_intro')),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('ok_button')))],
        ),
      );
      return;
    }

    if (cleanupPhaseCompleted && !npcQuestCompleted) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (c) => AlertDialog(
          title: Text(tr('ranger_npc_title')),
          content: Text(tr('npc_after_cleanup')),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(c);
                showDialog(
                  context: context,
                  barrierDismissible: true,
                  builder: (d) => AlertDialog(
                    title: Text(tr('ranger_npc_title')),
                    content: Text(tr('npc_protecting_birds')),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(d);
                          showDialog(
                            context: context,
                            barrierDismissible: true,
                            builder: (e) => AlertDialog(
                              title: Text(tr('ranger_npc_title')),
                              content: Text(tr('npc_quiz_prompt')),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(e);
                                    _showNpcQuestionDialog();
                                  },
                                  child: Text(tr('npc_start_quiz')),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Text(tr('npc_next')),
                      ),
                    ],
                  ),
                );
              },
              child: Text(tr('npc_next')),
            ),
          ],
        ),
      );
      return;
    }

    if (!cleanupPhaseCompleted && npcIntroDone) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (c) => AlertDialog(
          title: Text(tr('ranger_npc_title')),
          content: Text(tr('npc_clean_area_first')),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('ok_button')))],
        ),
      );
      return;
    }

    if (npcQuestCompleted) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (c) => AlertDialog(
          title: Text(tr('ranger_npc_title')),
          content: Text(tr('npc_thank_you_helping')),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('ok_button')))],
        ),
      );
      return;
    }

    _showNpcQuestionDialog();
  }

  void _showMissionCompleteDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      pageBuilder: (context, anim1, anim2) => ResultDialog(
        failed: false,
        score: score,
        onRetry: () {},
        onExit: () {
          final navigator = Navigator.of(context);
          if (navigator.canPop()) {
            navigator.pop();
          }
          widget.onComplete(passed: true, score: score);
        },
      ),
    );
  }

  void _handleNpcAnswer(int selectedIndex, BuildContext dialogContext) {
    if (shuffledNpcQuestions.isEmpty) {
      _setupNpcQuestions();
    }

    final question = shuffledNpcQuestions[npcCurrentQuestion];

    if (selectedIndex == question['answerIndex'] as int) {
      if (Navigator.of(dialogContext).canPop()) {
        Navigator.pop(dialogContext);
      }

      _playSFX("right.ogg");
      setState(() {
        npcCorrectAnswers++;
        npcCurrentQuestion++;
        if (npcCurrentQuestion >= npcQuestions.length) {
          npcQuestCompleted = true;
          npcCurrentQuestion = npcQuestions.length - 1;
        }
        score += 5;
        nearbyObject = null;
      });

      if (npcQuestCompleted) {
        _showMissionCompleteDialog();
      } else {
        _showNpcQuestionDialog();
      }
    } else {
      _handleQuizWrongAnswer();
      if (playerHealth <= 0) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('That answer is not quite right. Try another option.'),
          duration: Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _interact() {
    if (nearbyObject != null) {
      if (nearbyObject!.type == ObjType.npc) {
        _openNpcDialogue();
      } else if (nearbyObject!.type == ObjType.litter) {
        if (!npcIntroDone) {
          _openNpcDialogue();
          return;
        }
        _openLitterTrivia(nearbyObject!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    List<Widget> behindObjects = [];
    List<Widget> inFrontObjects = [];
    double playerWorldY = -playerY; 

    for (var obj in depthSortedObjects) {
      if (!obj.isActive || !_isVisible(obj.position, size)) continue; 

      Widget w = Positioned(
        left: obj.position.x - (obj.size / 2),
        top: obj.position.y - obj.size, 
        child: _buildWorldObjectWidget(obj),
      );

      if (obj.position.y < playerWorldY) {
        behindObjects.add(w);
      } else {
        inFrontObjects.add(w);
      } 
    }

    return Scaffold(
      resizeToAvoidBottomInset: false, 
      backgroundColor: const Color(0xFF0B3D91), 
      body: Stack(
        children: [
          Transform.translate(
            offset: Offset(size.width / 2 + playerX, size.height / 2 + playerY),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _buildBoundaryShoreline(),

                Positioned(
                  left: -walkableBoundary, top: -walkableBoundary,
                  child: Image.asset('assets/Tiles/grass.png', width: walkableBoundary * 2, height: walkableBoundary * 2, repeat: ImageRepeat.repeat, filterQuality: FilterQuality.none),
                ),

                ...dirtPockets.map((pocket) => Positioned(
                  left: pocket.position.x, top: pocket.position.y,
                  child: Image.asset('assets/Tiles/grass_dirt.png', width: pocket.width, height: pocket.height, repeat: ImageRepeat.repeat, filterQuality: FilterQuality.none),
                )),

                ...behindObjects,
                Positioned(left: -playerX - 22.5, top: -playerY - 45, child: _buildPlayer()),
                ...inFrontObjects,
              ],
            ),
          ),
          
          Positioned(
            bottom: 30, left: 30, 
            child: GameJoystick(
              onJoystickChanged: (offset) => setState(() => joystickOffset = offset),
              onJoystickEnd: () => setState(() => joystickOffset = Offset.zero),
            )
          ),
          
          _buildTopBar(), 
          _buildMissionPaper(),
          
          if (nearbyObject != null && !isMissionOpen) _buildInteractButton(),
          
          if (isMissionOpen) _buildLargeMissionBoard(size),
        ],
      ),
    );
  }

  Widget _buildWorldObjectWidget(WorldObject obj) {
    if (obj.type == ObjType.tree) {
      return SizedBox(
        width: obj.size, height: obj.size,
        child: ClipRect(
          child: Align(
            alignment: obj.spriteType == 0 ? Alignment.topCenter : Alignment.bottomCenter,
            heightFactor: 0.5,
            child: Image.asset(obj.asset, fit: BoxFit.fitHeight, filterQuality: FilterQuality.none),
          ),
        ),
      );
    } else if (obj.type == ObjType.litter) {
      if (!npcIntroDone) {
        return const SizedBox.shrink();
      }
      return Container(
        width: obj.size, height: obj.size,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)]),
        child: Icon(Icons.delete_outline, color: Colors.brown, size: obj.size * 0.6),
      );
    } else if (obj.type == ObjType.npc) {
      final showMarker = !npcIntroDone || cleanupPhaseCompleted;
      return Stack(
        alignment: Alignment.bottomCenter,
        children: [
          SizedBox(
            width: 100,
            height: 120,
            child: FittedBox(
              fit: BoxFit.contain,
              child: ClipRect(
                child: Align(
                  alignment: const FractionalOffset(0.055, 0.15),
                  widthFactor: 1.0 / 18.0,
                  heightFactor: 0.85,
                  child: Image.asset(
                    'assets/image/Ranger_hStrip.png',
                    filterQuality: FilterQuality.none,
                  ),
                ),
              ),
            ),
          ),
          if (showMarker)
            Positioned(
              top: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.shade700,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 1),
                ),
                child: const Text('!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
              ),
            ),
        ],
      );
    }
    return Image.asset(obj.asset, width: obj.size, height: obj.size, filterQuality: FilterQuality.none);
  }

  Widget _buildPlayer() {
    return SizedBox(
      width: 45, height: 45, 
      child: FittedBox(
        fit: BoxFit.contain,
        child: ClipRect(
          child: Align(
            alignment: FractionalOffset(spriteColumn / 3.0, spriteRow / 3.0),
            widthFactor: 0.25, heightFactor: 0.25,
            child: Image.asset('assets/image/hiker.png', filterQuality: FilterQuality.none),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 20, left: 20,
      child: Row(
        children: [
          _buildCircleButton(Icons.arrow_back_ios_new_rounded, () {
            bgPlayer.stop(); 
            Navigator.pop(context);
          }),
          const SizedBox(width: 10),
          _buildCircleButton(isMusicPlaying ? Icons.music_note_rounded : Icons.music_off_rounded, _toggleMusic),
          const SizedBox(width: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white30, width: 2)),
            child: Row(
              children: List.generate(3, (index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Icon(
                  index < playerHealth ? Icons.favorite_rounded : Icons.favorite_border_rounded, 
                  color: const Color(0xFFD32F2F), size: 22,
                ),
              )),
            ),
          ),
          const SizedBox(width: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white30, width: 2)),
            child: Text(tr('score_label', namedArgs: {'score': score.toString()}), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton(IconData icon, VoidCallback tap) {
    return GestureDetector(
      onTap: tap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.black45, shape: BoxShape.circle, border: Border.all(color: Colors.white30, width: 2)),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildMissionPaper() {
    return Positioned(
      top: 20, right: 20,
      child: GestureDetector(
        onTap: () {
          _playSFX("misiion.ogg"); 
          setState(() {
            isMissionOpen = true;
            joystickOffset = Offset.zero;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFFFFB703), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 2), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 5)]),
          child: const Icon(Icons.assignment, color: Color(0xFF4E342E), size: 30),
        ),
      ),
    );
  }

  Widget _buildLargeMissionBoard(Size size) {
    final totalLitterRequired = getTotalLitterTrivia();
    final totalBirdsRequired = getTotalBirds();
    return Positioned.fill(
      child: Container(
        color: Colors.black87, 
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500, maxHeight: 400),
            child: Container(
              margin: const EdgeInsets.all(20),
              child: Stack(
                clipBehavior: Clip.none, 
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0), 
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF4E342E), width: 4),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(tr('ranger_missions_title'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Color(0xFF4E342E), letterSpacing: 1.5)),
                          Divider(color: Colors.brown.shade300, thickness: 2),
                          const SizedBox(height: 15),
                          
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.delete_sweep, size: 35, color: litterCleaned >= totalLitterRequired ? const Color(0xFF388E3C) : Colors.brown),
                              const SizedBox(width: 10),
                              Flexible(child: Text(tr('mission_clean_up_litter', namedArgs: {'cleaned': '$litterCleaned', 'total': '$totalLitterRequired'}), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: litterCleaned >= totalLitterRequired ? const Color(0xFF388E3C) : const Color(0xFF4E342E)))),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            tr('mission_brief'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 14, color: Colors.black54),
                          ),
                          const SizedBox(height: 30),
                          Text(tr('mission_note'), style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.black54), textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                  
                  Positioned(
                    right: -10, top: -10,
                    child: GestureDetector(
                      onTap: () => setState(() => isMissionOpen = false),
                      child: Container(
                        decoration: const BoxDecoration(color: Color(0xFFD32F2F), shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)]), 
                        padding: const EdgeInsets.all(8), 
                        child: const Icon(Icons.close, color: Colors.white, size: 20)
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

  Widget _buildInteractButton() {
    final isNpc = nearbyObject?.type == ObjType.npc;
    return Positioned(
      bottom: 50, right: 50,
      child: GestureDetector(
        onTap: _interact,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          decoration: BoxDecoration(
            color: isNpc ? const Color(0xFF1E88E5) : const Color(0xFF388E3C),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 4))],
          ),
          child: Row(
            children: [
              Icon(isNpc ? Icons.chat_bubble_outline : Icons.pan_tool, color: Colors.white),
              const SizedBox(width: 10),
              Text(isNpc ? 'Talk to Ranger' : tr('clean_up_button'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBoundaryShoreline() {
    return Positioned(
      left: -walkableBoundary - 100, top: -walkableBoundary - 100,
      child: Container(
        width: (walkableBoundary + 100) * 2, height: (walkableBoundary + 100) * 2,
        decoration: BoxDecoration(color: const Color(0xFFB6895B), border: Border.all(color: const Color(0xFF8D6E63), width: 20)),
      ),
    );
  }

  @override
  void dispose() {
    movementTimer?.cancel();
    bgPlayer.stop(); 
    bgPlayer.dispose();
    sfxPlayer.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }
}