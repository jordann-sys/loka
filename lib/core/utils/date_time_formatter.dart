import 'package:intl/intl.dart';

/// Human-readable timestamp formatting for freshness and activity logs.
abstract final class DateTimeFormatter {
  static String relativeFreshness(DateTime timestamp, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final diff = current.difference(timestamp);
    if (diff.inSeconds < 45) {
      return 'Just now';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    }
    return DateFormat('MMM d, HH:mm').format(timestamp);
  }

  static String joinedDate(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }
}
