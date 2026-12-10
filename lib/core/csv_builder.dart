import '../models/expense.dart';
import 'helpers.dart';

String csvCell(String text) {
  if (text.contains(',') || text.contains('"') || text.contains('\n')) {
    return '"${text.replaceAll('"', '""')}"';
  }
  return text;
}

String buildCsv(List<Expense> expenses) {
  final buffer = StringBuffer(
    'Date,Time,Title,Category,Amount,Paid with,Note\n',
  );
  for (final e in expenses) {
    final month = e.date.month.toString().padLeft(2, '0');
    final day = e.date.day.toString().padLeft(2, '0');
    final amount = e.amount == e.amount.roundToDouble()
        ? e.amount.round().toString()
        : e.amount.toStringAsFixed(2);
    final row = [
      '${e.date.year}-$month-$day',
      formatTime(e.date),
      e.title,
      e.category,
      amount,
      e.paidWith,
      e.note,
    ];
    buffer.writeln(row.map(csvCell).join(','));
  }
  return buffer.toString();
}
