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
  ///
  /// 保存に失敗した場合は例外をスローします。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  /// 呼び出し側でWorkRecordのバリデーション（id重複、duration > 0等）を行ってください。
  Future<void> addWorkRecord(WorkRecord record) async {
    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    final currentRecords = state.value ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final updatedRecords = [...currentRecords, record];

      final success = await storageService.saveRecords(updatedRecords);
      if (!success) {
        throw Exception('作業記録の保存に失敗しました');
      }
      return updatedRecords;
    });
  }

  /// 作業記録を更新
  ///
  /// 保存に失敗した場合は例外をスローします。
  /// 対象レコードが存在しない場合、更新は行われません（サイレント）。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  Future<void> updateWorkRecord(WorkRecord updatedRecord) async {
    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    final currentRecords = state.value ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final updatedRecords = currentRecords
          .map(
            (record) => record.id == updatedRecord.id ? updatedRecord : record,
          )
          .toList();

      final success = await storageService.saveRecords(updatedRecords);
      if (!success) {
        throw Exception('作業記録の更新に失敗しました');
      }
      return updatedRecords;
    });
  }

  /// 作業記録を削除
  ///
  /// 保存に失敗した場合は例外をスローします。
  /// 対象レコードが存在しない場合、削除は行われません（サイレント）。
  ///
  /// 注意：このメソッドは並行呼び出しに対応していません。
  Future<void> deleteWorkRecord(String recordId) async {
    // レースコンディション防止：loading設定前に現在の値をキャプチャ
    final currentRecords = state.value ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storageService = await ref.read(storageServiceProvider.future);
      final updatedRecords = currentRecords
          .where((record) => record.id != recordId)
          .toList();

      final success = await storageService.saveRecords(updatedRecords);
      if (!success) {
        throw Exception('作業記録の削除に失敗しました');
      }
      return updatedRecords;
    });
  }
}
