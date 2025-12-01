import 'package:intl/intl.dart';

/// Formatting utilities
class Formatters {
  Formatters._();

  /// Format currency (Peruvian Soles)
  static String currency(double amount) {
    return 'S/ ${amount.toStringAsFixed(2)}';
  }

  /// Format date
  static String date(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// Format date (alias for consistency)
  static String formatDate(DateTime dateTime) {
    return date(dateTime);
  }

  /// Format time
  static String time(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  /// Format time (alias for consistency)
  static String formatTime(DateTime dateTime) {
    return time(dateTime);
  }

  /// Format date and time
  static String dateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  /// Format date in Spanish
  static String dateSpanish(DateTime date) {
    final months = [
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
    return '${date.day} de ${months[date.month - 1]} de ${date.year}';
  }
}
