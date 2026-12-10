import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'expense_controller.dart';

class BudgetController extends GetxController {
  final SharedPreferences prefs;

  BudgetController(this.prefs);

  final budget = 60000.0.obs;
  final warnAt80 = true.obs;
  final limits = <String, double>{}.obs;

  @override
  void onInit() {
    super.onInit();
    budget.value = prefs.getDouble('budget') ?? 60000;
    warnAt80.value = prefs.getBool('warnAt80') ?? true;
    final savedLimits = prefs.getString('limits');
    if (savedLimits != null) {
      final decoded = jsonDecode(savedLimits) as Map;
      decoded.forEach((key, value) {
        limits[key as String] = (value as num).toDouble();
      });
    } else {
      limits.addAll({
        'Food': 15000.0,
        'Bills': 14000.0,
        'Transport': 6000.0,
        'Shopping': 8000.0,
        'Health': 4000.0,
        'Fun': 4000.0,
      });
    }
  }

  void save() {
    prefs.setDouble('budget', budget.value);
    prefs.setBool('warnAt80', warnAt80.value);
    prefs.setString('limits', jsonEncode(Map<String, double>.from(limits)));
  }

  void saveBudget(double total, bool warn, Map<String, double> newLimits) {
    budget.value = total;
    warnAt80.value = warn;
    limits.clear();
    limits.addAll(newLimits);
    save();
  }

  void clearLimits() {
    limits.clear();
    save();
  }

  void renameLimit(String oldName, String newName) {
    if (limits.containsKey(oldName)) {
      final value = limits.remove(oldName)!;
      limits[newName] = value;
      save();
    }
  }

  String? warningFor(String category) {
    if (!warnAt80.value) {
      return null;
    }
    final expenseController = Get.find<ExpenseController>();
    final now = DateTime.now();
    final spent = expenseController.spentByCategory(now);
    final limit = limits[category] ?? 0;
    final categorySpent = spent[category] ?? 0;
    if (limit > 0 && categorySpent >= limit * 0.8) {
      final percent = (categorySpent / limit * 100).round();
      return 'You have used $percent% of your $category limit';
    }
    final total = expenseController.spentIn(now);
    if (budget.value > 0 && total >= budget.value * 0.8) {
      final percent = (total / budget.value * 100).round();
      return 'You have used $percent% of your monthly budget';
    }
    return null;
  }
}
