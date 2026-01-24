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
  Future<void> addCategory(WorkCategory category) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final currentCategories = state.value ?? [];
      final updatedCategories = [...currentCategories, category];

      await storageService.saveCategories(updatedCategories);
      return updatedCategories;
    });
  }

  /// カテゴリを削除
  Future<void> deleteCategory(String categoryId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final currentCategories = state.value ?? [];
      final updatedCategories = currentCategories
          .where((category) => category.id != categoryId)
          .toList();

      await storageService.saveCategories(updatedCategories);
      return updatedCategories;
    });
  }
}
