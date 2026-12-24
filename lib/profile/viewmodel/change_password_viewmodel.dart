// change_password_viewmodel.dart
// Current password + new password (twice) → back to Profile.

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/credential/Login/repository/session_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChangePasswordViewModel extends GetxController {
  final SessionRepository _repository = SessionRepository();

  final TextEditingController currentController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool hidePassword = true.obs;

  @override
  void onClose() {
    currentController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.onClose();
  }

  void togglePassword() => hidePassword.toggle();

  void _bad(String text) => AppToast.show(text, kind: ToastKind.bad);

  Future<void> save() async {
    if (isLoading.value) return;
    final current = currentController.text;
    final password = passwordController.text;
    if (current.isEmpty) return _bad('Enter your current password');
    if (password.isEmpty) return _bad('Enter a new password');
    if (password != confirmController.text) {
      return _bad('The two passwords do not match');
    }

    FocusManager.instance.primaryFocus?.unfocus();
    isLoading.value = true;
    try {
      final res = await _repository.changePassword(current, password);
      if (isClosed) return;
      // An open toast would be closed instead of this screen.
      Get.closeAllSnackbars();
      Get.back();
      AppToast.show(
        res.message.isEmpty ? 'Password changed.' : res.message,
        kind: ToastKind.ok,
      );
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Change password');
      }
      _bad(e is ApiException ? e.message : 'Please try again.');
    } finally {
      isLoading.value = false;
    }
  }
}
