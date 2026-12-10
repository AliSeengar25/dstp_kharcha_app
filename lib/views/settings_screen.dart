import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/budget_controller.dart';
import '../controllers/category_controller.dart';
import '../controllers/settings_controller.dart';
import '../core/app_colors.dart';
import '../core/helpers.dart';
import '../widgets/app_switch.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/expense_tile.dart';
import '../widgets/text_input_dialog.dart';
import 'budget_screen.dart';
import 'categories_screen.dart';
import 'splash_screen.dart';

class SettingsScreen extends GetView<SettingsController> {
  const SettingsScreen({super.key});

  Future<void> editName() async {
    final auth = Get.find<AuthController>();
    final name = await askText(
      title: 'Edit name',
      hint: 'Your name',
      initial: auth.userName.value,
    );
    if (name != null && name.trim().isNotEmpty) {
      auth.setUserName(name.trim());
    }
  }

  Future<void> deleteAll() async {
    final confirmed = await showConfirmDialog(
      title: 'Delete all data?',
      message: "All your expenses and category limits will be removed from this device. This can't be undone.",
      confirmText: 'Delete',
    );
    if (confirmed) {
      controller.deleteAllData();
    }
  }

  void logOut() {
    controller.logOut();
    Get.offAll(() => const SplashScreen());
  }

  Widget sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10, left: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.subtitle,
        ),
      ),
    );
  }

  Widget settingRow({
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color titleColor = AppColors.dark,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.subtitle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget valueWithArrow(String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 12.5, color: AppColors.subtitle),
        ),
        const SizedBox(width: 4),
        const Icon(Icons.chevron_right, size: 20, color: AppColors.subtitle),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final budgetController = Get.find<BudgetController>();
    final categoryController = Get.find<CategoryController>();

    return SafeArea(
      bottom: false,
      child: Obx(() {
        final name = auth.userName.value;
        final initial = name.isEmpty ? 'A' : name[0].toUpperCase();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          children: [
            const Text(
              'Settings',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.dark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Data saved on this device',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.subtitle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: editName,
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Text(
                        'Edit',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            sectionLabel('Preferences'),
            ExpenseCard(
              children: [
                settingRow(
                  title: 'Currency',
                  trailing: const Text(
                    'Pakistani Rupee (Rs)',
                    style: TextStyle(fontSize: 12.5, color: AppColors.subtitle),
                  ),
                ),
                settingRow(
                  title: 'Monthly budget',
                  trailing: valueWithArrow(
                    formatAmount(budgetController.budget.value),
                  ),
                  onTap: openBudget,
                ),
                settingRow(
                  title: 'Categories',
                  trailing: valueWithArrow(
                    '${categoryController.categories.length}',
                  ),
                  onTap: () {
                    Get.to(() => const CategoriesScreen());
                  },
                ),
                settingRow(
                  title: 'Dark mode',
                  trailing: AppSwitch(
                    value: controller.darkMode.value,
                    onChanged: controller.setDarkMode,
                  ),
                ),
                settingRow(
                  title: 'Daily reminder',
                  subtitle: 'Every day at 9:00 PM',
                  trailing: AppSwitch(
                    value: controller.dailyReminder.value,
                    onChanged: controller.setDailyReminder,
                  ),
                ),
              ],
            ),
            sectionLabel('Your data'),
            ExpenseCard(
              children: [
                settingRow(
                  title: 'Export as CSV',
                  trailing: const Icon(
                    Icons.file_download_outlined,
                    size: 20,
                    color: AppColors.subtitle,
                  ),
                  onTap: controller.exportCsv,
                ),
                settingRow(
                  title: 'Log out',
                  trailing: const Icon(
                    Icons.logout,
                    size: 20,
                    color: AppColors.subtitle,
                  ),
                  onTap: logOut,
                ),
                settingRow(
                  title: 'Delete all data',
                  titleColor: AppColors.danger,
                  trailing: const Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: AppColors.danger,
                  ),
                  onTap: deleteAll,
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Center(
              child: Text(
                'Kharcha 1.0',
                style: TextStyle(fontSize: 11.5, color: AppColors.subtitle),
              ),
            ),
          ],
        );
      }),
    );
  }
}
