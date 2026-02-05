import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:work_quest/screens/result_screen.dart';
import 'package:work_quest/providers/timer_provider.dart';
import 'package:work_quest/providers/user_progress_provider.dart';
import 'package:work_quest/providers/badge_provider.dart';
import 'package:work_quest/providers/punch_card_provider.dart';
import 'package:work_quest/providers/work_record_provider.dart';
import 'package:work_quest/models/user_progress.dart';
import 'package:work_quest/models/badge.dart' as app_models;
import 'package:work_quest/models/badge_enums.dart';
import 'package:work_quest/models/punch_card.dart';
import 'package:work_quest/models/work_record.dart';

void main() {
  group('ResultScreen Widget Tests', () {
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
    });

    /// デフォルトのUserProgress
    UserProgress createDefaultProgress({
      int xp = 500,
      int level = 1,
      int consecutiveDays = 0,
      int totalWorkTime = 0,
    }) {
      return UserProgress(
        xp: xp,
        level: level,
        consecutiveDays: consecutiveDays,
        totalWorkTime: totalWorkTime,
        lastWorkDate: DateTime.now().subtract(const Duration(days: 1)),
      );
    }

    /// デフォルトのPunchCard
    PunchCard createDefaultPunchCard({int filledCount = 0}) {
      return PunchCard(
        weekStartDate: DateTime.now(),
        slots: [],
        filledCount: filledCount,
      );
    }

    /// デフォルトのResultScreenParams
    ResultScreenParams createDefaultParams({
      String categoryId = 'cat1',
      String categoryName = 'プログラミング',
      int durationSeconds = 1800, // 30分
      DateTime? startTime,
      DateTime? endTime,
    }) {
      final end = endTime ?? DateTime.now();
      final start =
          startTime ?? end.subtract(Duration(seconds: durationSeconds));
      return ResultScreenParams(
        categoryId: categoryId,
        categoryName: categoryName,
        durationSeconds: durationSeconds,
        startTime: start,
        endTime: end,
      );
    }

    /// テスト用のMaterialAppでラップしたResultScreenを作成
    Widget createTestableWidget({
      ResultScreenParams? params,
      UserProgress? userProgress,
      List<app_models.Badge>? badges,
      PunchCard? punchCard,
      List<WorkRecord>? workRecords,
    }) {
      return ProviderScope(
        overrides: [
          timerProvider.overrideWith(() => _MockTimerNotifier()),
          userProgressProvider.overrideWith(
            () => _MockUserProgressNotifier(
              progress: userProgress ?? createDefaultProgress(),
            ),
          ),
          badgesProvider.overrideWith(
            () => _MockBadgesNotifier(badges: badges ?? []),
          ),
          punchCardProvider.overrideWith(
            () => _MockPunchCardNotifier(
              punchCard: punchCard ?? createDefaultPunchCard(),
            ),
          ),
          workRecordsProvider.overrideWith(
            () => _MockWorkRecordsNotifier(records: workRecords ?? []),
          ),
        ],
        child: MaterialApp(
          home: ResultScreen(params: params ?? createDefaultParams()),
        ),
      );
    }

    group('Initial Display Tests', () {
      testWidgets('should display app bar with 作業結果 title', (tester) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        expect(find.text('作業結果'), findsOneWidget);
      });

      testWidgets('should display completion message with checkmark', (
        tester,
      ) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        expect(find.text('お疲れ様でした！'), findsOneWidget);
        expect(find.byIcon(Icons.check_box), findsOneWidget);
      });

      testWidgets('should display work category name', (tester) async {
        await tester.pumpWidget(
          createTestableWidget(
            params: createDefaultParams(categoryName: 'テストカテゴリ'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('作業内容: '), findsOneWidget);
        expect(find.text('テストカテゴリ'), findsOneWidget);
      });

      testWidgets('should display work duration in HH:MM:SS format', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestableWidget(
            params: createDefaultParams(durationSeconds: 3661), // 1:01:01
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('作業時間: '), findsOneWidget);
        expect(find.text('01:01:01'), findsOneWidget);
      });

      testWidgets('should display duration correctly for 30 minutes', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestableWidget(
            params: createDefaultParams(durationSeconds: 1800), // 30分
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('00:30:00'), findsOneWidget);
      });
    });

    group('XP Breakdown Tests', () {
      testWidgets('should display base XP label', (tester) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        expect(find.text('基本XP:'), findsOneWidget);
      });

      testWidgets('should display total XP label', (tester) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        expect(find.text('合計:'), findsOneWidget);
      });

      testWidgets('should calculate base XP as duration * 1', (tester) async {
        await tester.pumpWidget(
          createTestableWidget(
            params: createDefaultParams(durationSeconds: 1800), // 30分 = 1800秒
          ),
        );
        await tester.pumpAndSettle();

        // 基本XP: 1800 XP (1秒 = 1XP)
        expect(find.text('+1,800 XP'), findsWidgets);
      });
    });

    group('Button Tests', () {
      testWidgets('should display close button after auto-save completes', (
        tester,
      ) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        // 自動保存が完了すると「閉じる」ボタンが表示される
        expect(find.text('閉じる'), findsOneWidget);
        final closeButtonFinder = find.widgetWithText(ElevatedButton, '閉じる');
        expect(closeButtonFinder, findsOneWidget);

        final closeButton = tester.widget<ElevatedButton>(closeButtonFinder);
        expect(closeButton.onPressed, isNotNull);
      });

      testWidgets('should not have back button in app bar', (tester) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        // AppBarにBackButtonがないことを確認
        expect(find.byType(BackButton), findsNothing);
      });
    });

    group('Progress Info Tests', () {
      testWidgets('should display level and XP info', (tester) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        // 「Level」と「あと:」が含まれるテキストを確認
        expect(find.textContaining('Level'), findsWidgets);
        expect(find.textContaining('あと:'), findsOneWidget);
      });

      testWidgets('should display progress bar', (tester) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        expect(find.byType(LinearProgressIndicator), findsOneWidget);
      });
    });

    group('Level Up Display Tests', () {
      testWidgets('should display level up message when level increases', (
        tester,
      ) async {
        // XPが少ない状態から大量のXPを獲得してレベルアップ
        // level 1 -> level 2 requires ~1000 XP
        await tester.pumpWidget(
          createTestableWidget(
            userProgress: createDefaultProgress(xp: 900, level: 1),
            params: createDefaultParams(durationSeconds: 3600), // 1時間 = 3600 XP
          ),
        );
        await tester.pumpAndSettle();

        // レベルアップメッセージが表示される
        expect(find.textContaining('Level UP!'), findsOneWidget);
      });
    });

    group('Badge Display Tests', () {
      testWidgets('should not show badge bonus when no badges earned', (
        tester,
      ) async {
        // 10分未満でバッジ獲得条件を満たさない
        await tester.pumpWidget(
          createTestableWidget(
            params: createDefaultParams(durationSeconds: 300), // 5分
          ),
        );
        await tester.pumpAndSettle();

        // バッジボーナスの行が表示されない
        expect(find.text('バッジボーナス:'), findsNothing);
      });

      testWidgets('should show badge bonus when daily worker badge earned', (
        tester,
      ) async {
        // 10分以上でデイリーワーカーバッジ獲得
        await tester.pumpWidget(
          createTestableWidget(
            params: createDefaultParams(durationSeconds: 600), // 10分
          ),
        );
        await tester.pumpAndSettle();

        // バッジボーナスの行が表示される
        expect(find.text('バッジボーナス:'), findsOneWidget);
      });

      testWidgets(
        'should display long time badge when duration >= 30 minutes',
        (tester) async {
          await tester.pumpWidget(
            createTestableWidget(
              params: createDefaultParams(durationSeconds: 1800), // 30分
            ),
          );
          await tester.pumpAndSettle();

          // ロングタイムバッジのアイコンが表示される
          expect(find.byIcon(Icons.timer), findsWidgets);
        },
      );
    });

    group('Color and Style Tests', () {
      testWidgets('should use primary color (0xFF287DFF) for app bar', (
        tester,
      ) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        final appBar = tester.widget<AppBar>(find.byType(AppBar));
        expect(appBar.backgroundColor, equals(const Color(0xFF287DFF)));
      });

      testWidgets('should use accent color (0xFFFF9800) for level up message', (
        tester,
      ) async {
        // レベルアップが発生する条件
        await tester.pumpWidget(
          createTestableWidget(
            userProgress: createDefaultProgress(xp: 900, level: 1),
            params: createDefaultParams(durationSeconds: 3600),
          ),
        );
        await tester.pumpAndSettle();

        // レベルアップテキストを見つけて色を確認
        final levelUpFinder = find.textContaining('Level UP!');
        if (levelUpFinder.evaluate().isNotEmpty) {
          final textWidget = tester.widget<Text>(levelUpFinder);
          expect(textWidget.style?.color, equals(const Color(0xFFFF9800)));
        }
      });
    });

    group('Font Tests', () {
      testWidgets('should use MaruMonica font for Japanese text', (
        tester,
      ) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        final completionTextFinder = find.text('お疲れ様でした！');
        final textWidget = tester.widget<Text>(completionTextFinder);
        expect(textWidget.style?.fontFamily, equals('MaruMonica'));
      });

      testWidgets('should use HeadUpDaisy font for timer display', (
        tester,
      ) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        final timerTextFinder = find.text('00:30:00');
        final textWidget = tester.widget<Text>(timerTextFinder);
        expect(textWidget.style?.fontFamily, equals('HeadUpDaisy'));
      });
    });
  });
}

/// テスト用のモックTimerNotifier
class _MockTimerNotifier extends TimerNotifier {
  @override
  TimerState build() => const TimerState();

  @override
  void startTimer({String? categoryId}) {}

  @override
  void stopTimer() {}

  @override
  void resetTimer() {}
}

/// テスト用のモックUserProgressNotifier
class _MockUserProgressNotifier extends UserProgressNotifier {
  final UserProgress progress;

  _MockUserProgressNotifier({required this.progress});

  @override
  Future<UserProgress> build() async => progress;

  @override
  Future<void> updateProgress(UserProgress updatedProgress) async {
    state = AsyncValue.data(updatedProgress);
  }

  @override
  Future<void> addXp(int xpToAdd) async {
    final current = state.value!;
    state = AsyncValue.data(current.copyWith(xp: current.xp + xpToAdd));
  }

  @override
  Future<void> addWorkTime(int timeToAdd) async {
    final current = state.value!;
    state = AsyncValue.data(
      current.copyWith(totalWorkTime: current.totalWorkTime + timeToAdd),
    );
  }

  @override
  Future<void> updateStreak(int consecutiveDays, DateTime lastWorkDate) async {
    final current = state.value!;
    state = AsyncValue.data(
      current.copyWith(
        consecutiveDays: consecutiveDays,
        lastWorkDate: lastWorkDate,
      ),
    );
  }

  @override
  Future<void> levelUp(int newLevel) async {
    final current = state.value!;
    state = AsyncValue.data(current.copyWith(level: newLevel));
  }
}

/// テスト用のモックBadgesNotifier
class _MockBadgesNotifier extends BadgesNotifier {
  final List<app_models.Badge> badges;

  _MockBadgesNotifier({required this.badges});

  @override
  Future<List<app_models.Badge>> build() async => badges;

  @override
  Future<void> addBadge(app_models.Badge badge) async {
    final current = state.value ?? [];
    state = AsyncValue.data([...current, badge]);
  }

  @override
  Future<void> updateBadgeCount(BadgeType type, BadgeRank rank) async {
    // テスト用の簡易実装
    final current = state.value ?? [];
    final existingBadge = current.where((b) => b.type == type).firstOrNull;
    if (existingBadge != null) {
      final updated = existingBadge.copyWith(
        acquiredCount: existingBadge.acquiredCount + 1,
      );
      state = AsyncValue.data([
        ...current.where((b) => b.type != type),
        updated,
      ]);
    } else {
      final newBadge = app_models.Badge(
        id: '${DateTime.now().millisecondsSinceEpoch}_$type',
        type: type,
        rank: rank,
        acquiredDate: DateTime.now(),
        acquiredCount: 1,
      );
      state = AsyncValue.data([...current, newBadge]);
    }
  }
}

/// テスト用のモックPunchCardNotifier
class _MockPunchCardNotifier extends PunchCardNotifier {
  final PunchCard punchCard;

  _MockPunchCardNotifier({required this.punchCard});

  @override
  Future<PunchCard> build() async => punchCard;

  @override
  Future<Map<String, dynamic>> addBadgeToPunchCard(
    app_models.Badge badge,
  ) async {
    final current = state.value!;
    if (current.filledCount >= 15) {
      return {'success': false, 'slotIndex': null, 'bonusXp': 0};
    }

    final newSlot = PunchCardSlot(
      badgeId: badge.id,
      badgeType: badge.type,
      rank: badge.rank,
      acquiredDate: badge.acquiredDate,
    );

    final updatedCard = current.copyWith(
      slots: [...current.slots, newSlot],
      filledCount: current.filledCount + 1,
    );
    state = AsyncValue.data(updatedCard);

    return {'success': true, 'slotIndex': current.filledCount, 'bonusXp': 200};
  }
}

/// テスト用のモックWorkRecordsNotifier
class _MockWorkRecordsNotifier extends WorkRecordsNotifier {
  final List<WorkRecord> records;

  _MockWorkRecordsNotifier({required this.records});

  @override
  Future<List<WorkRecord>> build() async => records;

  @override
  Future<void> addWorkRecord(WorkRecord record) async {
    final current = state.value ?? [];
    state = AsyncValue.data([...current, record]);
  }

  @override
  Future<void> deleteWorkRecord(String id) async {
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((r) => r.id != id).toList());
  }

  @override
  Future<void> updateWorkRecord(WorkRecord record) async {
    final current = state.value ?? [];
    state = AsyncValue.data([
      ...current.where((r) => r.id != record.id),
      record,
    ]);
  }
}
