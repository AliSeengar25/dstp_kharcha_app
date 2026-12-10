import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showMessage(String text) {
  final context = Get.context;
  if (context == null) {
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}
