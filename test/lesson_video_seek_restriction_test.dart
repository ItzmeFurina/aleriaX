import 'package:flutter_test/flutter_test.dart';
import 'package:aleriax/lesson/lesson_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('forward seek requests are ignored before playback reaches the current position', () async {
    final controller = RestrictiveVideoPlayerController.asset('assets/mp4/Module1.mp4');

    await expectLater(controller.seekTo(const Duration(seconds: 10)), completes);
    expect(controller.value.position, Duration.zero);

    await controller.dispose();
  });
}
