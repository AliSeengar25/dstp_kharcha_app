import 'package:get/get.dart';

import 'budget_controller.dart';

class BudgetFormController extends GetxController {
  final total = 60000.0.obs;
  final warn = true.obs;
  final limits = <String, double>{}.obs;

  void prepare() {
    final budget = Get.find<BudgetController>();
    total.value = budget.budget.value;
    warn.value = budget.warnAt80.value;
    limits.clear();
    limits.addAll(Map<String, double>.from(budget.limits));
  }

  void setTotal(double value) {
    total.value = value;
  }

  void setWarn(bool value) {
    warn.value = value;
  }

  void setLimit(String name, double value) {
    if (value <= 0) {
      limits.remove(name);
    } else {
      limits[name] = value;
    }
  }

  void save() {
    Get.find<BudgetController>().saveBudget(
      total.value,
      warn.value,
      Map<String, double>.from(limits),
    );
  }
}
