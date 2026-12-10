import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/category_controller.dart';
import '../controllers/expenses_list_controller.dart';
import '../core/app_colors.dart';
import '../core/helpers.dart';
import '../widgets/expense_tile.dart';

class ExpensesScreen extends GetView<ExpensesListController> {
  const ExpensesScreen({super.key});

  Widget chip(String name) {
    final selected = controller.selectedCategory.value == name;
    return GestureDetector(
      onTap: () => controller.selectCategory(name),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.dark : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.dark : AppColors.border,
          ),
        ),
        child: Text(
          name,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.white : AppColors.dark,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.find<CategoryController>();

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Expenses',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller.searchController,
              onChanged: controller.setQuery,
              style: const TextStyle(fontSize: 14, color: AppColors.dark),
              decoration: InputDecoration(
                hintText: 'Search expenses',
                hintStyle: const TextStyle(fontSize: 14, color: AppColors.hint),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 20,
                  color: AppColors.subtitle,
                ),
                filled: true,
                fillColor: AppColors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Obx(() {
              final month = controller.month.value;
              final total = controller.totalOf(controller.filtered);
              return Row(
                children: [
                  GestureDetector(
                    onTap: () => controller.changeMonth(-1),
                    child: const Icon(
                      Icons.chevron_left,
                      size: 22,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${monthNames[month.month - 1]} ${month.year}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => controller.changeMonth(1),
                    child: const Icon(
                      Icons.chevron_right,
                      size: 22,
                      color: AppColors.dark,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Total ${formatAmount(total)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 12),
            SizedBox(
              height: 36,
              child: Obx(() {
                final names = [
                  'All',
                  ...categoryController.categories.map((c) => c.name),
                ];
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: names.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) => chip(names[index]),
                );
              }),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(() {
                final filtered = controller.filtered;
                final groups = controller.groupByDay(filtered);

                final List<Widget> sections = [];
                groups.forEach((key, items) {
                  final dayTotal = controller.totalOf(items);
                  sections.add(
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            dayLabel(items.first.date),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.subtitle,
                            ),
                          ),
                          Text(
                            formatAmount(dayTotal),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.subtitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                  sections.add(
                    ExpenseCard(
                      children: items
                          .map(
                            (e) => ExpenseTile(
                              expense: e,
                              category: categoryController.categoryFor(
                                e.category,
                              ),
                              subtitle: '${e.category} · ${formatTime(e.date)}',
                            ),
                          )
                          .toList(),
                    ),
                  );
                  sections.add(const SizedBox(height: 14));
                });

                if (sections.isEmpty) {
                  return const Center(
                    child: Text(
                      'No expenses found',
                      style: TextStyle(fontSize: 13, color: AppColors.subtitle),
                    ),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: sections,
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
