import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/timer_provider.dart';
import '../providers/user_progress_provider.dart';
import '../providers/category_provider.dart';
import '../controllers/xp_calculator.dart';
import '../models/user_progress.dart';
import '../models/work_category.dart';
import 'result_screen.dart';
import 'category_screen.dart'; // CategoryScreen追加
import 'history_screen.dart'; // HistoryScreen追加

/// S1: ホーム画面（作業計測）
///
/// Work Quest のメイン画面で、以下の機能を持つ：
/// - XP・レベル表示（作業中は非表示）
/// - 作業内容ドロップダウン
/// - 経過時間表示（MM:SS形式、作業中は大きく表示）
/// - 開始/停止ボタン
/// - ナビゲーションタブ（S2, S3, S5へのルーティング）
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// 選択中のカテゴリID
  String? _selectedCategoryId;

  /// 作業中のカテゴリID（タイマー開始時に保存、停止時にS1.5へ渡す）
  String? _workingCategoryId;

  /// XP計算機（ビルドごとの再作成を避ける）
  static final _xpCalculator = XPCalculator();

  @override
  Widget build(BuildContext context) {
    final timerState = ref.watch(timerProvider);
    final isRunning = timerState.isRunning;
    final timerDuration = timerState.elapsed;
    final userProgressAsync = ref.watch(userProgressProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Work Quest',
          style: TextStyle(fontFamily: 'MaruMonica'),
        ),
        elevation: 0,
        backgroundColor: const Color(0xFF287DFF), // 青色
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // XP・レベル表示セクション（作業中は非表示）
              if (!isRunning)
                userProgressAsync.when(
                  data: (progress) => _buildXpLevelSection(context, progress),
                  loading: () => _buildLoadingPlaceholder(height: 120),
                  error: (error, _) => _buildErrorWidget(
                    message: '進捗データの読み込みに失敗しました',
                    onRetry: () => ref.invalidate(userProgressProvider),
                  ),
                ),
              if (!isRunning) const SizedBox(height: 24),

              // 作業内容選択セクション
              if (!isRunning)
                categoriesAsync.when(
                  data: (categories) =>
                      _buildCategorySection(context, categories),
                  loading: () => _buildLoadingPlaceholder(height: 80),
                  error: (error, _) => _buildErrorWidget(
                    message: 'カテゴリの読み込みに失敗しました',
                    onRetry: () => ref.invalidate(categoriesProvider),
                  ),
                ),
              if (!isRunning) const SizedBox(height: 24),

              // タイマー表示セクション
              _buildTimerSection(
                context,
                timerDuration,
                isRunning,
                categoriesAsync.value ?? [],
              ),
              const SizedBox(height: 32),

              // 開始/停止ボタン
              _buildActionButtons(context, isRunning),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(context),
    );
  }

  /// ローディングプレースホルダー（一貫したローディング表示）
  Widget _buildLoadingPlaceholder({required double height}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.zero,
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }

  /// エラー表示ウィジェット（リトライボタン付き）
  Widget _buildErrorWidget({
    required String message,
    required VoidCallback onRetry,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade200),
        borderRadius: BorderRadius.zero,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade400, size: 32),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              fontFamily: 'MaruMonica',
              color: Colors.red.shade700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text(
              '再読み込み',
              style: TextStyle(fontFamily: 'MaruMonica'),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
              side: BorderSide(color: Colors.red.shade400),
            ),
          ),
        ],
      ),
    );
  }

  /// XP・レベル表示セクション
  Widget _buildXpLevelSection(BuildContext context, UserProgress userProgress) {
    final nextLevelXp = _xpCalculator.calculateNextLevelXp(
      userProgress.level + 1,
    );
    final currentLevelXp = userProgress.level == 0
        ? 0
        : _xpCalculator.calculateNextLevelXp(userProgress.level);
    final xpInLevel = userProgress.xp - currentLevelXp;
    final xpNeeded = nextLevelXp - currentLevelXp;
    final progressValue = xpInLevel / xpNeeded;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF287DFF), // 青色
            Color(0xFF5C9FFF),
          ],
        ),
        borderRadius: BorderRadius.zero, // 角ばったデザイン
        border: Border.all(color: const Color(0xFF1565C0), width: 2),
      ),
      child: Column(
        children: [
          // レベルとXP表示
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Level',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                      fontFamily: 'MaruMonica',
                    ),
                  ),
                  Text(
                    '${userProgress.level}',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                      fontFamily: 'HeadUpDaisy',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Total XP',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                      fontFamily: 'MaruMonica',
                    ),
                  ),
                  Text(
                    '${userProgress.xp} XP',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontFamily: 'HeadUpDaisy',
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          // プログレスバー（平行四辺形風）
          _buildProgressBar(context, progressValue, xpInLevel, xpNeeded),
        ],
      ),
    );
  }

  /// プログレスバー（平行四辺形風、10%ごとに切り込み）
  Widget _buildProgressBar(
    BuildContext context,
    double progress,
    int currentXp,
    int neededXp,
  ) {
    return Column(
      children: [
        // XP数値（バーの上）
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              '$currentXp / $neededXp',
              style: const TextStyle(
                color: Colors.white70,
                fontFamily: 'HeadUpDaisy',
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        // プログレスバー本体（長方形）
        LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              width: constraints.maxWidth,
              height: 20,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                border: Border.all(color: Colors.white, width: 1),
                borderRadius: BorderRadius.zero, // 角ばったデザイン
              ),
              child: Stack(
                children: [
                  // 進捗バー
                  FractionallySizedBox(
                    widthFactor: progress.clamp(0.0, 1.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFFF9800), Color(0xFFFFB74D)], // 橙色
                        ),
                      ),
                    ),
                  ),
                  // 10%ごとの切り込み線
                  ...List.generate(9, (index) {
                    final position = (index + 1) * 0.1;
                    return Positioned(
                      left: constraints.maxWidth * position,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 1,
                        color: Colors.white.withValues(alpha: 0.4),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  /// 作業内容選択セクション
  Widget _buildCategorySection(
    BuildContext context,
    List<WorkCategory> categories,
  ) {
    // カテゴリが空の場合、選択をリセット
    if (categories.isEmpty && _selectedCategoryId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _selectedCategoryId = null;
          });
        }
      });
    }

    // 選択中のカテゴリがリストに存在しない場合もリセット
    if (_selectedCategoryId != null &&
        categories.isNotEmpty &&
        !categories.any((c) => c.id == _selectedCategoryId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _selectedCategoryId = null;
          });
        }
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '作業内容',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'MaruMonica',
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey, width: 2),
            borderRadius: BorderRadius.zero, // 角ばったデザイン
          ),
          child: DropdownButton<String>(
            value: _selectedCategoryId,
            hint: const Text(
              'カテゴリを選択...',
              style: TextStyle(fontFamily: 'MaruMonica'),
            ),
            isExpanded: true,
            underline: const SizedBox(),
            items: categories.isEmpty
                ? [
                    const DropdownMenuItem(
                      value: null,
                      enabled: false,
                      child: Text(
                        'カテゴリがありません',
                        style: TextStyle(
                          fontFamily: 'MaruMonica',
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ]
                : categories.map((category) {
                    return DropdownMenuItem(
                      value: category.id, // IDを値として使用
                      child: Text(
                        category.name, // 名前を表示
                        style: const TextStyle(fontFamily: 'MaruMonica'),
                      ),
                    );
                  }).toList(),
            onChanged: (value) {
              // カテゴリが空の場合は何もしない
              if (categories.isEmpty || value == null) return;
              setState(() {
                _selectedCategoryId = value;
              });
            },
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () {
            // S2（作業内容管理画面）へのナビゲーション
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CategoryScreen()),
            );
          },
          icon: const Icon(Icons.add),
          label: const Text(
            'カテゴリを追加',
            style: TextStyle(fontFamily: 'MaruMonica'),
          ),
        ),
      ],
    );
  }

  /// タイマー表示セクション
  Widget _buildTimerSection(
    BuildContext context,
    Duration duration,
    bool isRunning,
    List<WorkCategory> categories,
  ) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');

    // 作業中のカテゴリ名を取得
    String? workingCategoryName;
    if (isRunning && _workingCategoryId != null) {
      final category = categories.firstWhere(
        (c) => c.id == _workingCategoryId,
        orElse: () =>
            WorkCategory(id: '', name: '不明なカテゴリ', createdAt: DateTime.now()),
      );
      workingCategoryName = category.name;
    }

    // 開始時刻を計算
    final startTime = DateTime.now().subtract(duration);
    final startTimeString =
        '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';

    return Center(
      child: Container(
        padding: EdgeInsets.all(isRunning ? 48 : 32),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.zero, // 角ばったデザイン
          border: Border.all(color: const Color(0xFF287DFF), width: 3),
        ),
        child: Column(
          children: [
            Text(
              '$minutes:$seconds',
              style: TextStyle(
                color: const Color(0xFF287DFF),
                fontFamily: 'HeadUpDaisy',
                fontSize: isRunning ? 72 : 56, // 作業中は大きく表示
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Elapsed Time',
              style: TextStyle(color: Colors.grey, fontFamily: 'MaruMonica'),
            ),
            // 作業中は作業内容と開始時間を表示
            if (isRunning && workingCategoryName != null) ...[
              const SizedBox(height: 24),
              const Divider(color: Color(0xFF287DFF), thickness: 1),
              const SizedBox(height: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.category,
                    color: Color(0xFF287DFF),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    workingCategoryName,
                    style: const TextStyle(
                      color: Color(0xFF287DFF),
                      fontFamily: 'MaruMonica',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.schedule, color: Colors.grey, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '開始: $startTimeString',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontFamily: 'MaruMonica',
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 開始/停止ボタン
  Widget _buildActionButtons(BuildContext context, bool isRunning) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = screenWidth * 0.55; // 画面横幅の55%

    return Center(
      child: SizedBox(
        width: buttonWidth,
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: isRunning
                    ? null
                    : () {
                        if (_selectedCategoryId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'カテゴリを選択してください',
                                style: TextStyle(fontFamily: 'MaruMonica'),
                              ),
                            ),
                          );
                          return;
                        }
                        // 作業中のカテゴリIDを保存
                        _workingCategoryId = _selectedCategoryId;
                        ref.read(timerProvider.notifier).startTimer();
                      },
                icon: const Icon(Icons.play_arrow),
                label: const Text(
                  '開始',
                  style: TextStyle(fontFamily: 'MaruMonica'),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: const RoundedRectangleBorder(), // 角ばったデザイン
                  backgroundColor: const Color(0xFF287DFF),
                  disabledBackgroundColor: Colors.grey,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: !isRunning
                    ? null
                    : () {
                        // タイマーを停止
                        final timerState = ref.read(timerProvider);
                        final durationSeconds = timerState.elapsed.inSeconds;
                        final endTime = DateTime.now();
                        // 開始時刻を計算（終了時刻 - 経過時間）
                        final startTime = endTime.subtract(
                          Duration(seconds: durationSeconds),
                        );
                        ref.read(timerProvider.notifier).stopTimer();

                        // カテゴリ情報を取得
                        final categories =
                            ref.read(categoriesProvider).value ?? [];
                        final categoryId = _workingCategoryId ?? '';
                        final category = categories.firstWhere(
                          (c) => c.id == categoryId,
                          orElse: () => WorkCategory(
                            id: '',
                            name: '不明なカテゴリ',
                            createdAt: DateTime.now(),
                          ),
                        );

                        // S1.5（結果確認画面）に遷移
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ResultScreen(
                              params: ResultScreenParams(
                                categoryId: categoryId,
                                categoryName: category.name,
                                durationSeconds: durationSeconds,
                                startTime: startTime,
                                endTime: endTime,
                              ),
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.stop),
                label: const Text(
                  '停止',
                  style: TextStyle(fontFamily: 'MaruMonica'),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: const RoundedRectangleBorder(), // 角ばったデザイン
                  side: const BorderSide(color: Color(0xFFFF9800), width: 2),
                  foregroundColor: const Color(0xFFFF9800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ボトムナビゲーション
  Widget _buildBottomNavigation(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF287DFF),
      unselectedItemColor: Colors.grey,
      selectedLabelStyle: const TextStyle(fontFamily: 'MaruMonica'),
      unselectedLabelStyle: const TextStyle(fontFamily: 'MaruMonica'),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'ホーム'),
        BottomNavigationBarItem(icon: Icon(Icons.category), label: 'カテゴリ'),
        BottomNavigationBarItem(icon: Icon(Icons.history), label: '履歴'),
        BottomNavigationBarItem(icon: Icon(Icons.trending_up), label: '進捗'),
      ],
      currentIndex: 0,
      onTap: (index) {
        // ナビゲーション処理
        if (index == 0) {
          // S1（ホーム画面） - 現在の画面なので何もしない
        } else if (index == 1) {
          // S2（作業内容管理画面）
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CategoryScreen()),
          );
        } else if (index == 2) {
          // S3（作業履歴画面）
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const HistoryScreen()),
          );
        } else if (index == 3) {
          // TODO: S5（進捗確認画面）
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('進捗確認画面は準備中です')));
        }
      },
    );
  }
}
