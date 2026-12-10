import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/category_form_controller.dart';
import '../core/app_colors.dart';
import '../models/category.dart';
import 'custom_button.dart';
import 'custom_text_field.dart';

void openCategoryEditor([int? index]) {
  Get.find<CategoryFormController>().prepare(index);
  Get.bottomSheet(
    const CategoryEditSheet(),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
}

class CategoryEditSheet extends GetView<CategoryFormController> {
  const CategoryEditSheet({super.key});

  void onSave() {
    if (controller.save()) {
      Get.back();
    }
  }

  Widget sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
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

  Widget colorDot(int index) {
    final selected = controller.colorIndex.value == index;
    return GestureDetector(
      onTap: () {
        controller.colorIndex.value = index;
      },
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: colorOptions[index].chart,
          shape: BoxShape.circle,
        ),
        child: selected
            ? const Icon(Icons.check, size: 18, color: AppColors.white)
            : null,
      ),
    );
  }

  Widget iconBox(int index) {
    final selected = controller.iconIndex.value == index;
    final option = colorOptions[controller.colorIndex.value];
    return GestureDetector(
      onTap: () {
        controller.iconIndex.value = index;
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: selected ? option.background : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Icon(
          iconOptions[index],
          size: 20,
          color: selected ? option.foreground : AppColors.subtitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD1D5DB),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            controller.index == null
                                ? 'New category'
                                : 'Edit category',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.dark,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Get.back(),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: AppColors.border,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 16,
                              color: AppColors.dark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    CustomTextField(
                      label: 'Name',
                      hint: 'Category name',
                      controller: controller.nameController,
                    ),
                    Obx(
                      () => controller.error.value.isEmpty
                          ? const SizedBox()
                          : Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                controller.error.value,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                    ),
                    sectionLabel('Color'),
                    Obx(
                      () => Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (int i = 0; i < colorOptions.length; i++)
                            colorDot(i),
                        ],
                      ),
                    ),
                    sectionLabel('Icon'),
                    Obx(
                      () => Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (int i = 0; i < iconOptions.length; i++)
                            iconBox(i),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    CustomButton(text: 'Save', onPressed: onSave),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
