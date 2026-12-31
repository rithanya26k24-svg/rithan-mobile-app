abstract final class DateFormatters {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const List<String> _weekdays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];

  static String shortDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    return '${_weekdays[dt.weekday - 1]}, $day ${_months[dt.month - 1]}';
  }

  static String fullDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    return '$day ${_months[dt.month - 1]} ${dt.year}';
  }

  static String time(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$min $period';
  }

  static String dateTime(DateTime dt) => '${shortDate(dt)} • ${time(dt)}';
}
