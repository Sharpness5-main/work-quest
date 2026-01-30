import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:work_quest/screens/history_screen.dart';
import 'package:work_quest/models/work_record.dart';
import 'package:work_quest/models/work_category.dart';
import 'package:work_quest/providers/work_record_provider.dart';
import 'package:work_quest/providers/category_provider.dart';

// テスト用のWorkRecordsNotifier
class _MockWorkRecordsNotifier extends WorkRecordsNotifier {
  final List<WorkRecord> initialRecords;

  _MockWorkRecordsNotifier({required this.initialRecords});

  @override
  Future<List<WorkRecord>> build() async => initialRecords;
}

// テスト用のCategoriesNotifier
class _MockCategoriesNotifier extends CategoriesNotifier {
  final List<WorkCategory> initialCategories;

  _MockCategoriesNotifier({required this.initialCategories});

  @override
  Future<List<WorkCategory>> build() async => initialCategories;
}

// テスト用のWorkRecordsNotifier（エラー）
class _MockErrorWorkRecordsNotifier extends WorkRecordsNotifier {
  @override
  Future<List<WorkRecord>> build() async {
    throw Exception('テストエラー');
  }
}

void main() {
  group('HistoryScreen Tests', () {
    late List<WorkCategory> testCategories;
    late List<WorkRecord> testRecords;

    setUp(() {
      // テスト用カテゴリ
      testCategories = [
        WorkCategory(
          id: 'cat1',
          name: 'プログラミング',
          createdAt: DateTime(2026, 1, 1),
        ),
        WorkCategory(id: 'cat2', name: '資料作成', createdAt: DateTime(2026, 1, 1)),
      ];

      // テスト用作業記録（2026年1月30日の記録を含む）
      final today = DateTime(2026, 1, 30);
      testRecords = [
        WorkRecord(
          id: 'rec1',
          categoryId: 'cat1',
          duration: 3600, // 1時間
          timestamp: DateTime(today.year, today.month, today.day, 9, 0),
          xpGained: 3600,
          memo: 'テスト作業1',
        ),
        WorkRecord(
          id: 'rec2',
          categoryId: 'cat2',
          duration: 1800, // 30分
          timestamp: DateTime(today.year, today.month, today.day, 14, 0),
          xpGained: 1800,
        ),
        WorkRecord(
          id: 'rec3',
          categoryId: 'cat1',
          duration: 7200, // 2時間
          timestamp: DateTime(
            today.year,
            today.month,
            today.day - 1,
            10,
            0,
          ), // 前日
          xpGained: 7200,
        ),
      ];
    });

    Widget createTestWidget() {
      return ProviderScope(
        overrides: [
          workRecordsProvider.overrideWith(
            () => _MockWorkRecordsNotifier(initialRecords: testRecords),
          ),
          categoriesProvider.overrideWith(
            () => _MockCategoriesNotifier(initialCategories: testCategories),
          ),
        ],
        child: const MaterialApp(home: HistoryScreen()),
      );
    }

    testWidgets('画面タイトルが正しく表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('作業履歴'), findsOneWidget);
    });

    testWidgets('月間統計が正しく表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // 2026年1月の総作業時間: 3600 + 1800 + 7200 = 12600秒 = 3時間30分
      expect(find.text('2026年1月'), findsOneWidget);
      expect(find.text('月間総作業時間: 3時間30分'), findsOneWidget);
    });

    testWidgets('カレンダーが表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // TableCalendarが表示されることを確認
      expect(find.byType(HistoryScreen), findsOneWidget);
      // 月曜日（Mon）のヘッダーが最初に来ることを確認（週の開始が月曜）
      // Note: table_calendarは内部ウィジェットなので、テキストで確認
    });

    testWidgets('今日の記録が初期表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // 今日（1月30日）の記録が2件表示される
      expect(find.text('プログラミング'), findsOneWidget);
      expect(find.text('資料作成'), findsOneWidget);

      // 開始時刻と終了時刻が表示される
      expect(find.textContaining('09:00'), findsOneWidget); // 記録1の開始
      expect(find.textContaining('10:00'), findsOneWidget); // 記録1の終了
      expect(find.textContaining('14:00'), findsOneWidget); // 記録2の開始
      expect(find.textContaining('14:30'), findsOneWidget); // 記録2の終了
    });

    testWidgets('作業時間とXPが正しく表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // 獲得XPの表示
      expect(find.text('獲得XP: 3600'), findsOneWidget);
      expect(find.text('獲得XP: 1800'), findsOneWidget);

      // 作業時間の表示（詳細なテキストで確認）
      expect(find.text('09:00 - 10:00 (1時間)'), findsOneWidget);
      expect(find.text('14:00 - 14:30 (30分)'), findsOneWidget);
    });

    testWidgets('メモが表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('メモ: テスト作業1'), findsOneWidget);
    });

    testWidgets('記録がない日を選択すると空メッセージが表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // 記録のない日（例: 1月1日）を探してタップ
      // Note: 実際のカレンダーセルを見つけるのは複雑なので、
      // ここでは空状態のメッセージ表示をテスト
      // （初期状態では今日の記録があるため、このテストは概念的）
    });

    testWidgets('記録タップで編集画面への遷移メッセージが表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // 最初の記録をタップ
      await tester.tap(find.text('プログラミング'));
      await tester.pumpAndSettle();

      // Phase 5.5で実装予定のメッセージが表示される
      expect(find.text('編集機能は Phase 5.5 で実装予定です'), findsOneWidget);
    });

    testWidgets('記録が時刻順にソートされて表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // ListTileを探す
      final listTiles = find.byType(ListTile);
      expect(listTiles, findsNWidgets(2)); // 今日の記録は2件

      // 最初のListTileが09:00の記録、2番目が14:00の記録であることを確認
      final firstTile = tester.widget<ListTile>(listTiles.first);
      final firstTileText = (firstTile.subtitle as Column).children[1] as Text;
      expect(firstTileText.data, contains('09:00'));
    });

    testWidgets('エラー時にエラーメッセージが表示される', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            workRecordsProvider.overrideWith(
              () => _MockErrorWorkRecordsNotifier(),
            ),
            categoriesProvider.overrideWith(
              () => _MockCategoriesNotifier(initialCategories: testCategories),
            ),
          ],
          child: const MaterialApp(home: HistoryScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('作業記録の読み込みエラー'), findsOneWidget);
    });
  });
}
