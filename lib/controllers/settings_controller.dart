import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/csv_builder.dart';
import '../core/csv_saver.dart';
import '../core/messages.dart';
import 'budget_controller.dart';
import 'expense_controller.dart';
import 'home_controller.dart';

class SettingsController extends GetxController {
  final SharedPreferences prefs;

  SettingsController(this.prefs);

  final darkMode = false.obs;
  final dailyReminder = true.obs;

  @override
  void onInit() {
    super.onInit();
    darkMode.value = prefs.getBool('darkMode') ?? false;
    dailyReminder.value = prefs.getBool('dailyReminder') ?? true;
  }

  void setDarkMode(bool value) {
    darkMode.value = value;
    prefs.setBool('darkMode', value);
  }

  void setDailyReminder(bool value) {
    dailyReminder.value = value;
    prefs.setBool('dailyReminder', value);
  }

  Future<void> exportCsv() async {
    final expenses = Get.find<ExpenseController>().expenses;
    if (expenses.isEmpty) {
      showMessage('No expenses to export');
      return;
    }
    final downloaded = await saveCsv(buildCsv(expenses));
    showMessage(
      downloaded ? 'Expenses exported as CSV' : 'CSV copied to clipboard',
    );
  }

  void deleteAllData() {
    Get.find<ExpenseController>().deleteAll();
    Get.find<BudgetController>().clearLimits();
    showMessage('All data deleted');
  }

  void logOut() {
    Get.find<HomeController>().changeTab(0);
  }
}
