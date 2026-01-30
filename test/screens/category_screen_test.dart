import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_quest/screens/category_screen.dart';
import 'package:work_quest/models/work_category.dart';
import 'package:work_quest/providers/category_provider.dart';

// テスト用のCategoriesNotifier
class _MockCategoriesNotifier extends CategoriesNotifier {
  final List<WorkCategory> initialCategories;

  _MockCategoriesNotifier({required this.initialCategories});

  @override
  Future<List<WorkCategory>> build() async => initialCategories;

  @override
  Future<void> addCategory(WorkCategory category) async {
    final current = state.value ?? [];
    state = AsyncValue.data([...current, category]);
  }

  @override
  Future<void> deleteCategory(String id) async {
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((c) => c.id != id).toList());
  }
}

void main() {
  group('CategoryScreen Tests', () {
    /// テスト用のWidgetをビルド（デフォルトカテゴリなし）
    Widget buildTestWidget({List<WorkCategory> categories = const []}) {
      return ProviderScope(
        overrides: [
          categoriesProvider.overrideWith(
            () => _MockCategoriesNotifier(initialCategories: categories),
          ),
        ],
        child: const MaterialApp(home: CategoryScreen()),
      );
    }

    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('should display app bar with title', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('作業内容管理'), findsOneWidget);
    });

    testWidgets('should display category list', (tester) async {
      final categories = [
        WorkCategory(id: '1', name: '仕事', createdAt: DateTime(2026, 1, 1)),
        WorkCategory(id: '2', name: '勉強', createdAt: DateTime(2026, 1, 2)),
      ];

      await tester.pumpWidget(buildTestWidget(categories: categories));
      await tester.pumpAndSettle();

      expect(find.text('仕事'), findsOneWidget);
      expect(find.text('勉強'), findsOneWidget);
      // Icons.close (削除ボタン) は2つのカテゴリに対して2つ
      expect(find.byIcon(Icons.close), findsAtLeastNWidgets(2));
    });

    testWidgets('should display add section with input field and button', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // テキストフィールドが存在することを確認
      expect(find.byType(TextField), findsOneWidget);

      // 追加ボタンが存在することを確認
      expect(find.text('追加'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('should display empty state when no categories', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // 空の状態メッセージを確認
      expect(find.text('カテゴリがありません'), findsOneWidget);
      expect(find.text('下のフォームから追加できます'), findsOneWidget);
    });

    testWidgets(
      'should add a category when text is entered and button tapped',
      (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        // テキストを入力
        await tester.enterText(find.byType(TextField), '英語の勉強');
        await tester.pumpAndSettle();

        // 追加ボタンをタップ
        await tester.tap(find.text('追加'));
        await tester.pumpAndSettle();

        // 成功メッセージを確認
        expect(find.text('「英語の勉強」を追加しました'), findsOneWidget);

        // カテゴリが追加されたことを確認
        expect(find.text('英語の勉強'), findsOneWidget);

        // 入力欄がクリアされることを確認
        final textField = tester.widget<TextField>(find.byType(TextField));
        expect(textField.controller?.text, isEmpty);
      },
    );

    testWidgets('should show error when adding duplicate category', (
      tester,
    ) async {
      final categories = [
        WorkCategory(id: '1', name: '仕事', createdAt: DateTime(2026, 1, 1)),
      ];

      await tester.pumpWidget(buildTestWidget(categories: categories));
      await tester.pumpAndSettle();

      // 既存のカテゴリ名を入力
      await tester.enterText(find.byType(TextField), '仕事');
      await tester.pumpAndSettle();

      // 追加ボタンをタップ
      await tester.tap(find.text('追加'));
      await tester.pumpAndSettle();

      expect(find.text('同じ名前のカテゴリが既に存在します'), findsOneWidget);
    });

    testWidgets('should show delete confirmation dialog', (tester) async {
      final categories = [
        WorkCategory(id: '1', name: '仕事', createdAt: DateTime(2026, 1, 1)),
      ];

      await tester.pumpWidget(buildTestWidget(categories: categories));
      await tester.pumpAndSettle();

      // 削除ボタンをタップ
      await tester.tap(find.byIcon(Icons.close).first);
      await tester.pumpAndSettle();

      // ダイアログが表示されることを確認
      expect(find.text('削除確認'), findsOneWidget);
      expect(find.text('「仕事」を削除しますか？'), findsOneWidget);
      expect(find.text('キャンセル'), findsOneWidget);
      expect(find.text('削除'), findsAtLeastNWidgets(1));
    });

    testWidgets('should cancel deletion', (tester) async {
      final categories = [
        WorkCategory(id: '1', name: '仕事', createdAt: DateTime(2026, 1, 1)),
      ];

      await tester.pumpWidget(buildTestWidget(categories: categories));
      await tester.pumpAndSettle();

      // 削除ボタンをタップ
      await tester.tap(find.byIcon(Icons.close).first);
      await tester.pumpAndSettle();

      // キャンセルボタンをタップ
      await tester.tap(find.text('キャンセル'));
      await tester.pumpAndSettle();

      // ダイアログが閉じることを確認
      expect(find.text('削除確認'), findsNothing);

      // カテゴリが残っていることを確認
      expect(find.text('仕事'), findsOneWidget);
    });

    testWidgets('should delete category on confirmation', (tester) async {
      final categories = [
        WorkCategory(id: '1', name: '仕事', createdAt: DateTime(2026, 1, 1)),
        WorkCategory(id: '2', name: '勉強', createdAt: DateTime(2026, 1, 2)),
      ];

      await tester.pumpWidget(buildTestWidget(categories: categories));
      await tester.pumpAndSettle();

      // 削除ボタンをタップ
      await tester.tap(find.byIcon(Icons.close).first);
      await tester.pumpAndSettle();

      // 削除確認
      await tester.tap(find.text('削除').last);
      await tester.pumpAndSettle();

      // 成功メッセージを確認
      expect(find.text('「仕事」を削除しました'), findsOneWidget);
    });

    testWidgets('should trim whitespace from category name', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // スペース付きのテキストを入力
      await tester.enterText(find.byType(TextField), '  プログラミング  ');
      await tester.pumpAndSettle();

      // 追加ボタンをタップ
      await tester.tap(find.text('追加'));
      await tester.pumpAndSettle();

      // トリムされた名前で保存されることを確認
      expect(find.text('「プログラミング」を追加しました'), findsOneWidget);
      expect(find.text('プログラミング'), findsOneWidget);
    });

    testWidgets('should show error when adding empty category', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // 空のテキストで追加しようとする
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pumpAndSettle();

      // 追加ボタンをタップ
      await tester.tap(find.text('追加'));
      await tester.pumpAndSettle();

      expect(find.text('カテゴリ名を入力してください'), findsOneWidget);
    });

    testWidgets('should submit on text field done action', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // テキストを入力
      await tester.enterText(find.byType(TextField), '料理');
      await tester.pumpAndSettle();

      // Enterキーを押す（testTextInput.receiveAction）
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      // 成功メッセージを確認
      expect(find.text('「料理」を追加しました'), findsOneWidget);
    });

    testWidgets('should display work icon for each category', (tester) async {
      final categories = [
        WorkCategory(id: '1', name: '仕事', createdAt: DateTime(2026, 1, 1)),
        WorkCategory(id: '2', name: '勉強', createdAt: DateTime(2026, 1, 2)),
      ];

      await tester.pumpWidget(buildTestWidget(categories: categories));
      await tester.pumpAndSettle();

      // 各カテゴリにワークアイコンが表示される
      expect(find.byIcon(Icons.work), findsAtLeastNWidgets(2));
    });
  });
}
