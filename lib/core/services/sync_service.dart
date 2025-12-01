import 'dart:async';
import 'dart:convert';
import 'storage_service.dart';
import 'connectivity_service.dart';

/// Types of operations that can be queued
enum OperationType {
  createOrder,
  createReservation,
  cancelReservation,
  updateProfile,
}

/// Represents a pending operation to be synced
class PendingOperation {
  final String id;
  final OperationType type;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  int retryCount;

  PendingOperation({
    required this.id,
    required this.type,
    required this.data,
    required this.createdAt,
    this.retryCount = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'data': data,
    'createdAt': createdAt.toIso8601String(),
    'retryCount': retryCount,
  };

  factory PendingOperation.fromJson(Map<String, dynamic> json) {
    return PendingOperation(
      id: json['id'] as String,
      type: OperationType.values.firstWhere((e) => e.name == json['type']),
      data: Map<String, dynamic>.from(json['data'] as Map),
      createdAt: DateTime.parse(json['createdAt'] as String),
      retryCount: json['retryCount'] as int? ?? 0,
    );
  }
}

/// Service for managing offline operations queue and sync
class SyncService {
  final StorageService _storage;
  final ConnectivityService _connectivity;

  static const String operationsBoxName = 'pending_operations';
  static const int maxRetries = 3;

  final StreamController<SyncStatus> _syncStatusController =
      StreamController<SyncStatus>.broadcast();

  Stream<SyncStatus> get syncStatusStream => _syncStatusController.stream;

  SyncStatus _currentStatus = SyncStatus.idle;
  SyncStatus get currentStatus => _currentStatus;

  StreamSubscription<bool>? _connectivitySubscription;

  SyncService(this._storage, this._connectivity);

  /// Initialize sync service
  Future<void> initialize() async {
    // Listen to connectivity changes
    _connectivitySubscription = _connectivity.connectivityStream.listen((
      isConnected,
    ) {
      if (isConnected) {
        // When connection is restored, attempt to sync
        syncPendingOperations();
      }
    });
  }

  /// Add an operation to the queue
  Future<void> queueOperation(
    OperationType type,
    Map<String, dynamic> data,
  ) async {
    final operation = PendingOperation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      data: data,
      createdAt: DateTime.now(),
    );

    final box = await _storage.openBox(operationsBoxName);
    await box.put(operation.id, jsonEncode(operation.toJson()));

    _updateStatus(SyncStatus.pending);
  }

  /// Get all pending operations
  Future<List<PendingOperation>> getPendingOperations() async {
    try {
      final box = await _storage.openBox(operationsBoxName);
      final operations = <PendingOperation>[];

      for (var i = 0; i < box.length; i++) {
        final operationJson = box.getAt(i) as String?;
        if (operationJson != null) {
          final operation = PendingOperation.fromJson(
            jsonDecode(operationJson) as Map<String, dynamic>,
          );
          operations.add(operation);
        }
      }

      return operations;
    } catch (e) {
      return [];
    }
  }

  /// Get count of pending operations
  Future<int> getPendingOperationsCount() async {
    try {
      final box = await _storage.openBox(operationsBoxName);
      return box.length;
    } catch (e) {
      return 0;
    }
  }

  /// Remove an operation from the queue
  Future<void> removeOperation(String operationId) async {
    final box = await _storage.openBox(operationsBoxName);
    await box.delete(operationId);

    final count = await getPendingOperationsCount();
    if (count == 0) {
      _updateStatus(SyncStatus.idle);
    }
  }

  /// Update an operation in the queue
  Future<void> updateOperation(PendingOperation operation) async {
    final box = await _storage.openBox(operationsBoxName);
    await box.put(operation.id, jsonEncode(operation.toJson()));
  }

  /// Sync all pending operations
  Future<void> syncPendingOperations() async {
    if (!_connectivity.isConnected) {
      return;
    }

    final operations = await getPendingOperations();
    if (operations.isEmpty) {
      _updateStatus(SyncStatus.idle);
      return;
    }

    _updateStatus(SyncStatus.syncing);

    for (final operation in operations) {
      try {
        // Process the operation based on type
        await _processOperation(operation);

        // Remove from queue on success
        await removeOperation(operation.id);
      } catch (e) {
        // Increment retry count
        operation.retryCount++;

        if (operation.retryCount >= maxRetries) {
          // Remove operation after max retries
          await removeOperation(operation.id);
          _updateStatus(SyncStatus.error);
        } else {
          // Update operation with new retry count
          await updateOperation(operation);
        }
      }
    }

    final remainingCount = await getPendingOperationsCount();
    if (remainingCount == 0) {
      _updateStatus(SyncStatus.synced);
      // After a short delay, return to idle
      Future.delayed(const Duration(seconds: 2), () {
        _updateStatus(SyncStatus.idle);
      });
    } else {
      _updateStatus(SyncStatus.error);
    }
  }

  /// Process a single operation
  /// This is a placeholder - actual implementation should be injected
  Future<void> _processOperation(PendingOperation operation) async {
    // This method should be overridden or use callbacks
    // For now, we'll just simulate processing
    await Future.delayed(const Duration(milliseconds: 100));

    // In a real implementation, this would call the appropriate repository method
    // based on operation.type and operation.data
    throw UnimplementedError(
      'Operation processing must be implemented by the caller',
    );
  }

  /// Clear all pending operations
  Future<void> clearAllOperations() async {
    final box = await _storage.openBox(operationsBoxName);
    await box.clear();
    _updateStatus(SyncStatus.idle);
  }

  /// Update sync status
  void _updateStatus(SyncStatus status) {
    _currentStatus = status;
    _syncStatusController.add(status);
  }

  /// Dispose resources
  void dispose() {
    _connectivitySubscription?.cancel();
    _syncStatusController.close();
  }
}

/// Sync status enum
enum SyncStatus { idle, pending, syncing, synced, error }
