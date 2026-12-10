import '../core/helpers.dart';
import '../models/expense.dart';
import 'confirm_dialog.dart';

Future<bool> showDeleteDialog(Expense expense) {
  final month = monthNames[expense.date.month - 1];
  return showConfirmDialog(
    title: 'Delete this expense?',
    message:
        "${formatAmount(expense.amount)} (${expense.category}) will be removed from your $month total. This can't be undone.",
    confirmText: 'Delete',
  );
}
