import 'package:aleriax/game/sorting_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Sorting screen shows bird identification puzzle UI', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SortingGameScreen(
          moduleId: 2,
          isGuest: true,
          onGameComplete: ({required bool passed, required int score}) {},
        ),
      ),
    );

    expect(find.text('WHO AM I?'), findsOneWidget);
    expect(find.byType(GestureDetector), findsWidgets);
  });
}
