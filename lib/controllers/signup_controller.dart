import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/messages.dart';
import 'auth_controller.dart';

class SignupController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final hidePassword = true.obs;
  final agreed = true.obs;

  bool createAccount() {
    final form = formKey.currentState;
    if (form == null || !form.validate()) {
      return false;
    }
    if (!agreed.value) {
      showMessage('Please accept the Terms and Privacy Policy');
      return false;
    }
    Get.find<AuthController>().register(
      nameController.text.trim(),
      emailController.text.trim(),
      passwordController.text,
    );
    nameController.clear();
    emailController.clear();
    passwordController.clear();
    hidePassword.value = true;
    return true;
  }
}
