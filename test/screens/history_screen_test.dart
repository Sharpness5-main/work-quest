import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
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
    late DateTime testDate;

    setUp(() {
      // テスト用の基準日付を固定
      testDate = DateTime(2026, 1, 30, 12, 0);

      // テスト用カテゴリ
      testCategories = [
        WorkCategory(
          id: 'cat1',
          name: 'プログラミング',
          createdAt: DateTime(2026, 1, 1),
        ),
        WorkCategory(id: 'cat2', name: '資料作成', createdAt: DateTime(2026, 1, 1)),
      ];

      // テスト用作業記録
      // 注意: timestamp は終了時刻を表す
      // 開始時刻 = timestamp - duration
      testRecords = [
        // 今日の記録1: 08:00-09:00 (1時間)
        // timestamp(終了時刻) = 09:00, duration = 3600秒
        WorkRecord(
          id: 'rec1',
          categoryId: 'cat1',
          duration: 3600, // 1時間
          timestamp: DateTime(
            testDate.year,
            testDate.month,
            testDate.day,
            9,
            0,
          ),
          xpGained: 3600,
          memo: 'テスト作業1',
        ),
        // 今日の記録2: 13:30-14:00 (30分)
        // timestamp(終了時刻) = 14:00, duration = 1800秒
        WorkRecord(
          id: 'rec2',
          categoryId: 'cat2',
          duration: 1800, // 30分
          timestamp: DateTime(
            testDate.year,
            testDate.month,
            testDate.day,
            14,
            0,
          ),
          xpGained: 1800,
        ),
        // 前日の記録: 08:00-10:00 (2時間)
        // timestamp(終了時刻) = 10:00, duration = 7200秒
        WorkRecord(
          id: 'rec3',
          categoryId: 'cat1',
          duration: 7200, // 2時間
          timestamp: DateTime(
            testDate.year,
            testDate.month,
            testDate.day - 1,
            10,
            0,
          ),
          xpGained: 7200,
        ),
      ];
    });

    /// テスト用ウィジェットを作成（initialDateを注入、縦長画面）
    Widget createTestWidget({DateTime? initialDate, Size? size}) {
      return ProviderScope(
        overrides: [
          workRecordsProvider.overrideWith(
            () => _MockWorkRecordsNotifier(initialRecords: testRecords),
          ),
          categoriesProvider.overrideWith(
            () => _MockCategoriesNotifier(initialCategories: testCategories),
          ),
        ],
        child: MaterialApp(
          home: MediaQuery(
            // テスト用に縦長画面を設定
            data: MediaQueryData(size: size ?? const Size(400, 900)),
            child: HistoryScreen(initialDate: initialDate ?? testDate),
          ),
        ),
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
      // コンパクト表示形式：「月間: 3時間30分」
      expect(find.text('月間: 3時間30分'), findsOneWidget);
    });

    testWidgets('選択日の合計作業時間とXPが表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // 1月30日の合計: 3600 + 1800 = 5400秒 = 1時間30分, XP = 5400
      expect(find.text('1月30日'), findsAtLeastNWidgets(1));
      expect(find.text('1時間30分'), findsOneWidget);
      expect(find.text('5400 XP'), findsOneWidget);
    });

    testWidgets('カレンダーが表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // TableCalendarウィジェットが表示されることを確認
      expect(find.byType(TableCalendar<WorkRecord>), findsOneWidget);

      // カレンダーのナビゲーション矢印が表示されることを確認
      expect(find.byIcon(Icons.chevron_left), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsAtLeastNWidgets(1));
    });

    testWidgets('指定日の記録が初期表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // testDate（1月30日）の記録が表示される
      // 少なくとも1件の記録が表示されることを確認
      expect(find.text('プログラミング'), findsAtLeastNWidgets(1));

      // 開始時刻と終了時刻が表示される
      // 記録1: 開始08:00、終了09:00
      expect(find.textContaining('08:00'), findsAtLeastNWidgets(1));
      expect(find.textContaining('09:00'), findsAtLeastNWidgets(1));
    });

    testWidgets('作業時間とXPが正しく表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // 獲得XPの表示
      expect(find.text('獲得XP: 3600'), findsOneWidget);

      // 作業時間の表示（timestamp=終了時刻、開始=終了-duration）
      expect(find.text('08:00 - 09:00 (1時間)'), findsOneWidget);
    });

    testWidgets('メモが表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('メモ: テスト作業1'), findsOneWidget);
    });

    testWidgets('記録がない日を選択すると空メッセージが表示される', (tester) async {
      // 記録のない日（1月1日）を初期日付として指定
      final emptyDate = DateTime(2026, 1, 1, 12, 0);
      await tester.pumpWidget(createTestWidget(initialDate: emptyDate));
      await tester.pumpAndSettle();

      // 空状態のメッセージが表示される
      expect(find.text('1月1日の記録はありません'), findsOneWidget);
    });

    testWidgets('記録が開始時刻順にソートされて表示される', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // 08:00開始の記録と13:30開始の記録が存在することを確認
      final time0800 = find.textContaining('08:00');
      final time1330 = find.textContaining('13:30');
      expect(time0800, findsAtLeastNWidgets(1));
      expect(time1330, findsAtLeastNWidgets(1));

      // 08:00の記録が13:30の記録より上に表示されていることを確認（Y座標が小さい）
      final rect0800 = tester.getTopLeft(time0800.first);
      final rect1330 = tester.getTopLeft(time1330.first);
      expect(
        rect0800.dy,
        lessThan(rect1330.dy),
        reason: '08:00開始の記録が13:30開始の記録より上に表示されるべき',
      );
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
          child: MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(size: Size(400, 900)),
              child: HistoryScreen(initialDate: testDate),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('作業記録の読み込みエラー'), findsOneWidget);
    });
  });
}
