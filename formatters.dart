import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static String date(DateTime? value) {
    if (value == null) return '—';
    return DateFormat('d MMMM yyyy', 'ar').format(value);
  }

  static String dateTime(DateTime? value) {
    if (value == null) return '—';
    return DateFormat('d MMMM yyyy - h:mm a', 'ar').format(value);
  }

  static String percent(int done, int total) {
    if (total == 0) return '0%';
    return '${((done / total) * 100).round()}%';
  }
}
