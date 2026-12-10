import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/app_colors.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final RxBool? obscure;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const CustomTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  OutlineInputBorder buildBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color),
    );
  }

  Widget buildField(bool hidden) {
    final hiddenState = obscure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.dark,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: hidden,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(fontSize: 14, color: AppColors.dark),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 14, color: AppColors.hint),
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            enabledBorder: buildBorder(AppColors.border),
            focusedBorder: buildBorder(AppColors.primary),
            errorBorder: buildBorder(AppColors.error),
            focusedErrorBorder: buildBorder(AppColors.error),
            suffixIcon: hiddenState == null
                ? null
                : IconButton(
                    onPressed: () {
                      hiddenState.value = !hiddenState.value;
                    },
                    icon: Icon(
                      hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: AppColors.subtitle,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hiddenState = obscure;
    if (hiddenState == null) {
      return buildField(false);
    }
    return Obx(() => buildField(hiddenState.value));
  }
}
