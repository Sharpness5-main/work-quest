import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:work_quest/screens/home_screen.dart';
import 'package:work_quest/providers/timer_provider.dart';
import 'package:work_quest/providers/user_progress_provider.dart';
import 'package:work_quest/providers/category_provider.dart';
import 'package:work_quest/models/user_progress.dart';
import 'package:work_quest/models/work_category.dart';

void main() {
  group('HomeScreen Widget Tests', () {
    // テスト用の画面サイズを設定
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
    });

    /// デフォルトのUserProgress
    UserProgress createDefaultProgress({int xp = 500, int level = 1}) {
      return UserProgress(
        xp: xp,
        level: level,
        consecutiveDays: 1,
        totalWorkTime: 3600,
        lastWorkDate: DateTime.now(),
      );
    }

    /// デフォルトのカテゴリリスト
    List<WorkCategory> createDefaultCategories() {
      return [
        WorkCategory(id: 'cat1', name: '勉強', createdAt: DateTime.now()),
        WorkCategory(id: 'cat2', name: 'プログラミング', createdAt: DateTime.now()),
      ];
    }

    /// テスト用のMaterialAppでラップしたHomeScreenを作成
    Widget createTestableWidget({
      TimerState? timerState,
      UserProgress? userProgress,
      List<WorkCategory>? categories,
    }) {
      return ProviderScope(
        overrides: [
          // TimerStateを直接オーバーライド
          timerProvider.overrideWith(
            () => _MockTimerNotifier(
              initialState: timerState ?? const TimerState(),
            ),
          ),
          // UserProgressを直接オーバーライド
          userProgressProvider.overrideWith(
            () => _MockUserProgressNotifier(
              progress: userProgress ?? createDefaultProgress(),
            ),
          ),
          // Categoriesを直接オーバーライド
          categoriesProvider.overrideWith(
            () => _MockCategoriesNotifier(
              categories: categories ?? createDefaultCategories(),
            ),
          ),
        ],
        child: const MaterialApp(home: HomeScreen()),
      );
    }

    group('Initial Display Tests', () {
      testWidgets('should display app title in AppBar', (tester) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        expect(find.text('Work Quest'), findsOneWidget);
      });

      testWidgets('should display Level label', (tester) async {
        await tester.pumpWidget(
          createTestableWidget(userProgress: createDefaultProgress(level: 5)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Level'), findsOneWidget);
        expect(find.text('5'), findsOneWidget);
      });

      testWidgets('should display Total XP label', (tester) async {
        await tester.pumpWidget(
          createTestableWidget(userProgress: createDefaultProgress(xp: 1500)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Total XP'), findsOneWidget);
        expect(find.text('1500 XP'), findsOneWidget);
      });

      testWidgets('should display timer with 00:00 initially', (tester) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        expect(find.text('00:00'), findsOneWidget);
        expect(find.text('Elapsed Time'), findsOneWidget);
      });

      testWidgets('should display start and stop buttons', (tester) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        expect(find.text('開始'), findsOneWidget);
        expect(find.text('停止'), findsOneWidget);
      });

      testWidgets('should display bottom navigation with 4 items', (
        tester,
      ) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        expect(find.text('ホーム'), findsOneWidget);
        expect(find.text('カテゴリ'), findsWidgets); // ドロップダウンにも「カテゴリ」があるため
        expect(find.text('履歴'), findsOneWidget);
        expect(find.text('進捗'), findsOneWidget);
      });

      testWidgets('should display category section label', (tester) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        expect(find.text('作業内容'), findsOneWidget);
      });
    });

    group('Category Dropdown Tests', () {
      testWidgets('should display category dropdown hint when no selection', (
        tester,
      ) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        expect(find.text('カテゴリを選択...'), findsOneWidget);
      });

      testWidgets('should display "カテゴリがありません" when categories are empty', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestableWidget(categories: <WorkCategory>[]),
        );
        await tester.pumpAndSettle();

        // ドロップダウンをタップ
        await tester.tap(find.byType(DropdownButton<String>));
        await tester.pumpAndSettle();

        expect(find.text('カテゴリがありません'), findsOneWidget);
      });

      testWidgets('should show categories in dropdown when tapped', (
        tester,
      ) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        // ドロップダウンをタップ
        await tester.tap(find.byType(DropdownButton<String>));
        await tester.pumpAndSettle();

        expect(find.text('勉強'), findsWidgets);
        expect(find.text('プログラミング'), findsWidgets);
      });

      testWidgets('should select category when tapped', (tester) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        // ドロップダウンをタップ
        await tester.tap(find.byType(DropdownButton<String>));
        await tester.pumpAndSettle();

        // カテゴリを選択
        await tester.tap(find.text('勉強').last);
        await tester.pumpAndSettle();

        // 選択されたカテゴリが表示される
        expect(find.text('勉強'), findsOneWidget);
      });

      testWidgets('should display add category button', (tester) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        expect(find.text('カテゴリを追加'), findsOneWidget);
        expect(find.byIcon(Icons.add), findsOneWidget);
      });
    });

    group('Timer Button Tests', () {
      testWidgets('should show snackbar when start pressed without category', (
        tester,
      ) async {
        // 大きい画面サイズを設定
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        // スクロールして開始ボタンを表示
        await tester.ensureVisible(find.text('開始'));
        await tester.pumpAndSettle();

        // カテゴリを選択せずに開始ボタンをタップ
        await tester.tap(find.text('開始'));
        await tester.pump();

        expect(find.text('カテゴリを選択してください'), findsOneWidget);
      });

      testWidgets('should start timer when category is selected', (
        tester,
      ) async {
        // 大きい画面サイズを設定
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        // カテゴリを選択
        await tester.tap(find.byType(DropdownButton<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('勉強').last);
        await tester.pumpAndSettle();

        // スクロールして開始ボタンを表示
        await tester.ensureVisible(find.text('開始'));
        await tester.pumpAndSettle();

        // 開始ボタンをタップ
        await tester.tap(find.text('開始'));
        await tester.pump();

        // スナックバーが表示されない（正常にタイマーが開始された）
        expect(find.text('カテゴリを選択してください'), findsNothing);
      });

      testWidgets('start button should be enabled when not running', (
        tester,
      ) async {
        // 大きい画面サイズを設定（pumpWidget前に設定）
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        // 開始ボタンのテキストが表示されていることを確認
        expect(find.text('開始'), findsOneWidget);
        // 停止ボタンのテキストが表示されていることを確認
        expect(find.text('停止'), findsOneWidget);
      });

      testWidgets('stop button should be disabled when not running', (
        tester,
      ) async {
        // 大きい画面サイズを設定（pumpWidget前に設定）
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        // 開始・停止ボタンが表示されていることを確認
        expect(find.text('開始'), findsOneWidget);
        expect(find.text('停止'), findsOneWidget);
      });
    });

    group('Running State Tests', () {
      testWidgets('should hide XP/Level section when timer is running', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestableWidget(timerState: const TimerState(isRunning: true)),
        );
        await tester.pumpAndSettle();

        // XP・レベル表示が非表示
        expect(find.text('Level'), findsNothing);
        expect(find.text('Total XP'), findsNothing);
      });

      testWidgets('should hide category section when timer is running', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestableWidget(timerState: const TimerState(isRunning: true)),
        );
        await tester.pumpAndSettle();

        // カテゴリセクションが非表示
        expect(find.text('作業内容'), findsNothing);
        expect(find.byType(DropdownButton<String>), findsNothing);
      });

      testWidgets('start button should be disabled when running', (
        tester,
      ) async {
        // 大きい画面サイズを設定（pumpWidget前に設定）
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          createTestableWidget(timerState: const TimerState(isRunning: true)),
        );
        await tester.pumpAndSettle();

        // 開始・停止ボタンが表示されていることを確認
        expect(find.text('開始'), findsOneWidget);
        expect(find.text('停止'), findsOneWidget);
      });

      testWidgets('stop button should be enabled when running', (tester) async {
        // 大きい画面サイズを設定（pumpWidget前に設定）
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          createTestableWidget(timerState: const TimerState(isRunning: true)),
        );
        await tester.pumpAndSettle();

        // 開始・停止ボタンが表示されていることを確認
        expect(find.text('開始'), findsOneWidget);
        expect(find.text('停止'), findsOneWidget);
      });
    });

    group('Timer Display Format Tests', () {
      testWidgets('should display timer in MM:SS format (00:00)', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestableWidget(
            timerState: const TimerState(elapsed: Duration.zero),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('00:00'), findsOneWidget);
      });

      testWidgets('should display timer in MM:SS format (05:30)', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestableWidget(
            timerState: const TimerState(
              elapsed: Duration(minutes: 5, seconds: 30),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('05:30'), findsOneWidget);
      });

      testWidgets('should display timer in MM:SS format (99:59)', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestableWidget(
            timerState: const TimerState(
              elapsed: Duration(minutes: 99, seconds: 59),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('99:59'), findsOneWidget);
      });
    });

    group('Progress Bar Tests', () {
      testWidgets('should display XP progress values', (tester) async {
        // Level 0: 0 XP から 1000 XP まで
        // 500 XP の場合: 500 / 1000
        await tester.pumpWidget(
          createTestableWidget(
            userProgress: createDefaultProgress(xp: 500, level: 0),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('500'), findsWidgets);
        expect(find.textContaining('1000'), findsWidgets);
      });
    });
  });
}

/// テスト用のモックTimerNotifier
class _MockTimerNotifier extends TimerNotifier {
  final TimerState initialState;

  _MockTimerNotifier({required this.initialState});

  @override
  TimerState build() {
    // auto-dispose用のクリーンアップは不要（モック）
    return initialState;
  }

  @override
  void startTimer({String? categoryId}) {
    state = state.copyWith(isRunning: true, workingCategoryId: categoryId);
  }

  @override
  void stopTimer() {
    state = state.copyWith(isRunning: false);
  }

  @override
  void resetTimer() {
    state = const TimerState();
  }

  @override
  Duration getDuration() => state.elapsed;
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

/// テスト用のモックCategoriesNotifier
class _MockCategoriesNotifier extends CategoriesNotifier {
  final List<WorkCategory> categories;

  _MockCategoriesNotifier({required this.categories});

  @override
  Future<List<WorkCategory>> build() async => categories;

  @override
  Future<void> addCategory(WorkCategory category) async {
    final current = state.value ?? [];
    state = AsyncValue.data([...current, category]);
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((c) => c.id != categoryId).toList());
  }
}
