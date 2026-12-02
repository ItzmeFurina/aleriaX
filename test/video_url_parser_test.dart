import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

void main() {
  test('YouTube URLs should resolve to a valid video ID', () {
    expect(
      YoutubePlayer.convertUrlToId(
        'https://youtu.be/hu-EvhAPp44?si=Honr0C5dLtUvoCtN',
      ),
      'hu-EvhAPp44',
    );

    expect(
      YoutubePlayer.convertUrlToId(
        'https://www.youtube.com/watch?v=abcd1234EFG',
      ),
      'abcd1234EFG',
    );
  });

  test('Direct media URLs should not be treated as YouTube links', () {
    expect(
      YoutubePlayer.convertUrlToId(
        'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      ),
      isNull,
    );
  });
}
