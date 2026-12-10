import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/expense.dart';
import 'expense_controller.dart';

class ExpensesListController extends GetxController {
  final searchController = TextEditingController();
  final query = ''.obs;
  final selectedCategory = 'All'.obs;
  final month = DateTime(DateTime.now().year, DateTime.now().month).obs;

  void changeMonth(int step) {
    final current = month.value;
    month.value = DateTime(current.year, current.month + step);
  }

  void setQuery(String value) {
    query.value = value.trim();
  }

  void selectCategory(String name) {
    selectedCategory.value = name;
  }

  List<Expense> get filtered {
    final search = query.value.toLowerCase();
    final current = month.value;
    final category = selectedCategory.value;
    return Get.find<ExpenseController>().expenses.where((e) {
      final sameMonth =
          e.date.year == current.year && e.date.month == current.month;
      final matchCategory = category == 'All' || e.category == category;
      final matchSearch =
          search.isEmpty ||
          e.title.toLowerCase().contains(search) ||
          e.note.toLowerCase().contains(search) ||
          e.category.toLowerCase().contains(search);
      return sameMonth && matchCategory && matchSearch;
    }).toList();
  }

  double totalOf(List<Expense> list) {
    double total = 0;
    for (final e in list) {
      total += e.amount;
    }
    return total;
  }

  Map<String, List<Expense>> groupByDay(List<Expense> list) {
    final groups = <String, List<Expense>>{};
    for (final e in list) {
      final key = '${e.date.year}-${e.date.month}-${e.date.day}';
      groups.putIfAbsent(key, () => []).add(e);
    }
    return groups;
  }
}
