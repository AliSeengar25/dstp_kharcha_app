import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/category.dart';
import 'budget_controller.dart';
import 'expense_controller.dart';

class CategoryController extends GetxController {
  final SharedPreferences prefs;

  CategoryController(this.prefs);

  final categories = <AppCategory>[].obs;

  @override
  void onInit() {
    super.onInit();
    final saved = prefs.getString('categories');
    if (saved != null) {
      final decoded = jsonDecode(saved) as List;
      categories.assignAll(
        decoded
            .map(
              (item) =>
                  AppCategory.fromMap(Map<String, dynamic>.from(item as Map)),
            )
            .toList(),
      );
    } else {
      categories.assignAll(defaultCategories);
      final oldNames = prefs.getStringList('customCategories') ?? [];
      for (final name in oldNames) {
        categories.add(AppCategory(name: name, iconIndex: 8, colorIndex: 8));
      }
    }
  }

  void save() {
    prefs.setString(
      'categories',
      jsonEncode(categories.map((c) => c.toMap()).toList()),
    );
  }

  AppCategory categoryFor(String name) {
    for (final category in categories) {
      if (category.name == name) {
        return category;
      }
    }
    return defaultCategories[7];
  }

  String? addCategory(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    for (final category in categories) {
      if (category.name.toLowerCase() == trimmed.toLowerCase()) {
        return category.name;
      }
    }
    categories.add(AppCategory(name: trimmed, iconIndex: 8, colorIndex: 8));
    save();
    return trimmed;
  }

  String? createCategory(String name, int iconIndex, int colorIndex) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return 'Please enter a name';
    }
    for (final category in categories) {
      if (category.name.toLowerCase() == trimmed.toLowerCase()) {
        return 'This category already exists';
      }
    }
    categories.add(
      AppCategory(name: trimmed, iconIndex: iconIndex, colorIndex: colorIndex),
    );
    save();
    return null;
  }

  String? updateCategory(
    int index,
    String name,
    int iconIndex,
    int colorIndex,
  ) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return 'Please enter a name';
    }
    for (int i = 0; i < categories.length; i++) {
      if (i != index &&
          categories[i].name.toLowerCase() == trimmed.toLowerCase()) {
        return 'This category already exists';
      }
    }
    final oldName = categories[index].name;
    categories[index] = AppCategory(
      name: trimmed,
      iconIndex: iconIndex,
      colorIndex: colorIndex,
    );
    if (oldName != trimmed) {
      Get.find<ExpenseController>().renameCategory(oldName, trimmed);
      Get.find<BudgetController>().renameLimit(oldName, trimmed);
    }
    save();
    return null;
  }

  void reorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final item = categories.removeAt(oldIndex);
    categories.insert(newIndex, item);
    save();
  }
}
