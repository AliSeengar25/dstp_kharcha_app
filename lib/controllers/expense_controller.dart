import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense.dart';

class ExpenseController extends GetxController {
  final SharedPreferences prefs;

  ExpenseController(this.prefs);

  final items = <Expense>[].obs;

  List<Expense> get expenses {
    final list = List<Expense>.from(items);
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<Expense> get recent {
    return expenses.take(5).toList();
  }

  Expense? byId(String id) {
    for (final e in items) {
      if (e.id == id) {
        return e;
      }
    }
    return null;
  }

  List<Expense> demoExpenses() {
    final now = DateTime.now();
    return [
      Expense(
        id: '1',
        title: 'Biryani lunch',
        amount: 850,
        category: 'Food',
        date: DateTime(now.year, now.month, now.day, 13, 15),
        note: 'Lunch with Hamza',
      ),
      Expense(
        id: '2',
        title: 'Careem ride',
        amount: 620,
        category: 'Transport',
        date: DateTime(now.year, now.month, now.day, 9, 40),
        note: '',
      ),
      Expense(
        id: '3',
        title: 'Pharmacy',
        amount: 940,
        category: 'Health',
        date: DateTime(now.year, now.month, now.day - 1, 18, 30),
        note: '',
      ),
      Expense(
        id: '4',
        title: 'Daraz order',
        amount: 3200,
        category: 'Shopping',
        date: DateTime(now.year, now.month, now.day - 1, 14, 10),
        note: '',
      ),
      Expense(
        id: '5',
        title: 'K-Electric bill',
        amount: 7400,
        category: 'Bills',
        date: DateTime(now.year, now.month, now.day - 3, 11, 0),
        note: '',
      ),
      Expense(
        id: '6',
        title: 'Cinema tickets',
        amount: 1600,
        category: 'Fun',
        date: DateTime(now.year, now.month, now.day - 3, 20, 0),
        note: '',
      ),
    ];
  }

  @override
  void onInit() {
    super.onInit();
    final saved = prefs.getString('expenses');
    if (saved == null) {
      items.assignAll(demoExpenses());
      save();
    } else {
      final decoded = jsonDecode(saved) as List;
      items.assignAll(
        decoded
            .map(
              (item) => Expense.fromMap(Map<String, dynamic>.from(item as Map)),
            )
            .toList(),
      );
    }
  }

  void save() {
    prefs.setString(
      'expenses',
      jsonEncode(items.map((e) => e.toMap()).toList()),
    );
  }

  void addExpense({
    required String title,
    required double amount,
    required String category,
    required DateTime date,
    required String note,
  }) {
    items.add(
      Expense(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        amount: amount,
        category: category,
        date: date,
        note: note,
      ),
    );
    save();
  }

  void updateExpense(Expense updated) {
    final index = items.indexWhere((e) => e.id == updated.id);
    if (index == -1) {
      return;
    }
    items[index] = updated;
    save();
  }

  void deleteExpense(String id) {
    items.removeWhere((e) => e.id == id);
    save();
  }

  void deleteAll() {
    items.clear();
    save();
  }

  void renameCategory(String oldName, String newName) {
    for (int i = 0; i < items.length; i++) {
      final e = items[i];
      if (e.category == oldName) {
        items[i] = Expense(
          id: e.id,
          title: e.title == oldName ? newName : e.title,
          amount: e.amount,
          category: newName,
          date: e.date,
          note: e.note,
          paidWith: e.paidWith,
        );
      }
    }
    save();
  }

  double spentIn(DateTime month) {
    double total = 0;
    for (final e in items) {
      if (e.date.year == month.year && e.date.month == month.month) {
        total += e.amount;
      }
    }
    return total;
  }

  Map<String, double> spentByCategory(DateTime month) {
    final result = <String, double>{};
    for (final e in items) {
      if (e.date.year == month.year && e.date.month == month.month) {
        result[e.category] = (result[e.category] ?? 0) + e.amount;
      }
    }
    return result;
  }
}
