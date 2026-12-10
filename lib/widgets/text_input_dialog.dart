import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

Future<String?> askText({
  required String title,
  String hint = '',
  String initial = '',
  String? prefix,
  bool numbersOnly = false,
  String confirmText = 'Save',
}) {
  final controller = TextEditingController(text: initial);
  return Get.dialog<String>(
    AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: numbersOnly ? TextInputType.number : TextInputType.text,
        inputFormatters: numbersOnly
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        textCapitalization: numbersOnly
            ? TextCapitalization.none
            : TextCapitalization.words,
        decoration: InputDecoration(hintText: hint, prefixText: prefix),
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Get.back(result: controller.text),
          child: Text(confirmText),
        ),
      ],
    ),
  );
}

Future<double?> askNumber(String title, double current) async {
  final text = await askText(
    title: title,
    initial: current > 0 ? current.round().toString() : '',
    prefix: 'Rs ',
    numbersOnly: true,
  );
  if (text == null) {
    return null;
  }
  return double.tryParse(text) ?? 0;
}
