import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/helpers.dart';
import '../core/messages.dart';
import '../models/expense.dart';
import 'budget_controller.dart';
import 'category_controller.dart';
import 'expense_controller.dart';

class AddExpenseController extends GetxController {
  final noteController = TextEditingController();
  final amount = '0'.obs;
  final category = 'Food'.obs;
  final date = DateTime.now().obs;
  Expense? editingExpense;
  String? lastWarning;

  bool get editing => editingExpense != null;

  void prepare(Expense? expense) {
    editingExpense = expense;
    lastWarning = null;
    if (expense == null) {
      amount.value = '0';
      category.value = Get.find<CategoryController>().categories.first.name;
      date.value = DateTime.now();
      noteController.clear();
    } else {
      amount.value = amountToText(expense.amount);
      category.value = expense.category;
      date.value = expense.date;
      noteController.text = expense.note;
    }
  }

  String amountToText(double value) {
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    String text = value.toStringAsFixed(2);
    if (text.endsWith('0')) {
      text = text.substring(0, text.length - 1);
    }
    return text;
  }

  String get displayAmount {
    final parts = amount.value.split('.');
    final whole = addCommas(parts[0]);
    if (amount.value.contains('.')) {
      return '$whole.${parts[1]}';
    }
    return whole;
  }

  String get dateLabel {
    final d = date.value;
    final text = '${d.day} ${shortMonths[d.month - 1]} ${d.year}';
    if (isSameDay(d, DateTime.now())) {
      return 'Today, $text';
    }
    return text;
  }

  void onKey(String key) {
    final current = amount.value;
    if (key == 'back') {
      amount.value = current.length <= 1
          ? '0'
          : current.substring(0, current.length - 1);
      return;
    }
    if (key == '.') {
      if (!current.contains('.')) {
        amount.value = '$current.';
      }
      return;
    }
    if (current.contains('.') && current.split('.')[1].length >= 2) {
      return;
    }
    if (current.replaceAll('.', '').length >= 9) {
      return;
    }
    amount.value = current == '0' ? key : current + key;
  }

  void setDate(DateTime picked) {
    date.value = DateTime(
      picked.year,
      picked.month,
      picked.day,
      date.value.hour,
      date.value.minute,
    );
  }

  bool save() {
    final current = amount.value;
    final clean = current.endsWith('.')
        ? current.substring(0, current.length - 1)
        : current;
    final value = double.tryParse(clean) ?? 0;
    if (value <= 0) {
      showMessage('Enter an amount greater than 0');
      return false;
    }
    final note = noteController.text.trim();
    final expenses = Get.find<ExpenseController>();
    final old = editingExpense;

    if (old != null) {
      String title = note.isEmpty ? category.value : note;
      if (note == old.note && old.title != old.category) {
        title = old.title;
      }
      expenses.updateExpense(
        Expense(
          id: old.id,
          title: title,
          amount: value,
          category: category.value,
          date: date.value,
          note: note,
          paidWith: old.paidWith,
        ),
      );
    } else {
      expenses.addExpense(
        title: note.isEmpty ? category.value : note,
        amount: value,
        category: category.value,
        date: date.value,
        note: note,
      );
    }
    lastWarning = Get.find<BudgetController>().warningFor(category.value);
    return true;
  }
}
