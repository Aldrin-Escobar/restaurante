import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Widget to show when data is from cache with timestamp
class CachedDataIndicator extends StatelessWidget {
  final DateTime? cacheTimestamp;
  final VoidCallback? onRefresh;

  const CachedDataIndicator({super.key, this.cacheTimestamp, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (cacheTimestamp == null) {
      return const SizedBox.shrink();
    }

    final formattedTime = DateFormat('HH:mm').format(cacheTimestamp!);
    final now = DateTime.now();
    final difference = now.difference(cacheTimestamp!);

    String timeAgo;
    if (difference.inMinutes < 1) {
      timeAgo = 'hace un momento';
    } else if (difference.inMinutes < 60) {
      timeAgo = 'hace ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      timeAgo = 'hace ${difference.inHours} h';
    } else {
      timeAgo = 'hace ${difference.inDays} día(s)';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        border: Border(
          bottom: BorderSide(color: Colors.amber.shade200, width: 1),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: Colors.amber.shade900),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Datos guardados - Actualizado $timeAgo ($formattedTime)',
              style: TextStyle(fontSize: 12, color: Colors.amber.shade900),
            ),
          ),
          if (onRefresh != null)
            TextButton(
              onPressed: onRefresh,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Actualizar',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.amber.shade900,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
