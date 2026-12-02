import 'package:video_player/video_player.dart';

class RestrictiveVideoPlayerController extends VideoPlayerController {
  RestrictiveVideoPlayerController.asset(String assetPath) : super.asset(assetPath);

  static bool hasNaturallyCompleted({
    required Duration currentPosition,
    required Duration duration,
    Duration tolerance = const Duration(milliseconds: 250),
  }) {
    if (duration <= Duration.zero) {
      return false;
    }

    return currentPosition + tolerance >= duration;
  }

  static bool shouldBlockForwardScrub({
    required Duration currentPosition,
    required Duration requestedPosition,
    required Duration duration,
    Duration tolerance = const Duration(milliseconds: 250),
  }) {
    if (requestedPosition <= currentPosition) {
      return false;
    }

    if (duration <= Duration.zero) {
      return false;
    }

    return currentPosition + tolerance < duration;
  }

  @override
  Future<void> seekTo(Duration position) async {
    final currentPosition = value.position;
    final duration = value.duration;

    // Keep the scrub bar visible for progress display, but block user-driven
    // forward scrubbing while the video is still playing. This prevents a user
    // from dragging the bar to the end and falsely marking the lesson complete.
    final shouldBlock = shouldBlockForwardScrub(
      currentPosition: currentPosition,
      requestedPosition: position,
      duration: duration,
    );

    if (shouldBlock) {
      return super.seekTo(currentPosition);
    }

    return super.seekTo(position);
  }
}

class LessonData {
  final int moduleId;
  final String titleKey;
  final String descriptionKey;
  final String videoPath;
  final List<String> ecoTipsKeys;

  LessonData({
    required this.moduleId,
    required this.titleKey,
    required this.descriptionKey,
    required this.videoPath,
    required this.ecoTipsKeys,
  });
}

// Aleria X - Mt. Palay-Palay DENR Lessons
final List<LessonData> denrLessons = [
  LessonData(
    moduleId: 1,
    titleKey: "lesson_1_title",
    descriptionKey: "lesson_1_description",
    videoPath: "assets/mp4/Module1.mp4",
    ecoTipsKeys: [
      "lesson_1_eco_tip_1",
      "lesson_1_eco_tip_2",
      "lesson_1_eco_tip_3",
      "lesson_1_eco_tip_4",
      "lesson_1_eco_tip_5",
    ],
  ),
  LessonData(
    moduleId: 2,
    titleKey: "lesson_2_title",
    descriptionKey: "lesson_2_description",
    videoPath: "assets/mp4/Module2.mp4",
    ecoTipsKeys: [
      "lesson_2_eco_tip_1",
      "lesson_2_eco_tip_2",
      "lesson_2_eco_tip_3",
      "lesson_2_eco_tip_4",
      "lesson_2_eco_tip_5",
    ],
  ),
  LessonData(
    moduleId: 3,
    titleKey: "lesson_3_title",
    descriptionKey: "lesson_3_description",
    videoPath: "assets/mp4/Module3.mp4",
    ecoTipsKeys: [
      "lesson_3_eco_tip_1",
      "lesson_3_eco_tip_2",
      "lesson_3_eco_tip_3",
      "lesson_3_eco_tip_4",
      "lesson_3_eco_tip_5",
    ],
  ),
  LessonData(
    moduleId: 4,
    titleKey: "lesson_4_title",
    descriptionKey: "lesson_4_description",
    videoPath: "assets/mp4/Module4.mp4",
    ecoTipsKeys: [
      "lesson_4_eco_tip_1",
      "lesson_4_eco_tip_2",
      "lesson_4_eco_tip_3",
      "lesson_4_eco_tip_4",
      "lesson_4_eco_tip_5",
    ],
  ),
];
