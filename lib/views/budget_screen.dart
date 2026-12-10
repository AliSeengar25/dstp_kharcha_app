import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/budget_form_controller.dart';
import '../controllers/category_controller.dart';
import '../controllers/expense_controller.dart';
import '../core/app_colors.dart';
import '../core/helpers.dart';
import '../core/messages.dart';
import '../models/category.dart';
import '../widgets/app_switch.dart';
import '../widgets/custom_button.dart';
import '../widgets/text_input_dialog.dart';

void openBudget() {
  Get.find<BudgetFormController>().prepare();
  Get.to(() => const BudgetScreen());
}

class BudgetScreen extends GetView<BudgetFormController> {
  const BudgetScreen({super.key});

  Future<void> editTotal() async {
    final value = await askNumber('Total budget', controller.total.value);
    if (value != null && value > 0) {
      controller.setTotal(value);
    }
  }

  Future<void> editLimit(String name) async {
    final value = await askNumber(
      'Limit for $name',
      controller.limits[name] ?? 0,
    );
    if (value == null) {
      return;
    }
    controller.setLimit(name, value);
  }

  Future<void> addLimit() async {
    final categories = Get.find<CategoryController>().categories;
    final free = categories
        .where((c) => (controller.limits[c.name] ?? 0) <= 0)
        .toList();
    final AppCategory? picked = await Get.dialog<AppCategory>(
      SimpleDialog(
        title: const Text('Choose category'),
        children: [
          for (final category in free)
            SimpleDialogOption(
              onPressed: () => Get.back(result: category),
              child: Text(category.name),
            ),
        ],
      ),
    );
    if (picked == null) {
      return;
    }
    final value = await askNumber('Limit for ${picked.name}', 0);
    if (value != null && value > 0) {
      controller.setLimit(picked.name, value);
    }
  }

  void onSave() {
    controller.save();
    Get.back();
    showMessage('Budget saved');
  }

  Widget limitRow(String name, double limit, double spent) {
    final double ratio = limit > 0 ? spent / limit : 0;
    Color barColor = AppColors.primary;
    if (ratio >= 0.9) {
      barColor = AppColors.danger;
    } else if (ratio >= 0.8) {
      barColor = AppColors.warning;
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => editLimit(name),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark,
                  ),
                ),
              ),
              Text(
                '${formatAmount(spent)} / ${addCommas(limit.round().toString())}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: ratio >= 0.9 ? FontWeight.w700 : FontWeight.w500,
                  color: ratio >= 0.9 ? AppColors.danger : AppColors.subtitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0).toDouble(),
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.find<CategoryController>();
    final expenseController = Get.find<ExpenseController>();
    final monthName = monthNames[DateTime.now().month - 1];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Icon(
                            Icons.chevron_left,
                            size: 20,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Monthly budget',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.dark,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Obx(() {
                      final spent = expenseController.spentByCategory(
                        DateTime.now(),
                      );
                      final categories = categoryController.categories;
                      final names = categories
                          .map((c) => c.name)
                          .where((name) => (controller.limits[name] ?? 0) > 0)
                          .toList();
                      final hasFree = categories.length > names.length;

                      double given = 0;
                      for (final name in names) {
                        given += controller.limits[name]!;
                      }
                      final total = controller.total.value;
                      final left = total - given;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total budget for $monthName',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                GestureDetector(
                                  onTap: editTotal,
                                  child: Text(
                                    formatAmount(total),
                                    style: const TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  left >= 0
                                      ? '${formatAmount(given)} given to categories · ${formatAmount(left)} not assigned'
                                      : '${formatAmount(given)} given to categories · ${formatAmount(-left)} over budget',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Warn me at 80%',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.dark,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'Get a nudge before you overspend',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.subtitle,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                AppSwitch(
                                  value: controller.warn.value,
                                  onChanged: controller.setWarn,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Limits by category',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.subtitle,
                                ),
                              ),
                              if (hasFree)
                                GestureDetector(
                                  onTap: addLimit,
                                  child: const Text(
                                    '+ Add limit',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: names.isEmpty
                                ? const Text(
                                    'No limits set yet',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.subtitle,
                                    ),
                                  )
                                : Column(
                                    children: [
                                      for (
                                        int i = 0;
                                        i < names.length;
                                        i++
                                      ) ...[
                                        if (i > 0) const SizedBox(height: 16),
                                        limitRow(
                                          names[i],
                                          controller.limits[names[i]]!,
                                          spent[names[i]] ?? 0,
                                        ),
                                      ],
                                    ],
                                  ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      );
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: CustomButton(text: 'Save budget', onPressed: onSave),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
