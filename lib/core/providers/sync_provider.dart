import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/sync_service.dart';
import 'storage_provider.dart';
import 'connectivity_provider.dart';

/// Provider for SyncService
final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(
    ref.read(storageServiceProvider),
    ref.read(connectivityServiceProvider),
  );
  ref.onDispose(() => service.dispose());
  return service;
});

/// Provider for sync status stream
final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  final service = ref.watch(syncServiceProvider);
  return service.syncStatusStream;
});

/// Provider for pending operations count
final pendingOperationsCountProvider = FutureProvider<int>((ref) {
  final service = ref.watch(syncServiceProvider);
  return service.getPendingOperationsCount();
});

/// Provider for current sync status
final currentSyncStatusProvider = Provider<SyncStatus>((ref) {
  final asyncStatus = ref.watch(syncStatusProvider);
  return asyncStatus.when(
    data: (status) => status,
    loading: () => SyncStatus.idle,
    error: (_, __) => SyncStatus.error,
  );
});
