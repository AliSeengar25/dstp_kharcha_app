import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/category_controller.dart';
import '../controllers/expense_controller.dart';
import '../core/app_colors.dart';
import '../core/helpers.dart';
import '../core/messages.dart';
import '../models/expense.dart';
import '../widgets/category_icon_box.dart';
import '../widgets/custom_button.dart';
import '../widgets/delete_dialog.dart';
import 'add_expense_screen.dart';

class ExpenseDetailScreen extends GetView<ExpenseController> {
  final String expenseId;

  const ExpenseDetailScreen({super.key, required this.expenseId});

  Future<void> confirmDelete(Expense item) async {
    final confirmed = await showDeleteDialog(item);
    if (!confirmed) {
      return;
    }
    Get.back();
    controller.deleteExpense(item.id);
    showMessage('Expense deleted');
  }

  Widget circleButton(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.subtitle,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.dark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget divider() {
    return const Divider(
      height: 1,
      color: AppColors.border,
      indent: 16,
      endIndent: 16,
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.find<CategoryController>();

    return Obx(() {
      final item = controller.byId(expenseId);
      if (item == null) {
        return const Scaffold(body: SizedBox());
      }
      final category = categoryController.categoryFor(item.category);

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
                        circleButton(
                          Icons.chevron_left,
                          AppColors.dark,
                          () => Get.back(),
                        ),
                        const Expanded(
                          child: Center(
                            child: Text(
                              'Expense',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.dark,
                              ),
                            ),
                          ),
                        ),
                        circleButton(
                          Icons.delete_outline,
                          AppColors.danger,
                          () => confirmDelete(item),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                      child: Column(
                        children: [
                          CategoryIconBox(category: category, size: 64),
                          const SizedBox(height: 14),
                          Text(
                            formatAmount(item.amount),
                            style: const TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w800,
                              color: AppColors.dark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.dark,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                infoRow('Category', item.category),
                                divider(),
                                infoRow('Date', fullDate(item.date)),
                                divider(),
                                infoRow('Time', formatTime(item.date)),
                                divider(),
                                infoRow('Paid with', item.paidWith),
                                divider(),
                                infoRow(
                                  'Note',
                                  item.note.isEmpty ? '-' : item.note,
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
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: Column(
                      children: [
                        CustomButton(
                          text: 'Edit expense',
                          onPressed: () => openAddExpense(item),
                        ),
                        const SizedBox(height: 10),
                        CustomButton(
                          text: 'Delete expense',
                          color: AppColors.background,
                          textColor: AppColors.danger,
                          borderColor: AppColors.danger,
                          onPressed: () => confirmDelete(item),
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
    });
  }
}
