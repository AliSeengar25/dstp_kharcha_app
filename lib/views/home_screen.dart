import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../core/app_colors.dart';
import '../widgets/custom_bottom_nav.dart';
import 'add_expense_screen.dart';
import 'expenses_screen.dart';
import 'home_tab.dart';
import 'settings_screen.dart';
import 'summary_screen.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  static const List<Widget> pages = [
    HomeTab(),
    ExpensesScreen(),
    SummaryScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Column(
            children: [
              Expanded(
                child: Obx(
                  () => IndexedStack(
                    index: controller.currentIndex.value,
                    children: pages,
                  ),
                ),
              ),
              Obx(
                () => CustomBottomNav(
                  currentIndex: controller.currentIndex.value,
                  onAddTap: () => openAddExpense(),
                  onTap: controller.changeTab,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
