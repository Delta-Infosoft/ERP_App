// forgot_password_viewmodel.dart
// Step 1: client name + username → the server e-mails a code.
// Step 2: code + new password → back to Sign in.

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/credential/Login/model/login_request_model.dart';
import 'package:erp_app/credential/Login/repository/login_repository.dart';
import 'package:erp_app/credential/Login/viewmodel/login_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordViewModel extends GetxController {
  final LoginRepository _repository = LoginRepository();

  final TextEditingController clientController = TextEditingController();
  final TextEditingController userController = TextEditingController();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool hidePassword = true.obs;

  /// The server's words after the code is sent; empty = step 1.
  final RxString sentMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      clientController.text = args['client']?.toString() ?? '';
      userController.text = args['userName']?.toString() ?? '';
    }
  }

  @override
  void onClose() {
    clientController.dispose();
    userController.dispose();
    codeController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.onClose();
  }

  void togglePassword() => hidePassword.toggle();

  /// Back to step 1, to correct the client name or username.
  void changeUser() {
    codeController.clear();
    passwordController.clear();
    confirmController.clear();
    sentMessage.value = '';
  }

  void _missing(String text) => AppToast.show(text, kind: ToastKind.bad);

  Future<void> sendCode() async {
    final client = clientController.text.trim();
    final userName = userController.text.trim();
    if (client.isEmpty) return _missing('Enter your client name');
    if (userName.isEmpty) return _missing('Enter your username');

    await _run(() async {
      await PrefConfig.saveBaseUrl(
        await _repository.getClientUrl(
          ClientUrlRequestModel(clientName: client),
        ),
      );
      final res = await _repository.forgotPassword(
        ForgotPasswordRequestModel(userName: userName),
      );
      if (isClosed) return;
      sentMessage.value = res.message.isEmpty
          ? 'Check your e-mail for the code.'
          : res.message;
    });
  }

  Future<void> resetPassword() async {
    final userName = userController.text.trim();
    final code = codeController.text.trim();
    final password = passwordController.text;
    if (code.isEmpty) return _missing('Enter the code from your e-mail');
    if (password.isEmpty) return _missing('Enter a new password');
    if (password != confirmController.text) {
      return _missing('The two passwords do not match');
    }

    await _run(() async {
      final res = await _repository.resetPassword(
        ResetPasswordRequestModel(
          userName: userName,
          otp: code,
          password: password,
        ),
      );
      if (isClosed) return;
      // Sign in already filled, except the password.
      if (Get.isRegistered<LoginViewModel>()) {
        final login = Get.find<LoginViewModel>();
        login.clientController.text = clientController.text.trim();
        login.userController.text = userName;
        login.passwordController.clear();
      }
      // An open toast would be closed instead of this screen.
      Get.closeAllSnackbars();
      Get.back();
      AppToast.show(
        res.message.isEmpty ? 'Password changed. Sign in.' : res.message,
        kind: ToastKind.ok,
      );
    });
  }

  /// One call at a time, with the server's words on failure.
  Future<void> _run(Future<void> Function() work) async {
    if (isLoading.value) return;
    FocusManager.instance.primaryFocus?.unfocus();
    isLoading.value = true;
    try {
      await work();
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Forgot password');
      }
      _missing(e is ApiException ? e.message : 'Please try again.');
    } finally {
      isLoading.value = false;
    }
  }
}
