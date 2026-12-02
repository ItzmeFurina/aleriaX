import 'package:aleriax/game/quizq.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('buildRandomQuestionSet returns 10 unique questions from the pool', () {
    final pool = List.generate(20, (index) {
      return {
        'question': 'q_$index',
        'choices': ['A', 'B', 'C', 'D'],
        'answer': 0,
      };
    });

    final selected = buildRandomQuestionSet(pool, limit: 10);

    expect(selected.length, 10);
    expect(
      selected.map((question) => question['question']).toSet().length,
      10,
    );
    expect(
      selected.map((question) => question['question'] as String).toSet().intersection(
        pool.map((question) => question['question'] as String).toSet(),
      ).length,
      10,
    );
  });

  test('repeated calls can select a fresh unique subset without duplicating within a set', () {
    final pool = List.generate(20, (index) {
      return {
        'question': 'q_$index',
        'choices': ['A', 'B', 'C', 'D'],
        'answer': 0,
      };
    });

    for (int i = 0; i < 5; i++) {
      final selected = buildRandomQuestionSet(pool, limit: 10);
      expect(selected.length, 10);
      expect(
        selected.map((question) => question['question']).toSet().length,
        10,
      );
    }
  });
}
