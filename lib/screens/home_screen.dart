import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// S1: ホーム画面（作業計測）
///
/// Work Quest のメイン画面で、以下の機能を持つ：
/// - XP・レベル表示
/// - 作業内容ドロップダウン
/// - 経過時間表示（MM:SS形式）
/// - 開始/停止ボタン
/// - ナビゲーションタブ（S2, S3, S5へのルーティング）
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Work Quest'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // XP・レベル表示セクション
              _buildXpLevelSection(context),
              const SizedBox(height: 24),

              // 作業内容選択セクション
              _buildCategorySection(context),
              const SizedBox(height: 24),

              // タイマー表示セクション
              _buildTimerSection(context),
              const SizedBox(height: 32),

              // 開始/停止ボタン
              _buildActionButtons(context),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(context),
    );
  }

  /// XP・レベル表示セクション
  Widget _buildXpLevelSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ],
        ),
        // ピクセルアートスタイル: 角ばった角
        borderRadius: BorderRadius.zero,
        border: Border.all(
          color: Theme.of(context).colorScheme.primary,
          width: 2,
        ),
      ),
      child: Row(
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
                '1', // TODO: Riverpod provider から取得
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                      fontFamily: 'HeadUpDaisy',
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
                '0 XP', // TODO: Riverpod provider から取得
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontFamily: 'HeadUpDaisy',
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 作業内容選択セクション
  Widget _buildCategorySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Work Category',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontFamily: 'MaruMonica',
              ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outline,
              width: 2,
            ),
            // ピクセルアートスタイル: 角ばった角
            borderRadius: BorderRadius.zero,
          ),
          child: DropdownButton<String>(
            value: 'default', // TODO: Riverpod provider から取得
            isExpanded: true,
            underline: const SizedBox(),
            items: [
              DropdownMenuItem(
                value: 'default',
                child: Text(
                  'Select a category...',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                        fontFamily: 'MaruMonica',
                      ),
                ),
              ),
              // TODO: データベースから カテゴリ一覧を取得
            ],
            onChanged: (value) {
              // TODO: カテゴリ選択時の処理
            },
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () {
            // TODO: S2（作業内容管理画面）へのナビゲーション
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Category'),
        ),
      ],
    );
  }

  /// タイマー表示セクション
  Widget _buildTimerSection(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          // ピクセルアートスタイル: 正方形で角ばった角
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.zero,
          border: Border.all(
            color: Theme.of(context).colorScheme.primary,
            width: 3,
          ),
        ),
        child: Column(
          children: [
            Text(
              '00:00', // TODO: Riverpod provider から取得（MM:SS形式）
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontFamily: 'HeadUpDaisy',
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Elapsed Time',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                    fontFamily: 'MaruMonica',
                  ),
            ),
          ],
        ),
      ),
    );
  }

  /// 開始/停止ボタン
  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              // TODO: タイマー開始処理
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              // ピクセルアートスタイル: 角ばった形状
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              // TODO: タイマー停止処理
            },
            icon: const Icon(Icons.stop),
            label: const Text('Stop'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              // ピクセルアートスタイル: 角ばった形状
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// ボトムナビゲーション
  Widget _buildBottomNavigation(BuildContext context) {
    return BottomNavigationBar(
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home (S1)',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.category),
          label: 'Category (S2)',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.history),
          label: 'History (S3)',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.trending_up),
          label: 'Progress (S5)',
        ),
      ],
      currentIndex: 0, // TODO: 現在のナビゲーション状態を管理
      onTap: (index) {
        // TODO: ナビゲーション処理
        // index == 0: S1（ホーム画面）
        // index == 1: S2（作業内容管理画面）
        // index == 2: S3（作業履歴画面）
        // index == 3: S5（進捗確認画面）
      },
    );
  }
}
