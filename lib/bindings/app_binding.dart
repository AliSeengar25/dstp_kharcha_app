import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controllers/add_expense_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/budget_controller.dart';
import '../controllers/budget_form_controller.dart';
import '../controllers/category_controller.dart';
import '../controllers/category_form_controller.dart';
import '../controllers/category_sheet_controller.dart';
import '../controllers/expense_controller.dart';
import '../controllers/expenses_list_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/login_controller.dart';
import '../controllers/settings_controller.dart';
import '../controllers/signup_controller.dart';
import '../controllers/summary_controller.dart';

class AppBinding extends Bindings {
  final SharedPreferences prefs;

  AppBinding(this.prefs);

  @override
  void dependencies() {
    Get.put(AuthController(prefs), permanent: true);
    Get.put(CategoryController(prefs), permanent: true);
    Get.put(ExpenseController(prefs), permanent: true);
    Get.put(BudgetController(prefs), permanent: true);
    Get.put(SettingsController(prefs), permanent: true);
    Get.put(HomeController(), permanent: true);
    Get.put(ExpensesListController(), permanent: true);
    Get.put(SummaryController(), permanent: true);
    Get.put(AddExpenseController(), permanent: true);
    Get.put(CategorySheetController(), permanent: true);
    Get.put(CategoryFormController(), permanent: true);
    Get.put(BudgetFormController(), permanent: true);
    Get.put(LoginController(), permanent: true);
    Get.put(SignupController(), permanent: true);
  }
}
