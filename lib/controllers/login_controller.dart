import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/messages.dart';
import 'auth_controller.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final hidePassword = true.obs;

  bool login() {
    final form = formKey.currentState;
    if (form == null || !form.validate()) {
      return false;
    }
    final error = Get.find<AuthController>().login(
      emailController.text.trim(),
      passwordController.text,
    );
    if (error != null) {
      showMessage(error);
      return false;
    }
    emailController.clear();
    passwordController.clear();
    hidePassword.value = true;
    return true;
  }

  void forgotPassword() {
    showMessage('Password reset coming soon');
  }

  void googleSignIn() {
    showMessage('Google sign-in coming soon');
  }
}
