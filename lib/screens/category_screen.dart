import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/category_provider.dart';
import '../models/work_category.dart';

/// S2: 作業内容管理画面
///
/// カテゴリの追加・削除を行う画面。
/// - 登録済みカテゴリリスト（スクロール可能）
/// - 各カテゴリに削除ボタン（×）
/// - テキスト入力欄（下部）
/// - 追加ボタン（最下部）
class CategoryScreen extends ConsumerStatefulWidget {
  const CategoryScreen({super.key});

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  /// カテゴリ名入力用のコントローラ
  final _nameController = TextEditingController();

  /// 入力欄のフォーカス
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// カテゴリ追加処理
  Future<void> _addCategory() async {
    final name = _nameController.text.trim();

    // 入力検証
    if (name.isEmpty) {
      _showSnackBar('カテゴリ名を入力してください', isError: true);
      return;
    }

    // 文字数制限チェック（全角文字=2文字分、半角文字=1文字分として計算）
    int charPoints = 0;
    for (final rune in name.runes) {
      charPoints += rune > 0xFF ? 2 : 1; // 全角は2ポイント、半角は1ポイント
    }

    if (charPoints > 30) {
      _showSnackBar('カテゴリ名が長すぎます（全角15文字または半角30文字相当まで）', isError: true);
      return;
    }

    // 重複チェック
    final categories = ref.read(categoriesProvider).value ?? [];
    final isDuplicate = categories.any((c) => c.name == name);
    if (isDuplicate) {
      _showSnackBar('同じ名前のカテゴリが既に存在します', isError: true);
      return;
    }

    // カテゴリ作成
    final newCategory = WorkCategory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      createdAt: DateTime.now(),
    );

    try {
      // プロバイダ経由で追加
      await ref.read(categoriesProvider.notifier).addCategory(newCategory);

      // 入力欄をクリア
      _nameController.clear();
      _focusNode.unfocus();

      _showSnackBar('「$name」を追加しました');
    } catch (e) {
      _showSnackBar('カテゴリの追加に失敗しました: $e', isError: true);
    }
  }

  /// カテゴリ削除処理
  Future<void> _deleteCategory(WorkCategory category) async {
    // 削除確認ダイアログ
    final confirmed = await _showDeleteConfirmationDialog(category.name);
    if (!confirmed) {
      return;
    }

    try {
      await ref.read(categoriesProvider.notifier).deleteCategory(category.id);
      _showSnackBar('「${category.name}」を削除しました');
    } catch (e) {
      _showSnackBar('カテゴリの削除に失敗しました: $e', isError: true);
    }
  }

  /// 削除確認ダイアログ
  Future<bool> _showDeleteConfirmationDialog(String categoryName) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('削除確認', style: TextStyle(fontFamily: 'MaruMonica')),
        content: Text(
          '「$categoryName」を削除しますか？',
          style: const TextStyle(fontFamily: 'MaruMonica'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'キャンセル',
              style: TextStyle(fontFamily: 'MaruMonica'),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              '削除',
              style: TextStyle(fontFamily: 'MaruMonica', color: Colors.white),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// スナックバー表示
  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'MaruMonica'),
        ),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('作業内容管理', style: TextStyle(fontFamily: 'MaruMonica')),
        elevation: 0,
        backgroundColor: const Color(0xFF287DFF), // 青色
        automaticallyImplyLeading: false, // 戻るボタンを非表示
      ),
      body: categoriesAsync.when(
        data: (categories) => _buildContent(categories),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _buildErrorWidget(error.toString()),
      ),
      bottomNavigationBar: _buildBottomNavigation(context),
    );
  }

  /// メインコンテンツ
  Widget _buildContent(List<WorkCategory> categories) {
    return Column(
      children: [
        // カテゴリリスト（スクロール可能）
        Expanded(
          child: categories.isEmpty
              ? _buildEmptyState()
              : _buildCategoryList(categories),
        ),

        // 追加セクション（固定）
        _buildAddSection(),
      ],
    );
  }

  /// 空の状態表示
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.work_outline, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'カテゴリがありません',
            style: TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '下のフォームから追加できます',
            style: TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  /// カテゴリリスト
  Widget _buildCategoryList(List<WorkCategory> categories) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: categories.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final category = categories[index];
        return ListTile(
          key: ValueKey(category.id), // Keyを追加してウィジェットを正しく追跡
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF287DFF).withValues(alpha: 0.1),
              borderRadius: BorderRadius.zero, // 角ばったデザイン
              border: Border.all(color: const Color(0xFF287DFF), width: 2),
            ),
            child: const Icon(Icons.work, color: Color(0xFF287DFF), size: 20),
          ),
          title: Text(
            category.name,
            style: const TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.close, color: Colors.red),
            onPressed: () => _deleteCategory(category),
            tooltip: '削除',
          ),
        );
      },
    );
  }

  /// 追加セクション（下部固定）
  Widget _buildAddSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // テキスト入力欄
            TextField(
              controller: _nameController,
              focusNode: _focusNode,
              maxLength: 30,
              decoration: InputDecoration(
                labelText: '新しいカテゴリ',
                labelStyle: const TextStyle(fontFamily: 'MaruMonica'),
                hintText: '例: 英語の勉強',
                hintStyle: TextStyle(
                  fontFamily: 'MaruMonica',
                  color: Colors.grey.shade400,
                ),
                helperText: '日本語は15文字、英語は30文字まで',
                helperStyle: TextStyle(
                  fontFamily: 'MaruMonica',
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.zero, // 角ばったデザイン
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: Color(0xFF287DFF), width: 2),
                ),
                prefixIcon: const Icon(Icons.add_circle_outline),
              ),
              style: const TextStyle(fontFamily: 'MaruMonica'),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _addCategory(),
            ),
            const SizedBox(height: 12),

            // 追加ボタン
            ElevatedButton.icon(
              onPressed: _addCategory,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                '追加',
                style: TextStyle(
                  fontFamily: 'MaruMonica',
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF287DFF), // 青色
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero, // 角ばったデザイン
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// エラー表示
  Widget _buildErrorWidget(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
          const SizedBox(height: 16),
          Text(
            'データの読み込みに失敗しました',
            style: TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 18,
              color: Colors.red.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: TextStyle(
              fontFamily: 'MaruMonica',
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => ref.invalidate(categoriesProvider),
            icon: const Icon(Icons.refresh),
            label: const Text(
              '再読み込み',
              style: TextStyle(fontFamily: 'MaruMonica'),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF287DFF),
            ),
          ),
        ],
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
      currentIndex: 1, // カテゴリ画面を選択状態に
      onTap: (index) {
        if (index == 0) {
          // S1（ホーム画面）に戻る
          Navigator.pop(context);
        } else if (index == 1) {
          // S2（カテゴリ画面） - 現在の画面なので何もしない
        } else if (index == 2) {
          // TODO: S3（作業履歴画面）
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                '作業履歴画面は準備中です',
                style: TextStyle(fontFamily: 'MaruMonica'),
              ),
            ),
          );
        } else if (index == 3) {
          // TODO: S5（進捗確認画面）
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                '進捗確認画面は準備中です',
                style: TextStyle(fontFamily: 'MaruMonica'),
              ),
            ),
          );
        }
      },
    );
  }
}
