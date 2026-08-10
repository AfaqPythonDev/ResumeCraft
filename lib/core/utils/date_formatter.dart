import 'package:intl/intl.dart';

class DateFormatter {
  /// Converts ISO string "yyyy-MM" to readable "Jan 2022"
  static String formatMonthYear(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';
    try {
      final parts = isoDate.split('-');
      if (parts.length == 2) {
        final year = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final dt = DateTime(year, month);
        return DateFormat('MMM yyyy').format(dt);
      }
    } catch (_) {}
    return isoDate;
  }

  /// Formats date range: "Jan 2022 – Present" or "Jan 2020 – Dec 2023"
  static String formatDateRange({
    required String? startDateIso,
    required String? endDateIso,
    required bool isCurrent,
  }) {
    final start = formatMonthYear(startDateIso);
    if (start.isEmpty) return '';
    if (isCurrent) return '$start – Present';
    final end = formatMonthYear(endDateIso);
    if (end.isEmpty) return start;
    return '$start – $end';
  }
}
