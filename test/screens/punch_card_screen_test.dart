import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'dart:async';
import 'package:work_quest/screens/punch_card_screen.dart';
import 'package:work_quest/models/punch_card.dart';
import 'package:work_quest/models/badge_enums.dart';
import 'package:work_quest/providers/punch_card_provider.dart';

void main() {
  group('TC-10: PunchCardScreen（パンチカード画面）', () {
    late DateTime testDate;

    setUpAll(() async {
      // 日本語ロケールを初期化
      await initializeDateFormatting('ja_JP', null);
    });

    setUp(() {
      // テスト用の固定日時（2026年2月3日 月曜日 12:00）
      testDate = DateTime(2026, 2, 3, 12, 0, 0);
    });

    /// テスト用のウィジェットを生成
    Widget createTestWidget(PunchCard punchCard) {
      return ProviderScope(
        overrides: [
          punchCardProvider.overrideWith(
            () => TestPunchCardNotifier(punchCard),
          ),
        ],
        child: const MaterialApp(home: PunchCardScreen()),
      );
    }

    testWidgets('TC-10-01: 画面の基本構成要素が表示される', (WidgetTester tester) async {
      // Arrange
      final punchCard = PunchCard(
        weekStartDate: testDate,
        slots: const [],
        filledCount: 0,
      );

      // Act
      await tester.pumpWidget(createTestWidget(punchCard));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('パンチカード'), findsOneWidget); // AppBarタイトル
      expect(find.text('今週のパンチカード'), findsOneWidget); // ヘッダー
      // 週期間の表示は日本語ロケールに依存するため、部分一致で確認
      expect(find.textContaining('2026/2/3'), findsOneWidget); // 開始日
      expect(find.textContaining('2/9'), findsOneWidget); // 終了日
      expect(find.text('0 / 15 スロット達成'), findsOneWidget); // 進捗
      expect(find.text('獲得ボーナスXP: 0 XP'), findsOneWidget); // ボーナスXP
      expect(find.text('閉じる'), findsOneWidget); // 閉じるボタン
    });

    testWidgets('TC-10-02: 空スロットにボーナスXPが表示される', (WidgetTester tester) async {
      // Arrange
      final punchCard = PunchCard(
        weekStartDate: testDate,
        slots: const [],
        filledCount: 0,
      );

      // Act
      await tester.pumpWidget(createTestWidget(punchCard));
      await tester.pumpAndSettle();

      // Assert - 最初のいくつかのボーナスXP表示を確認
      expect(find.text('200 XP'), findsOneWidget); // 1番目のスロット
      expect(find.text('400 XP'), findsOneWidget); // 2番目のスロット
      expect(find.text('600 XP'), findsOneWidget); // 3番目のスロット
      expect(find.text('5000 XP'), findsOneWidget); // 15番目のスロット
    });

    testWidgets('TC-10-03: バッジが埋まったスロットが正しく表示される', (WidgetTester tester) async {
      // Arrange
      final punchCard = PunchCard(
        weekStartDate: testDate,
        slots: [
          PunchCardSlot(
            badgeId: 'badge-1',
            badgeType: BadgeType.dailyWorker,
            rank: BadgeRank.bronze,
            acquiredDate: testDate,
          ),
          PunchCardSlot(
            badgeId: 'badge-2',
            badgeType: BadgeType.longTime,
            rank: BadgeRank.silver,
            acquiredDate: testDate,
          ),
        ],
        filledCount: 2,
      );

      // Act
      await tester.pumpWidget(createTestWidget(punchCard));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('2 / 15 スロット達成'), findsOneWidget);
      expect(find.text('獲得ボーナスXP: 600 XP'), findsOneWidget); // 200 + 400

      // バッジアイコンが表示されている（Icon widgetとして）
      expect(find.byIcon(Icons.work), findsOneWidget); // dailyWorker
      expect(find.byIcon(Icons.timer), findsOneWidget); // longTime

      // 残りのスロットにはボーナスXPが表示される
      expect(find.text('600 XP'), findsOneWidget); // 3番目のスロット
      expect(find.text('800 XP'), findsOneWidget); // 4番目のスロット
    });

    testWidgets('TC-10-04: 全スロット埋まった状態が正しく表示される', (WidgetTester tester) async {
      // Arrange
      final slots = List.generate(
        15,
        (index) => PunchCardSlot(
          badgeId: 'badge-$index',
          badgeType: BadgeType.values[index % BadgeType.values.length],
          rank: BadgeRank.values[index % BadgeRank.values.length],
          acquiredDate: testDate,
        ),
      );

      final punchCard = PunchCard(
        weekStartDate: testDate,
        slots: slots,
        filledCount: 15,
      );

      // Act
      await tester.pumpWidget(createTestWidget(punchCard));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('15 / 15 スロット達成'), findsOneWidget);

      // 合計ボーナスXP: 200+400+600+800+1000+1200+1500+1800+2100+2500+3000+3500+4000+4500+5000 = 32100
      expect(find.text('獲得ボーナスXP: 32100 XP'), findsOneWidget);

      // 空スロットのボーナスXP表示は存在しない
      expect(find.text('200 XP'), findsNothing);
      expect(find.text('400 XP'), findsNothing);
    });

    testWidgets('TC-10-06: 閉じるボタンでNavigator.popが呼ばれる', (
      WidgetTester tester,
    ) async {
      // Arrange
      final punchCard = PunchCard(
        weekStartDate: testDate,
        slots: const [],
        filledCount: 0,
      );

      // Act
      await tester.pumpWidget(createTestWidget(punchCard));
      await tester.pumpAndSettle();

      // 初期状態でナビゲーションスタックを確認
      expect(find.byType(PunchCardScreen), findsOneWidget);

      // 閉じるボタンまでスクロール（画面外にある可能性があるため）
      final scrollableFinder = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('閉じる'),
        100.0,
        scrollable: scrollableFinder,
      );

      // 閉じるボタンをタップ
      await tester.tap(find.text('閉じる'));
      await tester.pumpAndSettle();

      // Assert - PunchCardScreenが閉じられている
      // MaterialAppのhomeに戻るため、PunchCardScreenは表示されていない
      expect(find.byType(PunchCardScreen), findsNothing);
    });

    testWidgets('TC-10-07: 部分的に埋まったスロットの表示', (WidgetTester tester) async {
      // Arrange
      final punchCard = PunchCard(
        weekStartDate: testDate,
        slots: [
          PunchCardSlot(
            badgeId: 'badge-1',
            badgeType: BadgeType.streak,
            rank: BadgeRank.gold,
            acquiredDate: testDate,
          ),
          PunchCardSlot(
            badgeId: 'badge-2',
            badgeType: BadgeType.marathon,
            rank: BadgeRank.platinum,
            acquiredDate: testDate,
          ),
          PunchCardSlot(
            badgeId: 'badge-3',
            badgeType: BadgeType.nighter,
            rank: BadgeRank.bronze,
            acquiredDate: testDate,
          ),
        ],
        filledCount: 3,
      );

      // Act
      await tester.pumpWidget(createTestWidget(punchCard));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('3 / 15 スロット達成'), findsOneWidget);
      expect(find.text('獲得ボーナスXP: 1200 XP'), findsOneWidget); // 200+400+600

      // バッジアイコン（Material Icons）
      expect(
        find.byIcon(Icons.local_fire_department),
        findsOneWidget,
      ); // streak
      expect(find.byIcon(Icons.run_circle), findsOneWidget); // marathon
      expect(find.byIcon(Icons.nightlight_round), findsOneWidget); // nighter

      // 残りのスロット
      expect(find.text('800 XP'), findsOneWidget); // 4番目
      expect(find.text('1000 XP'), findsOneWidget); // 5番目
    });

    testWidgets('TC-10-08: 全バッジタイプの絵文字が正しく表示される', (WidgetTester tester) async {
      // Arrange
      final punchCard = PunchCard(
        weekStartDate: testDate,
        slots: [
          PunchCardSlot(
            badgeId: 'badge-1',
            badgeType: BadgeType.dailyWorker,
            rank: BadgeRank.bronze,
            acquiredDate: testDate,
          ),
          PunchCardSlot(
            badgeId: 'badge-2',
            badgeType: BadgeType.longTime,
            rank: BadgeRank.bronze,
            acquiredDate: testDate,
          ),
          PunchCardSlot(
            badgeId: 'badge-3',
            badgeType: BadgeType.streak,
            rank: BadgeRank.bronze,
            acquiredDate: testDate,
          ),
          PunchCardSlot(
            badgeId: 'badge-4',
            badgeType: BadgeType.multiTask,
            rank: BadgeRank.bronze,
            acquiredDate: testDate,
          ),
          PunchCardSlot(
            badgeId: 'badge-5',
            badgeType: BadgeType.marathon,
            rank: BadgeRank.bronze,
            acquiredDate: testDate,
          ),
          PunchCardSlot(
            badgeId: 'badge-6',
            badgeType: BadgeType.nighter,
            rank: BadgeRank.bronze,
            acquiredDate: testDate,
          ),
          PunchCardSlot(
            badgeId: 'badge-7',
            badgeType: BadgeType.mornings,
            rank: BadgeRank.bronze,
            acquiredDate: testDate,
          ),
          PunchCardSlot(
            badgeId: 'badge-8',
            badgeType: BadgeType.milestone,
            rank: BadgeRank.bronze,
            acquiredDate: testDate,
          ),
        ],
        filledCount: 8,
      );

      // Act
      await tester.pumpWidget(createTestWidget(punchCard));
      await tester.pumpAndSettle();

      // Assert - 全8種類のバッジアイコンが表示されている
      expect(find.byIcon(Icons.work), findsOneWidget); // dailyWorker
      expect(find.byIcon(Icons.timer), findsOneWidget); // longTime
      expect(
        find.byIcon(Icons.local_fire_department),
        findsOneWidget,
      ); // streak
      expect(find.byIcon(Icons.view_module), findsOneWidget); // multiTask
      expect(find.byIcon(Icons.run_circle), findsOneWidget); // marathon
      expect(find.byIcon(Icons.nightlight_round), findsOneWidget); // nighter
      expect(find.byIcon(Icons.wb_sunny), findsOneWidget); // mornings
      expect(find.byIcon(Icons.emoji_events), findsOneWidget); // milestone
    });

    testWidgets('TC-10-09: 週期間の表示が正しい（異なる日付）', (WidgetTester tester) async {
      // Arrange - 異なる週の月曜日
      final differentWeekStart = DateTime(2026, 2, 10, 0, 0, 0);
      final punchCard = PunchCard(
        weekStartDate: differentWeekStart,
        slots: const [],
        filledCount: 0,
      );

      // Act
      await tester.pumpWidget(createTestWidget(punchCard));
      await tester.pumpAndSettle();

      // Assert - 日本語ロケールに依存するため、部分一致で確認
      expect(find.textContaining('2026/2/10'), findsOneWidget);
      expect(find.textContaining('2/16'), findsOneWidget);
    });

    testWidgets('TC-10-10: ローディング状態が表示される', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            punchCardProvider.overrideWith(() => LoadingPunchCardNotifier()),
          ],
          child: const MaterialApp(home: PunchCardScreen()),
        ),
      );

      // Act - 最初のフレームだけpump（pumpAndSettleを使わない）
      await tester.pump();

      // Assert - ローディングインジケーターが表示されている
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('TC-10-11: エラー状態が表示される', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            punchCardProvider.overrideWith(() => ErrorPunchCardNotifier()),
          ],
          child: const MaterialApp(home: PunchCardScreen()),
        ),
      );

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('パンチカードの読み込みに失敗しました'), findsOneWidget);
    });

    testWidgets('TC-10-12: GridViewのレイアウトが5列×3行', (WidgetTester tester) async {
      // Arrange
      final punchCard = PunchCard(
        weekStartDate: testDate,
        slots: const [],
        filledCount: 0,
      );

      // Act
      await tester.pumpWidget(createTestWidget(punchCard));
      await tester.pumpAndSettle();

      // Assert - GridViewが存在し、15個のアイテムがある
      final gridView = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;

      expect(delegate.crossAxisCount, 5); // 5列
      expect(delegate.childAspectRatio, 1.0); // 正方形
      expect(delegate.crossAxisSpacing, 8.0);
      expect(delegate.mainAxisSpacing, 8.0);

      // 15個のスロットが存在することを確認
      // GridView内のスロットを個別に確認
      expect(find.text('200 XP'), findsOneWidget);
      expect(find.text('400 XP'), findsOneWidget);
      expect(find.text('600 XP'), findsOneWidget);
      expect(find.text('5000 XP'), findsOneWidget);
    });
  });
}

/// テスト用のPunchCardNotifier（正常データ）
class TestPunchCardNotifier extends PunchCardNotifier {
  final PunchCard _punchCard;

  TestPunchCardNotifier(this._punchCard);

  @override
  Future<PunchCard> build() async {
    return _punchCard;
  }
}

/// テスト用のPunchCardNotifier（ローディング状態）
class LoadingPunchCardNotifier extends PunchCardNotifier {
  @override
  Future<PunchCard> build() {
    // 永久に完了しないFutureを返す（Completerを使用）
    final completer = Completer<PunchCard>();
    // completerを完了させないことで、永久にローディング状態を維持
    return completer.future;
  }
}

/// テスト用のPunchCardNotifier（エラー状態）
class ErrorPunchCardNotifier extends PunchCardNotifier {
  @override
  Future<PunchCard> build() async {
    throw Exception('Test error');
  }
}
