import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/work_record.dart';
import 'storage_provider.dart';

/// 作業記録リストの状態を管理するプロバイダ
///
/// 作業記録の追加・更新・削除を管理し、StorageServiceと連携して永続化。
final workRecordsProvider =
    AsyncNotifierProvider<WorkRecordsNotifier, List<WorkRecord>>(
      WorkRecordsNotifier.new,
    );

class WorkRecordsNotifier extends AsyncNotifier<List<WorkRecord>> {
  @override
  Future<List<WorkRecord>> build() async {
    final storageService = await ref.read(storageServiceProvider.future);
    return await storageService.loadRecords();
  }

  /// 作業記録を追加
  Future<void> addWorkRecord(WorkRecord record) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final currentRecords = state.value ?? [];
      final updatedRecords = [...currentRecords, record];

      await storageService.saveRecords(updatedRecords);
      return updatedRecords;
    });
  }

  /// 作業記録を更新
  Future<void> updateWorkRecord(WorkRecord updatedRecord) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final currentRecords = state.value ?? [];
      final updatedRecords = currentRecords
          .map(
            (record) => record.id == updatedRecord.id ? updatedRecord : record,
          )
          .toList();

      await storageService.saveRecords(updatedRecords);
      return updatedRecords;
    });
  }

  /// 作業記録を削除
  Future<void> deleteWorkRecord(String recordId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final currentRecords = state.value ?? [];
      final updatedRecords = currentRecords
          .where((record) => record.id != recordId)
          .toList();

      await storageService.saveRecords(updatedRecords);
      return updatedRecords;
    });
  }
}
