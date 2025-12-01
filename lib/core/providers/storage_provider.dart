import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';

/// Global instance of StorageService (initialized in main.dart)
StorageService? _storageServiceInstance;

/// Set the initialized storage service instance
void setStorageServiceInstance(StorageService service) {
  _storageServiceInstance = service;
}

/// Provider for StorageService
final storageServiceProvider = Provider<StorageService>((ref) {
  if (_storageServiceInstance == null) {
    throw StateError(
      'StorageService not initialized. Call setStorageServiceInstance() first.',
    );
  }
  return _storageServiceInstance!;
});
