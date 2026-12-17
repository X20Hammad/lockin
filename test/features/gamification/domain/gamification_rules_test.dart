// Tests for deterministic XP and level calculations.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/features/gamification/domain/gamification_rules.dart';

void main() {
  test('levels consume cumulative XP thresholds', () {
    expect(GamificationRules.levelForXp(0), 1);
    expect(GamificationRules.levelForXp(99), 1);
    expect(GamificationRules.levelForXp(100), 2);
    expect(GamificationRules.xpIntoLevel(250), 150);
  });

  test('XP rule values remain meaningful and non-negative', () {
    expect(GamificationRules.taskCompletionXp, greaterThan(0));
    expect(GamificationRules.habitCompletionXp, greaterThan(0));
    expect(GamificationRules.focusCompletionXp, greaterThan(0));
  });
}
