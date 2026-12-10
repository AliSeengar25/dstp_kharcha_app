import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'category_controller.dart';

class CategoryFormController extends GetxController {
  final nameController = TextEditingController();
  final iconIndex = 8.obs;
  final colorIndex = 8.obs;
  final error = ''.obs;
  int? index;

  void prepare(int? categoryIndex) {
    index = categoryIndex;
    error.value = '';
    if (categoryIndex == null) {
      nameController.clear();
      iconIndex.value = 8;
      colorIndex.value = 8;
    } else {
      final category = Get.find<CategoryController>().categories[categoryIndex];
      nameController.text = category.name;
      iconIndex.value = category.iconIndex;
      colorIndex.value = category.colorIndex;
    }
  }

  bool save() {
    final categoryController = Get.find<CategoryController>();
    final current = index;
    final String? result = current == null
        ? categoryController.createCategory(
            nameController.text,
            iconIndex.value,
            colorIndex.value,
          )
        : categoryController.updateCategory(
            current,
            nameController.text,
            iconIndex.value,
            colorIndex.value,
          );
    if (result != null) {
      error.value = result;
      return false;
    }
    return true;
  }
}
