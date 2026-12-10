const List<String> monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> shortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String addCommas(String digits) {
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String formatAmount(double value) {
  if (value == value.roundToDouble()) {
    return 'Rs ${addCommas(value.round().toString())}';
  }
  final parts = value.toStringAsFixed(2).split('.');
  return 'Rs ${addCommas(parts[0])}.${parts[1]}';
}

String formatTime(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $period';
}

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String dayLabel(DateTime date) {
  final now = DateTime.now();
  if (isSameDay(date, now)) {
    return 'Today';
  }
  if (isSameDay(date, DateTime(now.year, now.month, now.day - 1))) {
    return 'Yesterday';
  }
  return '${date.day} ${shortMonths[date.month - 1]}';
}

const List<String> weekdayNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

String fullDate(DateTime date) {
  return '${weekdayNames[date.weekday - 1]}, ${date.day} ${shortMonths[date.month - 1]} ${date.year}';
}

String shortAmount(double value) {
  if (value >= 1000) {
    String text = (value / 1000).toStringAsFixed(1);
    if (text.endsWith('.0')) {
      text = text.substring(0, text.length - 2);
    }
    return '${text}k';
  }
  return value.round().toString();
}
