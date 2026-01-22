import 'package:flutter_test/flutter_test.dart';
import 'package:work_quest/controllers/badge_manager.dart';
import 'package:work_quest/models/badge_enums.dart';

void main() {
  group('BadgeManager', () {
    late BadgeManager badgeManager;

    setUp(() {
      badgeManager = BadgeManager();
    });

    group('checkDailyWorker', () {
      test('10分以上かつ初回判定 → バッジ獲得', () {
        final badge = badgeManager.checkDailyWorker(600, true);
        expect(badge, isNotNull);
        expect(badge!.type, equals(BadgeType.dailyWorker));
        expect(badge.rank, equals(BadgeRank.bronze));
      });

      test('10分以上だが初回でない → バッジなし', () {
        final badge = badgeManager.checkDailyWorker(600, false);
        expect(badge, isNull);
      });
    });

    group('checkLongTime', () {
      test('30分（1800秒）→ 銅ランク獲得', () {
        final badge = badgeManager.checkLongTime(1800);
        expect(badge, isNotNull);
        expect(badge!.type, equals(BadgeType.longTime));
        expect(badge.rank, equals(BadgeRank.bronze));
      });

      test('60分（3600秒）→ 銀ランク獲得', () {
        final badge = badgeManager.checkLongTime(3600);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.silver));
      });

      test('120分（7200秒）→ 金ランク獲得', () {
        final badge = badgeManager.checkLongTime(7200);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.gold));
      });

      test('240分（14400秒）→ プラチナランク獲得', () {
        final badge = badgeManager.checkLongTime(14400);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.platinum));
      });
    });

    group('checkStreak', () {
      test('3日ストリーク → 銅ランク', () {
        final badge = badgeManager.checkStreak(3);
        expect(badge, isNotNull);
        expect(badge!.type, equals(BadgeType.streak));
        expect(badge.rank, equals(BadgeRank.bronze));
      });

      test('7日ストリーク → 銀ランク', () {
        final badge = badgeManager.checkStreak(7);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.silver));
      });

      test('10日ストリーク → 金ランク', () {
        final badge = badgeManager.checkStreak(10);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.gold));
      });

      test('21日ストリーク → プラチナランク', () {
        final badge = badgeManager.checkStreak(21);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.platinum));
      });

      test('1日ストリーク → バッジなし', () {
        final badge = badgeManager.checkStreak(1);
        expect(badge, isNull);
      });
    });

    group('checkMultiTask', () {
      test('2種類 → 銅ランク', () {
        final badge = badgeManager.checkMultiTask(2);
        expect(badge, isNotNull);
        expect(badge!.type, equals(BadgeType.multiTask));
        expect(badge.rank, equals(BadgeRank.bronze));
      });

      test('3種類 → 銀ランク', () {
        final badge = badgeManager.checkMultiTask(3);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.silver));
      });

      test('4種類 → 金ランク', () {
        final badge = badgeManager.checkMultiTask(4);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.gold));
      });

      test('5種類 → プラチナランク', () {
        final badge = badgeManager.checkMultiTask(5);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.platinum));
      });
    });

    group('checkMarathon', () {
      test('120分（7200秒） → 銅ランク', () {
        final badge = badgeManager.checkMarathon(7200);
        expect(badge, isNotNull);
        expect(badge!.type, equals(BadgeType.marathon));
        expect(badge.rank, equals(BadgeRank.bronze));
      });

      test('240分（14400秒） → 銀ランク', () {
        final badge = badgeManager.checkMarathon(14400);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.silver));
      });

      test('480分（28800秒） → 金ランク', () {
        final badge = badgeManager.checkMarathon(28800);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.gold));
      });

      test('600分（36000秒） → プラチナランク', () {
        final badge = badgeManager.checkMarathon(36000);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.platinum));
      });
    });

    group('checkNighter', () {
      test('20時開始＋10分以上 → バッジ獲得', () {
        final timestamp = DateTime(2026, 1, 20, 20, 0);
        final badge = badgeManager.checkNighter(timestamp, 600);
        expect(badge, isNotNull);
        expect(badge!.type, equals(BadgeType.nighter));
        expect(badge.rank, equals(BadgeRank.bronze));
      });

      test('19時開始 → バッジなし', () {
        final timestamp = DateTime(2026, 1, 20, 19, 0);
        final badge = badgeManager.checkNighter(timestamp, 600);
        expect(badge, isNull);
      });

      test('10分未満 → バッジなし', () {
        final timestamp = DateTime(2026, 1, 20, 20, 0);
        final badge = badgeManager.checkNighter(timestamp, 300);
        expect(badge, isNull);
      });
    });

    group('checkMornings', () {
      test('5時開始＋10分以上 → バッジ獲得', () {
        final timestamp = DateTime(2026, 1, 20, 5, 0);
        final badge = badgeManager.checkMornings(timestamp, 600);
        expect(badge, isNotNull);
        expect(badge!.type, equals(BadgeType.mornings));
        expect(badge.rank, equals(BadgeRank.bronze));
      });

      test('4時開始 → バッジなし', () {
        final timestamp = DateTime(2026, 1, 20, 4, 0);
        final badge = badgeManager.checkMornings(timestamp, 600);
        expect(badge, isNull);
      });

      test('10分未満 → バッジなし', () {
        final timestamp = DateTime(2026, 1, 20, 5, 0);
        final badge = badgeManager.checkMornings(timestamp, 300);
        expect(badge, isNull);
      });
    });

    group('checkMilestone', () {
      test('50時間（180000秒） → 銅ランク', () {
        final badge = badgeManager.checkMilestone(180000);
        expect(badge, isNotNull);
        expect(badge!.type, equals(BadgeType.milestone));
        expect(badge.rank, equals(BadgeRank.bronze));
      });

      test('250時間（900000秒） → 銀ランク', () {
        final badge = badgeManager.checkMilestone(900000);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.silver));
      });

      test('550時間（1980000秒） → 金ランク', () {
        final badge = badgeManager.checkMilestone(1980000);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.gold));
      });

      test('1000時間（3600000秒） → プラチナランク', () {
        final badge = badgeManager.checkMilestone(3600000);
        expect(badge, isNotNull);
        expect(badge!.rank, equals(BadgeRank.platinum));
      });
    });

    group('evaluateAllBadges', () {
      test('複数バッジ同時獲得 → すべてのバッジをリスト', () {
        final now = DateTime.now();
        final badges = badgeManager.evaluateAllBadges(
          duration: 1800, // 30分 → LongTime銅
          dailyTotalTime: 7200, // 120分 → Marathon銅
          consecutiveDays: 3, // 3日 → Streak銅
          categoryCountToday: 2, // 2種類 → MultiTask銅
          totalWorkTime: 180000, // 50h → Milestone銅
          lastWorkTimestamp: now.copyWith(hour: 20),
          firstWorkTimestamp: now.copyWith(hour: 5),
          isFirstTodayCheck: true, // DailyWorker銅
          lastWorkDuration: 600,
          firstWorkDuration: 600,
        );
        expect(badges.length, greaterThan(1));
      });

      test('条件を満たさない → バッジなし', () {
        final now = DateTime.now();
        final badges = badgeManager.evaluateAllBadges(
          duration: 300, // 5分 → LongTime対象外
          dailyTotalTime: 300, // 5分 → Marathon対象外
          consecutiveDays: 1, // 1日 → Streak対象外
          categoryCountToday: 1, // 1種類 → MultiTask対象外
          totalWorkTime: 100, // 小数 → Milestone対象外
          lastWorkTimestamp: DateTime.now().copyWith(hour: 10),
          firstWorkTimestamp: DateTime.now().copyWith(hour: 10),
          isFirstTodayCheck: true, // DailyWorker対象外（10分未満）
          lastWorkDuration: 300,
          firstWorkDuration: 300,
        );
        expect(badges.length, equals(0));
      });

      test('LongTime単独 → 1つのバッジ', () {
        final now = DateTime.now();
        final badges = badgeManager.evaluateAllBadges(
          duration: 3600, // 60分 → LongTime銀
          dailyTotalTime: 300,
          consecutiveDays: 1,
          categoryCountToday: 1,
          totalWorkTime: 100,
          lastWorkTimestamp: DateTime.now().copyWith(hour: 10),
          firstWorkTimestamp: DateTime.now().copyWith(hour: 10),
          isFirstTodayCheck: false,
          lastWorkDuration: 300,
          firstWorkDuration: 300,
        );
        expect(badges.length, equals(1));
        expect(badges[0].type, equals(BadgeType.longTime));
      });

      test('Nighter と Mornings 同時判定', () {
        final date = DateTime(2026, 1, 20);
        final badges = badgeManager.evaluateAllBadges(
          duration: 600,
          dailyTotalTime: 1200,
          consecutiveDays: 1,
          categoryCountToday: 1,
          totalWorkTime: 100,
          lastWorkTimestamp: date.copyWith(hour: 20),
          firstWorkTimestamp: date.copyWith(hour: 5),
          isFirstTodayCheck: true,
          lastWorkDuration: 600,
          firstWorkDuration: 600,
        );
        final types = badges.map((b) => b.type).toList();
        expect(types, contains(BadgeType.nighter));
        expect(types, contains(BadgeType.mornings));
      });

      test('DailyWorker + Nighter + Mornings（初回10分以上） → 複数バッジ', () {
        final now = DateTime.now();
        final badges = badgeManager.evaluateAllBadges(
          duration: 600, // 10分
          dailyTotalTime: 600,
          consecutiveDays: 1,
          categoryCountToday: 1,
          totalWorkTime: 100,
          lastWorkTimestamp: DateTime.now().copyWith(hour: 20), // 20時
          firstWorkTimestamp: DateTime.now().copyWith(hour: 5), // 5時
          isFirstTodayCheck: true,
          lastWorkDuration: 600,
          firstWorkDuration: 600,
        );
        expect(badges.length, greaterThan(1));
        final types = badges.map((b) => b.type).toList();
        expect(types, contains(BadgeType.dailyWorker));
        expect(types, contains(BadgeType.nighter));
        expect(types, contains(BadgeType.mornings));
      });
    });

    group('入力値検証', () {
      test('checkLongTime: 負の duration でエラー', () {
        expect(() => badgeManager.checkLongTime(-1), throwsArgumentError);
      });

      test('checkStreak: 負の consecutiveDays でエラー', () {
        expect(() => badgeManager.checkStreak(-1), throwsArgumentError);
      });

      test('checkMultiTask: 負の categoryCount でエラー', () {
        expect(() => badgeManager.checkMultiTask(-1), throwsArgumentError);
      });

      test('checkMarathon: 負の totalDailyTime でエラー', () {
        expect(() => badgeManager.checkMarathon(-1), throwsArgumentError);
      });

      test('checkNighter: 負の lastWorkDuration でエラー', () {
        final timestamp = DateTime.now();
        expect(
          () => badgeManager.checkNighter(timestamp, -1),
          throwsArgumentError,
        );
      });

      test('checkMilestone: 負の totalWorkTime でエラー', () {
        expect(() => badgeManager.checkMilestone(-1), throwsArgumentError);
      });

      test('checkMornings: 負の firstWorkDuration でエラー', () {
        final timestamp = DateTime.now();
        expect(
          () => badgeManager.checkMornings(timestamp, -1),
          throwsArgumentError,
        );
      });

      test('checkDailyWorker: 負の dailyTotalTime でエラー', () {
        expect(
          () => badgeManager.checkDailyWorker(-1, true),
          throwsArgumentError,
        );
      });
    });
  });
}
