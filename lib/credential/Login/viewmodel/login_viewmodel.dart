// login_viewmodel.dart
// Sign in: client name (gives the client's server) → username + password → Home.
// The OTP screen is kept for the two-step code, which is not connected yet.

import 'dart:async';

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/credential/Login/model/login_request_model.dart';
import 'package:erp_app/credential/Login/repository/login_repository.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginViewModel extends GetxController {
  final LoginRepository _repository = LoginRepository();

  static const int otpLength = 4;
  final String appVersion = '1.0.5';

  // Text Controllers
  final TextEditingController clientController = TextEditingController();
  final TextEditingController userController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();

  // Observables
  final RxBool isLoading = false.obs;
  final RxBool hidePassword = true.obs;
  final RxString otp = ''.obs;
  Timer? _verifyTimer;

  @override
  void onClose() {
    _verifyTimer?.cancel();
    clientController.dispose();
    userController.dispose();
    passwordController.dispose();
    mobileController.dispose();
    super.onClose();
  }

  /// "98250 12•••"
  String get maskedMobile {
    final m = mobileController.text.trim();
    if (m.length < 7) return m;
    return '${m.substring(0, 5)} ${m.substring(5, 7)}•••';
  }

  void togglePassword() => hidePassword.toggle();

  void forgotPassword() =>
      AppToast.show('Forgot password is not connected yet');

  Future<void> signIn() async {
    if (isLoading.value) return;
    final client = clientController.text.trim();
    final userName = userController.text.trim();
    final password = passwordController.text;
    if (client.isEmpty) {
      return AppToast.show('Enter your client name', kind: ToastKind.bad);
    }
    if (userName.isEmpty) {
      return AppToast.show('Enter your username', kind: ToastKind.bad);
    }
    if (password.isEmpty) {
      return AppToast.show('Enter your password', kind: ToastKind.bad);
    }

    FocusManager.instance.primaryFocus?.unfocus();
    isLoading.value = true;
    try {
      await PrefConfig.saveBaseUrl(
        await _repository.getClientUrl(
          ClientUrlRequestModel(clientName: client),
        ),
      );
      final res = await _repository.login(
        LoginRequestModel(
          userName: userName,
          password: password,
          device: await _repository.device(await PrefConfig.installId()),
        ),
      );
      if (res.token.isEmpty) {
        return AppToast.show(
          res.mfaStep.isEmpty
              ? ApiClient.unreachable
              : 'This user needs two-step sign-in, which is not connected yet',
          kind: ToastKind.bad,
        );
      }
      await PrefConfig.saveLoginSession(
        token: res.token,
        expiresAt: res.expiresAt,
        userId: res.user.id,
        userName: res.user.userName,
        displayName: res.user.name,
        role: res.user.role,
        mobileNo: res.user.mobileNo,
        companyName: res.companies.isEmpty ? client : res.companies.first.name,
        finYearName: '',
      );
      // The theme set on the website, for the whole app.
      await ThemeViewModel.to.refresh();
      passwordController.clear();
      Get.offAllNamed(AppRoutes.home);
      AppToast.show('Signed in as ${res.user.name}', kind: ToastKind.ok);
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Sign in');
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not sign in. Please try again.',
        kind: ToastKind.bad,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ── Step 2: OTP keypad ──

  void pressDigit(String d) {
    if (otp.value.length >= otpLength) return;
    otp.value = otp.value + d;
    if (otp.value.length == otpLength) {
      _verifyTimer?.cancel();
      _verifyTimer = Timer(const Duration(milliseconds: 120), verifyOtp);
    }
  }

  void deleteDigit() {
    if (otp.value.isEmpty) return;
    _verifyTimer?.cancel();
    otp.value = otp.value.substring(0, otp.value.length - 1);
  }

  void resendOtp() {
    otp.value = '';
    AppToast.show('A new OTP has been sent');
  }

  void backFromOtp() {
    _verifyTimer?.cancel();
    otp.value = '';
    Get.back();
  }

  void verifyOtp() {
    otp.value = '';
    AppToast.show('Two-step sign-in is not connected yet');
  }
}
