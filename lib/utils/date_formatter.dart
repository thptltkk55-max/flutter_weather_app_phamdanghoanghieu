import 'package:intl/intl.dart';

class DateFormatter {
  static const _weekdays = [
    'Thứ 2',
    'Thứ 3',
    'Thứ 4',
    'Thứ 5',
    'Thứ 6',
    'Thứ 7',
    'Chủ nhật',
  ];

  static String time(DateTime dateTime, {required bool use24Hour}) {
    return DateFormat(use24Hour ? 'HH:mm' : 'h:mm a').format(dateTime);
  }

  static String dateTime(DateTime dateTime, {required bool use24Hour}) {
    return '${DateFormat('dd/MM/yyyy').format(dateTime)} ${time(dateTime, use24Hour: use24Hour)}';
  }

  static String day(DateTime dateTime) {
    final today = DateTime.now();
    final dateOnly = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final todayOnly = DateTime(today.year, today.month, today.day);
    if (dateOnly == todayOnly) {
      return 'Hôm nay';
    }
    if (dateOnly == todayOnly.add(const Duration(days: 1))) {
      return 'Ngày mai';
    }
    return _weekdays[dateTime.weekday - 1];
  }
}
