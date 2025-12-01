import 'package:flutter/material.dart';
import '../../core/utils/accessibility_utils.dart';

/// Widget to display accessibility information (for development)
class AccessibilityChecker extends StatelessWidget {
  final Widget child;
  final bool showOverlay;

  const AccessibilityChecker({
    super.key,
    required this.child,
    this.showOverlay = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!showOverlay) {
      return child;
    }

    return Stack(
      children: [
        child,
        Positioned(bottom: 16, right: 16, child: _AccessibilityInfo()),
      ],
    );
  }
}

class _AccessibilityInfo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isScreenReaderEnabled = AccessibilityUtils.isScreenReaderEnabled(
      context,
    );
    final isBoldTextEnabled = AccessibilityUtils.isBoldTextEnabled(context);
    final textScaleFactor = AccessibilityUtils.getTextScaleFactor(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Accessibility Info',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          _InfoRow(
            'Screen Reader',
            isScreenReaderEnabled ? 'ON' : 'OFF',
            isScreenReaderEnabled ? Colors.green : Colors.red,
          ),
          _InfoRow(
            'Bold Text',
            isBoldTextEnabled ? 'ON' : 'OFF',
            isBoldTextEnabled ? Colors.green : Colors.grey,
          ),
          _InfoRow(
            'Text Scale',
            textScaleFactor.toStringAsFixed(2),
            textScaleFactor > 1.0 ? Colors.orange : Colors.white,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InfoRow(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(color: Colors.white70, fontSize: 10),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Contrast checker widget
class ContrastChecker extends StatelessWidget {
  final Color foreground;
  final Color background;
  final Widget child;

  const ContrastChecker({
    super.key,
    required this.foreground,
    required this.background,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final hasGoodContrast = AccessibilityUtils.hasGoodContrast(
      foreground,
      background,
    );

    if (!hasGoodContrast) {
      // In development, show a warning
      return Stack(
        children: [
          child,
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning, size: 12, color: Colors.white),
            ),
          ),
        ],
      );
    }

    return child;
  }
}
