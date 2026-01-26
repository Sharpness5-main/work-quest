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
