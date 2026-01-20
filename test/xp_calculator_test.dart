import 'package:flutter_test/flutter_test.dart';
import 'package:work_quest/controllers/xp_calculator.dart';

void main() {
  group('XPCalculator', () {
    late XPCalculator calculator;

    setUp(() {
      calculator = XPCalculator();
    });

    group('calculateBaseXp', () {
      test('1秒 = 1XP', () {
        expect(calculator.calculateBaseXp(1), equals(1));
      });

      test('60秒 = 60XP', () {
        expect(calculator.calculateBaseXp(60), equals(60));
      });

      test('1800秒（30分） = 1800XP', () {
        expect(calculator.calculateBaseXp(1800), equals(1800));
      });

      test('3600秒（1時間） = 3600XP', () {
        expect(calculator.calculateBaseXp(3600), equals(3600));
      });

      test('0秒 = 0XP', () {
        expect(calculator.calculateBaseXp(0), equals(0));
      });
    });

    group('calculateNextLevelXp', () {
      test('Lv0は0XP', () {
        expect(calculator.calculateNextLevelXp(0), equals(0));
      });

      test('Lv1は1000XP', () {
        expect(calculator.calculateNextLevelXp(1), equals(1000));
      });

      test('Lv2は2828XP', () {
        // 2^1.5 × 1000 = 2.828... × 1000 = 2828.427... ≈ 2828
        expect(calculator.calculateNextLevelXp(2), equals(2828));
      });

      test('Lv3は5196XP', () {
        // 3^1.5 × 1000 = 5.196... × 1000 = 5196.152... ≈ 5196
        expect(calculator.calculateNextLevelXp(3), equals(5196));
      });

      test('Lv10は31623XP', () {
        // 10^1.5 × 1000 = 31.622... × 1000 = 31622.776... ≈ 31623
        expect(calculator.calculateNextLevelXp(10), equals(31623));
      });

      test('Lv20は89443XP', () {
        // 20^1.5 × 1000 = 89.442... × 1000 = 89442.719... ≈ 89443
        expect(calculator.calculateNextLevelXp(20), equals(89443));
      });

      test('Lv30は164317XP', () {
        // 30^1.5 × 1000 = 164.316... × 1000 = 164316.767... ≈ 164317
        expect(calculator.calculateNextLevelXp(30), equals(164317));
      });
    });

    group('getCurrentLevel', () {
      test('0XPはLv0', () {
        expect(calculator.getCurrentLevel(0), equals(0));
      });

      test('999XPはLv0', () {
        // Lv1に必要な1000XPより少ないため
        expect(calculator.getCurrentLevel(999), equals(0));
      });

      test('1000XPはLv1', () {
        // Lv1に必要なちょうど1000XP
        expect(calculator.getCurrentLevel(1000), equals(1));
      });

      test('2827XPはLv1', () {
        // Lv2に必要な2828XPより少ないため
        expect(calculator.getCurrentLevel(2827), equals(1));
      });

      test('2828XPはLv2', () {
        // Lv2に必要なちょうど2828XP
        expect(calculator.getCurrentLevel(2828), equals(2));
      });

      test('5195XPはLv2', () {
        // Lv3に必要な5196XPより少ないため
        expect(calculator.getCurrentLevel(5195), equals(2));
      });

      test('5196XPはLv3', () {
        // Lv3に必要なちょうど5196XP
        expect(calculator.getCurrentLevel(5196), equals(3));
      });

      test('31622XPはLv9', () {
        // Lv10に必要な31623XPより少ないため
        expect(calculator.getCurrentLevel(31622), equals(9));
      });

      test('31623XPはLv10', () {
        // Lv10に必要なちょうど31623XP
        expect(calculator.getCurrentLevel(31623), equals(10));
      });

      test('100000XPは高レベル', () {
        // 高い累積XPであればそれに対応するレベルが返される
        int level = calculator.getCurrentLevel(100000);
        expect(level, greaterThan(20));
      });

      test('レベルは単調増加', () {
        // 累積XPが増えるとレベルも増える
        int level1 = calculator.getCurrentLevel(1000);
        int level2 = calculator.getCurrentLevel(3000);
        int level3 = calculator.getCurrentLevel(6000);
        expect(level1, lessThan(level2));
        expect(level2, lessThan(level3));
      });
    });

    group('整合性テスト', () {
      test('計算したレベルの必要XP未満では1つ下のレベル', () {
        // あるレベルに必要なXP未満であれば、1つ下のレベルが返される
        for (int level = 1; level <= 20; level++) {
          int requiredXp = calculator.calculateNextLevelXp(level);
          int currentLevel = calculator.getCurrentLevel(requiredXp - 1);
          expect(
            currentLevel,
            equals(level - 1),
            reason:
                'Lv$levelに必要な${requiredXp}XPより1少ない${requiredXp - 1}XPでLv${level - 1}になるべき',
          );
        }
      });

      test('計算したレベルの必要XP以上では当該レベル', () {
        // あるレベルに必要なXP以上であれば、そのレベルが返される
        for (int level = 1; level <= 20; level++) {
          int requiredXp = calculator.calculateNextLevelXp(level);
          int currentLevel = calculator.getCurrentLevel(requiredXp);
          expect(
            currentLevel,
            equals(level),
            reason: 'Lv$levelに必要な${requiredXp}XPならLv$levelになるべき',
          );
        }
      });
    });

    group('入力値検証', () {
      test('calculateBaseXp: 負の値でArgumentErrorを投げる', () {
        expect(() => calculator.calculateBaseXp(-1), throwsArgumentError);
      });

      test('calculateNextLevelXp: 負の値でArgumentErrorを投げる', () {
        expect(() => calculator.calculateNextLevelXp(-1), throwsArgumentError);
      });

      test('getCurrentLevel: 負の値でArgumentErrorを投げる', () {
        expect(() => calculator.getCurrentLevel(-1), throwsArgumentError);
      });
    });
  });
}
