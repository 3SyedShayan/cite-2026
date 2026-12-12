import 'package:flutter_test/flutter_test.dart';
import 'package:detox/features/core/rewards/domain/level_calculator.dart';

void main() {
  group('LevelCalculator', () {
    test('maps thresholds accurately across levels 1 to 9', () {
      expect(LevelCalculator.fromTotalPoints(0).level, 1);
      expect(LevelCalculator.fromTotalPoints(0).rankTitle, 'Scroll Breaker');

      expect(LevelCalculator.fromTotalPoints(99).level, 1);
      expect(LevelCalculator.fromTotalPoints(100).level, 2);
      expect(LevelCalculator.fromTotalPoints(100).rankTitle, 'Focus Seeker');

      expect(LevelCalculator.fromTotalPoints(250).level, 3);
      expect(LevelCalculator.fromTotalPoints(500).level, 4);
      expect(LevelCalculator.fromTotalPoints(850).level, 5);
      expect(LevelCalculator.fromTotalPoints(1300).level, 6);
      expect(LevelCalculator.fromTotalPoints(1850).level, 7);
      expect(LevelCalculator.fromTotalPoints(1850).rankTitle, 'Flow Master');

      expect(LevelCalculator.fromTotalPoints(2500).level, 8);
      expect(LevelCalculator.fromTotalPoints(2500).rankTitle, 'Grand Scholar');
      expect(LevelCalculator.fromTotalPoints(3150).level, 9);
    });

    test('computes xpIntoLevel, xpRequiredForLevel, and progress ratio', () {
      final info = LevelCalculator.fromTotalPoints(175);
      expect(info.level, 2);
      expect(info.xpIntoLevel, 75);
      expect(info.xpRequiredForLevel, 150);
      expect(info.xpRemaining, 75);
      expect(info.progress, closeTo(0.5, 0.001));
    });

    test('clamps negative points safely to level 1', () {
      final info = LevelCalculator.fromTotalPoints(-50);
      expect(info.level, 1);
      expect(info.totalPoints, 0);
      expect(info.progress, 0.0);
    });
  });
}
