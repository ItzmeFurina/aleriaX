import 'package:aleriax/lesson/lesson_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RestrictiveVideoPlayerController', () {
    test('blocks forward scrubbing before natural completion', () {
      expect(
        RestrictiveVideoPlayerController.shouldBlockForwardScrub(
          currentPosition: const Duration(seconds: 5),
          requestedPosition: const Duration(seconds: 10),
          duration: const Duration(seconds: 20),
        ),
        isTrue,
      );
    });

    test('detects natural completion within a tolerance window', () {
      expect(
        RestrictiveVideoPlayerController.hasNaturallyCompleted(
          currentPosition: const Duration(seconds: 19, milliseconds: 900),
          duration: const Duration(seconds: 20),
        ),
        isTrue,
      );
    });

    test('allows replay and scrubbing once the video has naturally completed', () {
      expect(
        RestrictiveVideoPlayerController.shouldBlockForwardScrub(
          currentPosition: const Duration(seconds: 20),
          requestedPosition: const Duration(seconds: 21),
          duration: const Duration(seconds: 20),
        ),
        isFalse,
      );
    });
  });
}
