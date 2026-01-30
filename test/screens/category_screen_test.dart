import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_quest/screens/category_screen.dart';
import 'package:work_quest/models/work_category.dart';
import 'dart:convert';

void main() {
  group('CategoryScreen Tests', () {
    /// テスト用のWidgetをビルド
    Widget buildTestWidget(List<WorkCategory> categories) {
      final categoriesJson = json.encode(
        categories.map((c) => c.toJson()).toList(),
      );

      SharedPreferences.setMockInitialValues({'categories': categoriesJson});

      return const ProviderScope(child: MaterialApp(home: CategoryScreen()));
    }

    /// テスト用のWidgetをビルド（デフォルトカテゴリなし）
    Widget buildTestWidgetEmpty() {
      SharedPreferences.setMockInitialValues({
        'categories': '[]', // 明示的に空リストを設定してデフォルト作成を回避
      });

      return const ProviderScope(child: MaterialApp(home: CategoryScreen()));
    }

    testWidgets('should display app bar with title', (tester) async {
      await tester.pumpWidget(buildTestWidgetEmpty());
      await tester.pumpAndSettle();

      expect(find.text('作業内容管理'), findsOneWidget);
    });

    testWidgets('should display category list', (tester) async {
      final categories = [
        WorkCategory(id: '1', name: '仕事', createdAt: DateTime(2026, 1, 1)),
        WorkCategory(id: '2', name: '勉強', createdAt: DateTime(2026, 1, 2)),
      ];

      await tester.pumpWidget(buildTestWidget(categories));
      await tester.pumpAndSettle();

      expect(find.text('仕事'), findsOneWidget);
      expect(find.text('勉強'), findsOneWidget);
      // Icons.close (削除ボタン) は2つのカテゴリに対して2つ
      // 実際には他にも似たアイコンが表示される可能性があるため、少なくとも2つあることを確認
      expect(find.byIcon(Icons.close), findsAtLeastNWidgets(2));
    });

    testWidgets('should display default categories on first load', (
      tester,
    ) async {
      // デフォルトカテゴリが自動作成される
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: CategoryScreen())),
      );
      await tester.pumpAndSettle();

      // デフォルトカテゴリが表示されること確認
      expect(find.text('仕事'), findsOneWidget);
      expect(find.text('勉強'), findsOneWidget);
      expect(find.text('運動'), findsOneWidget);
      expect(find.text('趣味'), findsOneWidget);
      expect(find.text('その他'), findsOneWidget);
    });

    testWidgets('should display add section with input field and button', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidgetEmpty());
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('追加'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('should show error when adding empty category name', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidgetEmpty());
      await tester.pumpAndSettle();

      // 追加ボタンをタップ（空のまま）
      await tester.tap(find.text('追加'));
      await tester.pumpAndSettle();

      expect(find.text('カテゴリ名を入力してください'), findsOneWidget);
    });

    testWidgets('should add new category', (tester) async {
      await tester.pumpWidget(buildTestWidgetEmpty());
      await tester.pumpAndSettle();

      // テキスト入力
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
    });

    testWidgets('should show error when adding duplicate category', (
      tester,
    ) async {
      final categories = [
        WorkCategory(id: '1', name: '仕事', createdAt: DateTime(2026, 1, 1)),
      ];

      await tester.pumpWidget(buildTestWidget(categories));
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

      await tester.pumpWidget(buildTestWidget(categories));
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

      await tester.pumpWidget(buildTestWidget(categories));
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

      await tester.pumpWidget(buildTestWidget(categories));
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
      await tester.pumpWidget(buildTestWidgetEmpty());
      await tester.pumpAndSettle();

      // スペース付きのテキストを入力
      await tester.enterText(find.byType(TextField), '  運動  ');
      await tester.pumpAndSettle();

      // 追加ボタンをタップ
      await tester.tap(find.text('追加'));
      await tester.pumpAndSettle();

      // トリム後の名前で成功メッセージが表示されることを確認
      expect(find.text('「運動」を追加しました'), findsOneWidget);
    });

    testWidgets('should submit on text field done action', (tester) async {
      await tester.pumpWidget(buildTestWidgetEmpty());
      await tester.pumpAndSettle();

      // テキスト入力
      await tester.enterText(find.byType(TextField), '趣味');
      await tester.pumpAndSettle();

      // Enterキーを押す（testTextInput.receiveAction）
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      // 成功メッセージを確認
      expect(find.text('「趣味」を追加しました'), findsOneWidget);
    });

    testWidgets('should display work icon for each category', (tester) async {
      final categories = [
        WorkCategory(id: '1', name: '仕事', createdAt: DateTime(2026, 1, 1)),
        WorkCategory(id: '2', name: '勉強', createdAt: DateTime(2026, 1, 2)),
      ];

      await tester.pumpWidget(buildTestWidget(categories));
      await tester.pumpAndSettle();

      // 各カテゴリにワークアイコンが表示される
      expect(find.byIcon(Icons.work), findsAtLeastNWidgets(2));
    });
  });
}
