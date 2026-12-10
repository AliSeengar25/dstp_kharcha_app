import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/budget_controller.dart';
import '../controllers/category_controller.dart';
import '../controllers/expense_controller.dart';
import '../controllers/home_controller.dart';
import '../core/app_colors.dart';
import '../core/helpers.dart';
import '../widgets/expense_tile.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning,';
    }
    if (hour < 17) {
      return 'Good afternoon,';
    }
    return 'Good evening,';
  }

  String recentDate(DateTime date) {
    final label = dayLabel(date);
    if (label == 'Today') {
      return 'Today, ${formatTime(date)}';
    }
    return label;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final expenseController = Get.find<ExpenseController>();
    final budgetController = Get.find<BudgetController>();
    final categoryController = Get.find<CategoryController>();

    return SafeArea(
      bottom: false,
      child: Obx(() {
        final now = DateTime.now();
        final spent = expenseController.spentIn(now);
        final budget = budgetController.budget.value;
        final double percent = budget > 0
            ? (spent / budget).clamp(0.0, 1.0).toDouble()
            : 0;
        final double left = spent >= budget ? 0 : budget - spent;
        final recent = expenseController.recent;
        final name = auth.userName.value;
        final initial = name.isEmpty ? 'A' : name[0].toUpperCase();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting(),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.subtitle,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.dark,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${monthNames[now.month - 1]} spending',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatAmount(spent),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percent,
                      minHeight: 7,
                      backgroundColor: const Color.fromRGBO(255, 255, 255, 0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${(percent * 100).round()}% of ${formatAmount(budget)} budget',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.white,
                        ),
                      ),
                      Text(
                        '${formatAmount(left)} left',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dark,
                  ),
                ),
                GestureDetector(
                  onTap: () => Get.find<HomeController>().changeTab(1),
                  child: const Text(
                    'See all',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (recent.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Text(
                  'No expenses yet',
                  style: TextStyle(fontSize: 13, color: AppColors.subtitle),
                ),
              )
            else
              ExpenseCard(
                children: recent
                    .map(
                      (e) => ExpenseTile(
                        expense: e,
                        category: categoryController.categoryFor(e.category),
                        subtitle: '${e.category} · ${recentDate(e.date)}',
                      ),
                    )
                    .toList(),
              ),
          ],
        );
      }),
    );
  }
}
