import 'package:aleriax/screens/BirdDetailScreen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('preserves the original license text for image sources', () {
    expect(
      BirdImageSource.displayLicense('CC BY-SA 2.0'),
      'CC BY-SA 2.0',
    );

    expect(
      BirdImageSource.displayLicense('CC BY 4.0'),
      'CC BY 4.0',
    );
  });
}
