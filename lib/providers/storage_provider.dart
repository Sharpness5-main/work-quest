import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/storage_service.dart';

/// StorageServiceのインスタンスを提供するプロバイダ
/// 
/// アプリ全体で共有される永続化サービス。
/// AsyncNotifierProviderを使用して非同期初期化を管理。
final storageServiceProvider = 
    AsyncNotifierProvider<StorageServiceNotifier, StorageService>(
  StorageServiceNotifier.new,
);

class StorageServiceNotifier extends AsyncNotifier<StorageService> {
  @override
  Future<StorageService> build() async {
    final service = StorageService();
    await service.init();
    return service;
  }
}
