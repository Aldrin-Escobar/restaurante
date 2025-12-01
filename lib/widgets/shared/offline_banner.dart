import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/connectivity_provider.dart';
import '../../core/providers/sync_provider.dart';
import '../../core/services/sync_service.dart';

/// Banner that shows when the app is offline
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isConnected = ref.watch(isConnectedProvider);
    final syncStatus = ref.watch(currentSyncStatusProvider);
    final pendingOpsAsync = ref.watch(pendingOperationsCountProvider);

    // Don't show banner if connected and no pending operations
    if (isConnected && syncStatus == SyncStatus.idle) {
      return const SizedBox.shrink();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: isConnected ? 0 : 40,
      child: Material(
        color: _getBackgroundColor(isConnected, syncStatus),
        child: SafeArea(
          bottom: false,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(
                  _getIcon(isConnected, syncStatus),
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _getMessage(isConnected, syncStatus, pendingOpsAsync),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (syncStatus == SyncStatus.syncing)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getBackgroundColor(bool isConnected, SyncStatus syncStatus) {
    if (!isConnected) {
      return Colors.red.shade700;
    }

    switch (syncStatus) {
      case SyncStatus.syncing:
        return Colors.orange.shade700;
      case SyncStatus.synced:
        return Colors.green.shade700;
      case SyncStatus.error:
        return Colors.red.shade700;
      case SyncStatus.pending:
        return Colors.orange.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  IconData _getIcon(bool isConnected, SyncStatus syncStatus) {
    if (!isConnected) {
      return Icons.cloud_off;
    }

    switch (syncStatus) {
      case SyncStatus.syncing:
        return Icons.sync;
      case SyncStatus.synced:
        return Icons.cloud_done;
      case SyncStatus.error:
        return Icons.error_outline;
      case SyncStatus.pending:
        return Icons.cloud_upload;
      default:
        return Icons.cloud;
    }
  }

  String _getMessage(
    bool isConnected,
    SyncStatus syncStatus,
    AsyncValue<int> pendingOpsAsync,
  ) {
    if (!isConnected) {
      final pendingCount = pendingOpsAsync.value ?? 0;
      if (pendingCount > 0) {
        return 'Sin conexión - $pendingCount operación(es) pendiente(s)';
      }
      return 'Sin conexión - Mostrando datos guardados';
    }

    switch (syncStatus) {
      case SyncStatus.syncing:
        return 'Sincronizando datos...';
      case SyncStatus.synced:
        return 'Datos sincronizados';
      case SyncStatus.error:
        return 'Error al sincronizar - Reintentando...';
      case SyncStatus.pending:
        final pendingCount = pendingOpsAsync.value ?? 0;
        return '$pendingCount operación(es) pendiente(s)';
      default:
        return '';
    }
  }
}
