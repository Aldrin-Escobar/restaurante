import 'package:flutter/material.dart';

/// Accessibility utilities for the app
class AccessibilityUtils {
  AccessibilityUtils._();

  /// Check if screen reader is enabled
  static bool isScreenReaderEnabled(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return mediaQuery.accessibleNavigation;
  }

  /// Check if bold text is enabled
  static bool isBoldTextEnabled(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return mediaQuery.boldText;
  }

  /// Get text scale factor
  static double getTextScaleFactor(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return mediaQuery.textScaleFactor;
  }

  /// Announce message to screen reader
  static void announce(BuildContext context, String message) {
    if (isScreenReaderEnabled(context)) {
      // Use Semantics to announce
      // Note: In Flutter, announcements are typically handled through
      // Semantics widgets with live region properties
      // For immediate announcements, you can use:
      // import 'package:flutter/semantics.dart';
      // SemanticsService.announce(message, TextDirection.ltr);
    }
  }

  /// Create semantic label for price
  static String priceLabel(double price, {String currency = 'soles'}) {
    return '${price.toStringAsFixed(2)} $currency';
  }

  /// Create semantic label for date
  static String dateLabel(DateTime date) {
    return '${date.day} de ${_monthName(date.month)} de ${date.year}';
  }

  /// Create semantic label for time
  static String timeLabel(DateTime time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour horas $minute minutos';
  }

  /// Create semantic label for status
  static String statusLabel(String status) {
    final statusMap = {
      'PENDIENTE': 'Pendiente',
      'EN_PREPARACION': 'En preparación',
      'LISTO': 'Listo',
      'ENTREGADO': 'Entregado',
      'CANCELADO': 'Cancelado',
      'CONFIRMADA': 'Confirmada',
      'COMPLETADA': 'Completada',
    };
    return statusMap[status] ?? status;
  }

  static String _monthName(int month) {
    const months = [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];
    return months[month - 1];
  }

  /// Check if contrast ratio is sufficient
  static bool hasGoodContrast(Color foreground, Color background) {
    final fgLuminance = foreground.computeLuminance();
    final bgLuminance = background.computeLuminance();
    final ratio = (fgLuminance > bgLuminance)
        ? (fgLuminance + 0.05) / (bgLuminance + 0.05)
        : (bgLuminance + 0.05) / (fgLuminance + 0.05);
    // WCAG AA requires 4.5:1 for normal text, 3:1 for large text
    return ratio >= 4.5;
  }

  /// Get accessible text size based on scale factor
  static double getAccessibleTextSize(BuildContext context, double baseSize) {
    final scaleFactor = getTextScaleFactor(context);
    // Clamp scale factor to reasonable limits
    final clampedScale = scaleFactor.clamp(0.8, 2.0);
    return baseSize * clampedScale;
  }

  /// Create semantic label for button
  static String buttonLabel(String text, {String? hint}) {
    if (hint != null) {
      return '$text. $hint';
    }
    return text;
  }

  /// Create semantic label for image
  static String imageLabel(String? description) {
    return description ?? 'Imagen';
  }

  /// Create semantic label for quantity
  static String quantityLabel(int quantity, String item) {
    return quantity == 1 ? '1 $item' : '$quantity ${item}s';
  }
}

/// Accessible widget wrapper
class AccessibleWidget extends StatelessWidget {
  final Widget child;
  final String? label;
  final String? hint;
  final bool excludeSemantics;
  final VoidCallback? onTap;

  const AccessibleWidget({
    super.key,
    required this.child,
    this.label,
    this.hint,
    this.excludeSemantics = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (excludeSemantics) {
      return ExcludeSemantics(child: child);
    }

    Widget result = child;

    if (label != null || hint != null) {
      result = Semantics(
        label: label,
        hint: hint,
        button: onTap != null,
        onTap: onTap,
        child: child,
      );
    }

    return result;
  }
}

/// Accessible icon button
class AccessibleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String label;
  final String? tooltip;
  final Color? color;

  const AccessibleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.label,
    this.tooltip,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      hint: tooltip,
      button: true,
      enabled: onPressed != null,
      child: IconButton(
        icon: Icon(icon),
        onPressed: onPressed,
        tooltip: tooltip ?? label,
        color: color,
      ),
    );
  }
}

/// Accessible text with proper scaling
class AccessibleText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final String? semanticsLabel;

  const AccessibleText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel ?? text,
      child: Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        textScaleFactor: MediaQuery.of(context).textScaleFactor.clamp(0.8, 2.0),
      ),
    );
  }
}
