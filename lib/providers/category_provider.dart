import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/work_category.dart';
import 'storage_provider.dart';

/// カテゴリリストの状態を管理するプロバイダ
///
/// 作業カテゴリの追加・削除を管理し、StorageServiceと連携して永続化。
final categoriesProvider =
    AsyncNotifierProvider<CategoriesNotifier, List<WorkCategory>>(
      CategoriesNotifier.new,
    );

class CategoriesNotifier extends AsyncNotifier<List<WorkCategory>> {
  @override
  Future<List<WorkCategory>> build() async {
    final storageService = await ref.read(storageServiceProvider.future);
    return await storageService.loadCategories();
  }

  /// カテゴリを追加
  ///
  /// 保存に失敗した場合は例外をスローします。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  /// 呼び出し側でWorkCategoryのバリデーション（id重複、name非空等）を行ってください。
  Future<void> addCategory(WorkCategory category) async {
    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    final currentCategories = state.value ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final updatedCategories = [...currentCategories, category];

      final success = await storageService.saveCategories(updatedCategories);
      if (!success) {
        throw Exception('カテゴリの保存に失敗しました');
      }
      return updatedCategories;
    });
  }

  /// カテゴリを更新
  ///
  /// 保存に失敗した場合は例外をスローします。
  /// 対象カテゴリが存在しない場合、例外をスローします。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  Future<void> updateCategory(WorkCategory updatedCategory) async {
    // レースコンディション防止：現在の値をキャプチャ
    final currentCategories = state.value ?? [];

    // カテゴリが存在するかチェック
    final existingIndex = currentCategories.indexWhere(
      (c) => c.id == updatedCategory.id,
    );
    if (existingIndex == -1) {
      throw Exception('更新対象のカテゴリが見つかりません');
    }

    // loading状態をスキップして直接更新（再構築を最小化）
    final updatedCategories = List<WorkCategory>.from(currentCategories);
    updatedCategories[existingIndex] = updatedCategory;

    try {
      final storageService = await ref.read(storageServiceProvider.future);
      final success = await storageService.saveCategories(updatedCategories);
      if (!success) {
        throw Exception('カテゴリの更新に失敗しました');
      }
      // 保存成功後に状態を更新
      state = AsyncValue.data(updatedCategories);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }

  /// カテゴリを削除
  ///
  /// 保存に失敗した場合は例外をスローします。
  /// 対象カテゴリが存在しない場合、削除は行われません（サイレント）。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  Future<void> deleteCategory(String categoryId) async {
    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    final currentCategories = state.value ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final updatedCategories = currentCategories
          .where((category) => category.id != categoryId)
          .toList();

      final success = await storageService.saveCategories(updatedCategories);
      if (!success) {
        throw Exception('カテゴリの削除に失敗しました');
      }
      return updatedCategories;
    });
  }
}
