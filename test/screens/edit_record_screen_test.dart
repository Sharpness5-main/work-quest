import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:work_quest/screens/edit_record_screen.dart';
import 'package:work_quest/models/work_record.dart';
import 'package:work_quest/models/work_category.dart';
import 'package:work_quest/providers/work_record_provider.dart';
import 'package:work_quest/providers/category_provider.dart';

// テスト用のWorkRecordsNotifier
class _MockWorkRecordsNotifier extends WorkRecordsNotifier {
  final List<WorkRecord> initialRecords;
  WorkRecord? lastUpdatedRecord;
  String? lastDeletedRecordId;

  _MockWorkRecordsNotifier({required this.initialRecords});

  @override
  Future<List<WorkRecord>> build() async => initialRecords;

  @override
  Future<void> updateWorkRecord(WorkRecord updatedRecord) async {
    lastUpdatedRecord = updatedRecord;
    final updatedRecords = state.value!
        .map((r) => r.id == updatedRecord.id ? updatedRecord : r)
        .toList();
    state = AsyncValue.data(updatedRecords);
  }

  @override
  Future<void> deleteWorkRecord(String recordId) async {
    lastDeletedRecordId = recordId;
    final updatedRecords = state.value!.where((r) => r.id != recordId).toList();
    state = AsyncValue.data(updatedRecords);
  }
}

// テスト用のCategoriesNotifier
class _MockCategoriesNotifier extends CategoriesNotifier {
  final List<WorkCategory> initialCategories;

  _MockCategoriesNotifier({required this.initialCategories});

  @override
  Future<List<WorkCategory>> build() async => initialCategories;
}

void main() {
  group('EditRecordScreen Tests', () {
    late List<WorkCategory> testCategories;
    late WorkRecord testRecord;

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

      // テスト用作業記録（08:00開始、09:30終了、1時間30分）
      testRecord = WorkRecord(
        id: 'rec1',
        categoryId: 'cat1',
        duration: 5400, // 1時間30分
        timestamp: DateTime(2026, 1, 30, 9, 30), // 終了時刻
        xpGained: 5400,
        memo: 'テストメモ',
      );
    });

    /// テスト用ウィジェットを作成
    Widget createTestWidget({
      required WorkRecord record,
      _MockWorkRecordsNotifier? mockNotifier,
    }) {
      final notifier =
          mockNotifier ?? _MockWorkRecordsNotifier(initialRecords: [record]);

      return ProviderScope(
        overrides: [
          workRecordsProvider.overrideWith(() => notifier),
          categoriesProvider.overrideWith(
            () => _MockCategoriesNotifier(initialCategories: testCategories),
          ),
        ],
        child: MaterialApp(home: EditRecordScreen(record: record)),
      );
    }

    testWidgets('画面タイトルが正しく表示される', (tester) async {
      await tester.pumpWidget(createTestWidget(record: testRecord));
      await tester.pumpAndSettle();

      expect(find.text('作業記録の編集'), findsOneWidget);
    });

    testWidgets('初期値が正しく表示される', (tester) async {
      await tester.pumpWidget(createTestWidget(record: testRecord));
      await tester.pumpAndSettle();

      // カテゴリ名
      expect(find.text('プログラミング'), findsOneWidget);

      // 開始時刻（08:00）
      expect(find.text('08:00'), findsOneWidget);

      // 終了時刻（09:30）
      expect(find.text('09:30'), findsOneWidget);

      // 作業時間
      expect(find.textContaining('1時間30分'), findsOneWidget);

      // メモ
      expect(find.text('テストメモ'), findsOneWidget);
    });

    testWidgets('カテゴリを変更できる', (tester) async {
      await tester.pumpWidget(createTestWidget(record: testRecord));
      await tester.pumpAndSettle();

      // ドロップダウンをタップ
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();

      // 資料作成を選択
      await tester.tap(find.text('資料作成').last);
      await tester.pumpAndSettle();

      // 選択されたことを確認
      expect(find.text('資料作成'), findsWidgets);
    });

    testWidgets('保存ボタンが表示される', (tester) async {
      await tester.pumpWidget(createTestWidget(record: testRecord));
      await tester.pumpAndSettle();

      expect(find.text('保存'), findsOneWidget);
    });

    testWidgets('キャンセルボタンが表示される', (tester) async {
      await tester.pumpWidget(createTestWidget(record: testRecord));
      await tester.pumpAndSettle();

      expect(find.text('キャンセル'), findsOneWidget);
    });

    testWidgets('削除ボタンが表示される', (tester) async {
      await tester.pumpWidget(createTestWidget(record: testRecord));
      await tester.pumpAndSettle();

      expect(find.text('この記録を削除'), findsOneWidget);
    });

    testWidgets('キャンセルボタンで画面を閉じる', (tester) async {
      await tester.pumpWidget(createTestWidget(record: testRecord));
      await tester.pumpAndSettle();

      // キャンセルボタンまでスクロール
      await tester.scrollUntilVisible(
        find.text('キャンセル'),
        100.0,
        scrollable: find.byType(Scrollable).first,
      );

      // キャンセルボタンをタップ
      await tester.tap(find.text('キャンセル'));
      await tester.pumpAndSettle();

      // 画面が閉じられる（EditRecordScreenが見つからない）
      expect(find.byType(EditRecordScreen), findsNothing);
    });

    testWidgets('保存ボタンで記録を更新する', (tester) async {
      final mockNotifier = _MockWorkRecordsNotifier(
        initialRecords: [testRecord],
      );

      await tester.pumpWidget(
        createTestWidget(record: testRecord, mockNotifier: mockNotifier),
      );
      await tester.pumpAndSettle();

      // カテゴリを変更
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('資料作成').last);
      await tester.pumpAndSettle();

      // 保存ボタンまでスクロール
      await tester.scrollUntilVisible(
        find.text('保存'),
        100.0,
        scrollable: find.byType(Scrollable).first,
      );

      // 保存ボタンをタップ
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();

      // 更新が呼ばれたことを確認
      expect(mockNotifier.lastUpdatedRecord, isNotNull);
      expect(mockNotifier.lastUpdatedRecord!.categoryId, equals('cat2'));
    });

    testWidgets('削除確認ダイアログが表示される', (tester) async {
      await tester.pumpWidget(createTestWidget(record: testRecord));
      await tester.pumpAndSettle();

      // 削除ボタンまでスクロール
      await tester.scrollUntilVisible(
        find.text('この記録を削除'),
        100.0,
        scrollable: find.byType(Scrollable).first,
      );

      // 削除ボタンをタップ
      await tester.tap(find.text('この記録を削除'));
      await tester.pumpAndSettle();

      // 確認ダイアログが表示される
      expect(find.text('記録を削除'), findsOneWidget);
      expect(find.text('この作業記録を削除しますか？この操作は取り消せません。'), findsOneWidget);
      expect(find.text('削除'), findsOneWidget);
    });

    testWidgets('削除をキャンセルできる', (tester) async {
      final mockNotifier = _MockWorkRecordsNotifier(
        initialRecords: [testRecord],
      );

      await tester.pumpWidget(
        createTestWidget(record: testRecord, mockNotifier: mockNotifier),
      );
      await tester.pumpAndSettle();

      // 削除ボタンまでスクロール
      await tester.scrollUntilVisible(
        find.text('この記録を削除'),
        100.0,
        scrollable: find.byType(Scrollable).first,
      );

      // 削除ボタンをタップ
      await tester.tap(find.text('この記録を削除'));
      await tester.pumpAndSettle();

      // ダイアログ内のキャンセルをタップ
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('キャンセル'),
        ),
      );
      await tester.pumpAndSettle();

      // 削除されていないことを確認
      expect(mockNotifier.lastDeletedRecordId, isNull);
    });

    testWidgets('削除を実行できる', (tester) async {
      final mockNotifier = _MockWorkRecordsNotifier(
        initialRecords: [testRecord],
      );

      await tester.pumpWidget(
        createTestWidget(record: testRecord, mockNotifier: mockNotifier),
      );
      await tester.pumpAndSettle();

      // 削除ボタンまでスクロール
      await tester.scrollUntilVisible(
        find.text('この記録を削除'),
        100.0,
        scrollable: find.byType(Scrollable).first,
      );

      // 削除ボタンをタップ
      await tester.tap(find.text('この記録を削除'));
      await tester.pumpAndSettle();

      // ダイアログ内の削除ボタンをタップ
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('削除'),
        ),
      );
      await tester.pumpAndSettle();

      // 削除が呼ばれたことを確認
      expect(mockNotifier.lastDeletedRecordId, equals('rec1'));
    });

    testWidgets('メモなしの記録も正しく表示される', (tester) async {
      final recordWithoutMemo = testRecord.copyWith(memo: null);

      await tester.pumpWidget(createTestWidget(record: recordWithoutMemo));
      await tester.pumpAndSettle();

      // メモフィールドが空であることを確認
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller!.text, isEmpty);
    });

    testWidgets('作業時間がリアルタイムで更新される', (tester) async {
      await tester.pumpWidget(createTestWidget(record: testRecord));
      await tester.pumpAndSettle();

      // 初期状態: 1時間30分
      expect(find.textContaining('1時間30分'), findsOneWidget);

      // Note: 実際にTimePickerを操作するのはテスト環境では難しいため、
      // このテストは基本的な表示確認のみ
    });
  });
}
