import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:work_quest/screens/progress_screen.dart';
import 'package:work_quest/models/user_progress.dart';
import 'package:work_quest/models/work_record.dart';
import 'package:work_quest/models/work_category.dart';
import 'package:work_quest/models/badge.dart' as badge_model;
import 'package:work_quest/models/badge_enums.dart';
import 'package:work_quest/providers/user_progress_provider.dart';
import 'package:work_quest/providers/work_record_provider.dart';
import 'package:work_quest/providers/category_provider.dart';
import 'package:work_quest/providers/badge_provider.dart';

void main() {
  group('TC-09: ProgressScreen Tests', () {
    late UserProgress testProgress;
    late List<WorkRecord> testRecords;
    late List<WorkCategory> testCategories;
    late List<badge_model.Badge> testBadges;
    late DateTime now;

    setUp(() {
      // 固定日時を使用（フレーク防止）
      now = DateTime(2026, 2, 2, 12, 0, 0); // 2026年2月2日 12:00:00

      testProgress = UserProgress(
        xp: 6000, // レベル3(5196XP)からレベル4(8000XP)の間
        level: 3,
        consecutiveDays: 5,
        totalWorkTime: 36000, // 10時間
        lastWorkDate: now, // 今日
      );

      testCategories = [
        WorkCategory(
          id: 'cat1',
          name: 'プログラミング',
          createdAt: now.subtract(const Duration(days: 30)),
        ),
        WorkCategory(
          id: 'cat2',
          name: '読書',
          createdAt: now.subtract(const Duration(days: 30)),
        ),
        WorkCategory(
          id: 'cat3',
          name: '運動',
          createdAt: now.subtract(const Duration(days: 30)),
        ),
      ];

      testRecords = [
        // 今月のレコード
        WorkRecord(
          id: 'rec1',
          categoryId: 'cat1',
          duration: 7200, // 2時間
          timestamp: DateTime(now.year, now.month, 1),
          xpGained: 240,
        ),
        WorkRecord(
          id: 'rec2',
          categoryId: 'cat1',
          duration: 3600, // 1時間
          timestamp: DateTime(now.year, now.month, 2),
          xpGained: 120,
        ),
        WorkRecord(
          id: 'rec3',
          categoryId: 'cat2',
          duration: 5400, // 1.5時間
          timestamp: DateTime(now.year, now.month, 3),
          xpGained: 180,
        ),
        WorkRecord(
          id: 'rec4',
          categoryId: 'cat3',
          duration: 1800, // 0.5時間
          timestamp: DateTime(now.year, now.month, 4),
          xpGained: 60,
        ),
        // 先月のレコード
        WorkRecord(
          id: 'rec5',
          categoryId: 'cat1',
          duration: 3600,
          timestamp: DateTime(now.year, now.month - 1, 15),
          xpGained: 120,
        ),
      ];

      testBadges = [
        badge_model.Badge(
          id: 'badge1',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.bronze,
          acquiredDate: now.subtract(const Duration(days: 10)),
          acquiredCount: 1,
        ),
        badge_model.Badge(
          id: 'badge2',
          type: BadgeType.dailyWorker,
          rank: BadgeRank.silver,
          acquiredDate: now.subtract(const Duration(days: 5)),
          acquiredCount: 1,
        ),
        badge_model.Badge(
          id: 'badge3',
          type: BadgeType.longTime,
          rank: BadgeRank.bronze,
          acquiredDate: now.subtract(const Duration(days: 3)),
          acquiredCount: 1,
        ),
        badge_model.Badge(
          id: 'badge4',
          type: BadgeType.streak,
          rank: BadgeRank.gold,
          acquiredDate: now.subtract(const Duration(days: 1)),
          acquiredCount: 1,
        ),
      ];
    });

    Widget buildTestWidget() {
      return ProviderScope(
        overrides: [
          userProgressProvider.overrideWith(
            () => _TestUserProgressNotifier(testProgress),
          ),
          workRecordsProvider.overrideWith(
            () => _TestWorkRecordsNotifier(testRecords),
          ),
          categoriesProvider.overrideWith(
            () => _TestCategoriesNotifier(testCategories),
          ),
          badgesProvider.overrideWith(() => _TestBadgesNotifier(testBadges)),
        ],
        child: const MaterialApp(home: ProgressScreen()),
      );
    }

    testWidgets('TC-09-01: レベル・XP表示が正しいこと', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // レベル表示
      expect(find.text('Level 3'), findsOneWidget);

      // XP表示（現在のXP/次のレベルまでのXP）
      // レベル3: 6000XP、次のレベル4に必要なXP: 4^1.5 * 1000 = 8000
      expect(find.textContaining('6,000'), findsOneWidget);
      expect(find.textContaining('8,000'), findsOneWidget);

      // プログレスバーが表示されている
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      // パーセンテージ表示
      expect(find.textContaining('%'), findsOneWidget);

      // 「次のレベルまで」の表示
      expect(find.text('次のレベルまで'), findsOneWidget);
      // 残り2000 XP (8000 - 6000)
      expect(find.textContaining('2,000'), findsOneWidget);
    });

    testWidgets('TC-09-02: プログレスバーが正しく計算されていること', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final progressBar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      // レベル3では、レベル3に必要なXP = 3^1.5 * 1000 = 5196XPからスタート
      // レベル4に必要なXP = 4^1.5 * 1000 = 8000XP
      // 現在6000XPなので、(6000-5196)/(8000-5196) = 804/2804 ≈ 0.286
      expect(progressBar.value, closeTo(0.286, 0.01));
    });

    testWidgets('TC-09-03: 総作業時間が正しく表示されること', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // recordsから再計算: 7200 + 3600 + 5400 + 1800 + 3600 = 21600秒 = 6時間
      // Note: progress.totalWorkTimeではなく、全レコードの合計から計算
      expect(find.text('6時間'), findsOneWidget);
    });

    testWidgets('TC-09-04: 連続作業日数が正しく表示されること', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('5日連続'), findsOneWidget);
    });

    testWidgets('TC-09-05: 今月の作業時間が正しく計算されること', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // 今月: 7200 + 3600 + 5400 + 1800 = 18000秒 = 5時間
      expect(find.text('5時間'), findsOneWidget);
    });

    testWidgets('TC-09-06: カテゴリ別作業時間の上位3件が正しくソートされて表示されること', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // プログラミング: 7200 + 3600 + 3600(先月) = 14400秒 = 4時間
      // 読書: 5400秒 = 1時間 30分
      // 運動: 1800秒 = 30分

      expect(find.textContaining('プログラミング'), findsOneWidget);
      expect(find.textContaining('4h'), findsOneWidget);

      expect(find.textContaining('読書'), findsOneWidget);
      expect(find.textContaining('1h 30m'), findsOneWidget);

      expect(find.textContaining('運動'), findsOneWidget);
      // 運動は30mのみ
      expect(find.text('3. 運動: 30m'), findsOneWidget);
    });

    testWidgets('TC-09-07: バッジ統計（種類別）が正しく表示されること', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // 総バッジ数
      expect(find.text('獲得バッジ数: 4個'), findsOneWidget);

      // 種類別
      expect(find.textContaining('デイリーワーカー: 2個'), findsOneWidget);
      expect(find.textContaining('ロングタイム: 1個'), findsOneWidget);
      expect(find.textContaining('ストリーク: 1個'), findsOneWidget);

      // 0個の種類も表示されること
      expect(find.textContaining('マルチタスク: 0個'), findsOneWidget);
      expect(find.textContaining('マラソン: 0個'), findsOneWidget);
      expect(find.textContaining('夜型: 0個'), findsOneWidget);
      expect(find.textContaining('朝型: 0個'), findsOneWidget);
      expect(find.textContaining('マイルストーン: 0個'), findsOneWidget);
    });

    testWidgets('TC-09-08: バッジ統計（ランク別）が正しく表示されること', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // ランク別
      expect(find.textContaining('Bronze: 2個'), findsOneWidget);
      expect(find.textContaining('Silver: 1個'), findsOneWidget);
      expect(find.textContaining('Gold: 1個'), findsOneWidget);
      expect(find.textContaining('Platinum: 0個'), findsOneWidget);
    });

    testWidgets('TC-09-09: パンチカードボタンが表示され、タップで準備中メッセージが出ること', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // ボタンが表示されている
      expect(find.text('パンチカードを見る'), findsOneWidget);

      // ボタンまでスクロール
      await tester.ensureVisible(find.text('パンチカードを見る'));
      await tester.pumpAndSettle();

      // ボタンをタップ
      await tester.tap(find.text('パンチカードを見る'));
      await tester.pumpAndSettle();

      // SnackBarに準備中メッセージ
      expect(find.text('パンチカード機能は準備中です'), findsOneWidget);
    });

    testWidgets('TC-09-10: BottomNavigationBarが正しく表示されること', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(BottomNavigationBar), findsOneWidget);

      // 進捗画面が選択されている（index=3）
      final bottomNav = tester.widget<BottomNavigationBar>(
        find.byType(BottomNavigationBar),
      );
      expect(bottomNav.currentIndex, 3);
    });

    testWidgets('TC-09-11: データ未ロード時にローディング表示されること', (tester) async {
      // プロバイダ未オーバーライド状態で初回描画のみ行い、ローディング表示を確認する
      await tester.pumpWidget(
        ProviderScope(child: const MaterialApp(home: ProgressScreen())),
      );

      // 初回描画のみ実行(ローディング状態)
      await tester.pump();

      // ローディング表示（何らかのProgressIndicatorが表示されている）
      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('TC-09-12: 作業記録が0件の場合、カテゴリ別に「作業記録がありません」と表示されること', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userProgressProvider.overrideWith(
              () => _TestUserProgressNotifier(testProgress),
            ),
            workRecordsProvider.overrideWith(
              () => _TestWorkRecordsNotifier([]),
            ), // 空リスト
            categoriesProvider.overrideWith(
              () => _TestCategoriesNotifier(testCategories),
            ),
            badgesProvider.overrideWith(() => _TestBadgesNotifier(testBadges)),
          ],
          child: const MaterialApp(home: ProgressScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('作業記録がありません'), findsOneWidget);
    });

    testWidgets('TC-09-13: 連続日数が途切れている場合、0日連続と最終作業日が表示されること', (tester) async {
      final oldProgress = UserProgress(
        xp: 1500,
        level: 3,
        consecutiveDays: 10,
        totalWorkTime: 36000,
        lastWorkDate: DateTime(2024, 1, 1), // 古い日付（固定）
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userProgressProvider.overrideWith(
              () => _TestUserProgressNotifier(oldProgress),
            ),
            workRecordsProvider.overrideWith(
              () => _TestWorkRecordsNotifier(testRecords),
            ),
            categoriesProvider.overrideWith(
              () => _TestCategoriesNotifier(testCategories),
            ),
            badgesProvider.overrideWith(() => _TestBadgesNotifier(testBadges)),
          ],
          child: const MaterialApp(home: ProgressScreen()),
        ),
      );
      await tester.pumpAndSettle();

      // 連続記録が途切れている
      expect(find.textContaining('0日連続'), findsOneWidget);
      expect(find.textContaining('最後: 2024/1/1'), findsOneWidget);
    });

    testWidgets('TC-09-14: カテゴリが削除された場合、「不明」と表示されること', (tester) async {
      // カテゴリリストにcat3が存在しない状態
      final limitedCategories = [
        testCategories[0], // cat1
        testCategories[1], // cat2
        // cat3は削除済み
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userProgressProvider.overrideWith(
              () => _TestUserProgressNotifier(testProgress),
            ),
            workRecordsProvider.overrideWith(
              () => _TestWorkRecordsNotifier(testRecords),
            ),
            categoriesProvider.overrideWith(
              () => _TestCategoriesNotifier(limitedCategories),
            ),
            badgesProvider.overrideWith(() => _TestBadgesNotifier(testBadges)),
          ],
          child: const MaterialApp(home: ProgressScreen()),
        ),
      );
      await tester.pumpAndSettle();

      // cat3のレコードは「不明」として表示される
      expect(find.textContaining('不明'), findsOneWidget);
    });
  });
}

// テスト用のNotifierクラス
class _TestUserProgressNotifier extends UserProgressNotifier {
  final UserProgress _progress;
  _TestUserProgressNotifier(this._progress);

  @override
  Future<UserProgress> build() async => _progress;
}

class _TestWorkRecordsNotifier extends WorkRecordsNotifier {
  final List<WorkRecord> _records;
  _TestWorkRecordsNotifier(this._records);

  @override
  Future<List<WorkRecord>> build() async => _records;
}

class _TestCategoriesNotifier extends CategoriesNotifier {
  final List<WorkCategory> _categories;
  _TestCategoriesNotifier(this._categories);

  @override
  Future<List<WorkCategory>> build() async => _categories;
}

class _TestBadgesNotifier extends BadgesNotifier {
  final List<badge_model.Badge> _badges;
  _TestBadgesNotifier(this._badges);

  @override
  Future<List<badge_model.Badge>> build() async => _badges;
}
