import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/add_expense_controller.dart';
import '../controllers/category_controller.dart';
import '../core/app_colors.dart';
import '../core/messages.dart';
import '../models/expense.dart';
import '../widgets/category_icon_box.dart';
import '../widgets/category_sheet.dart';
import '../widgets/custom_button.dart';
import '../widgets/number_pad.dart';

void openAddExpense([Expense? expense]) {
  Get.find<AddExpenseController>().prepare(expense);
  Get.to(() => const AddExpenseScreen(), fullscreenDialog: expense == null);
}

class AddExpenseScreen extends GetView<AddExpenseController> {
  const AddExpenseScreen({super.key});

  Future<void> pickCategory() async {
    final result = await showCategorySheet(controller.category.value);
    if (result != null) {
      controller.category.value = result;
    }
  }

  Future<void> pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: controller.date.value,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      controller.setDate(picked);
    }
  }

  void onSave() {
    if (controller.save()) {
      final warning = controller.lastWarning;
      Get.back();
      if (warning != null) {
        showMessage(warning);
      }
    }
  }

  Widget rowLabel(String text) {
    return SizedBox(
      width: 70,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.subtitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.find<CategoryController>();
    final editing = controller.editing;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Column(
                      children: [
                        Row(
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
                                child: Icon(
                                  editing ? Icons.chevron_left : Icons.close,
                                  size: 20,
                                  color: AppColors.dark,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  editing ? 'Edit expense' : 'Add expense',
                                  style: const TextStyle(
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
                        const SizedBox(height: 22),
                        const Text(
                          'Amount',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.subtitle,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Obx(
                          () => FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                const Text(
                                  'Rs',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.subtitle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  controller.displayAmount,
                                  style: const TextStyle(
                                    fontSize: 46,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: pickCategory,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  child: Obx(() {
                                    final name = controller.category.value;
                                    return Row(
                                      children: [
                                        rowLabel('Category'),
                                        CategoryIconBox(
                                          category: categoryController
                                              .categoryFor(name),
                                          size: 28,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            name,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.dark,
                                            ),
                                          ),
                                        ),
                                        const Icon(
                                          Icons.chevron_right,
                                          size: 20,
                                          color: AppColors.subtitle,
                                        ),
                                      ],
                                    );
                                  }),
                                ),
                              ),
                              const Divider(
                                height: 1,
                                color: AppColors.border,
                                indent: 16,
                                endIndent: 16,
                              ),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => pickDate(context),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  child: Row(
                                    children: [
                                      rowLabel('Date'),
                                      Expanded(
                                        child: Obx(
                                          () => Text(
                                            controller.dateLabel,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.dark,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right,
                                        size: 20,
                                        color: AppColors.subtitle,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const Divider(
                                height: 1,
                                color: AppColors.border,
                                indent: 16,
                                endIndent: 16,
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                child: Row(
                                  children: [
                                    rowLabel('Note'),
                                    Expanded(
                                      child: TextField(
                                        controller: controller.noteController,
                                        textCapitalization:
                                            TextCapitalization.sentences,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColors.dark,
                                        ),
                                        decoration: const InputDecoration(
                                          hintText: 'Add a note',
                                          hintStyle: TextStyle(
                                            fontSize: 14,
                                            color: AppColors.hint,
                                          ),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 0, 15, 16),
                  child: Column(
                    children: [
                      NumberPad(onKey: controller.onKey),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: CustomButton(
                          text: editing ? 'Save changes' : 'Save expense',
                          onPressed: onSave,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
