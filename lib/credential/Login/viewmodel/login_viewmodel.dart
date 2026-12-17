// login_viewmodel.dart
// Sign in: client name (gives the client's server) → username + password → Home.
// When the server asks for a second step, the OTP or setup screen takes over.

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/credential/Login/model/login_request_model.dart';
import 'package:erp_app/credential/Login/repository/login_repository.dart';
import 'package:erp_app/credential/Login/viewmodel/session_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class LoginViewModel extends GetxController {
  final LoginRepository _repository = LoginRepository();

  /// From the installed app (pubspec version), empty until read.
  final RxString appVersion = ''.obs;

  // Text Controllers
  final TextEditingController clientController = TextEditingController();
  final TextEditingController userController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Observables
  final RxBool isLoading = false.obs;
  final RxBool hidePassword = true.obs;

  @override
  void onInit() {
    super.onInit();
    AppErrorReporter.guard(() async {
      final version = (await PackageInfo.fromPlatform()).version;
      if (!isClosed) appVersion.value = version;
    }, reason: 'App version');
  }

  @override
  void onClose() {
    clientController.dispose();
    userController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePassword() => hidePassword.toggle();

  /// Opens Forgot password with what is typed so far.
  void forgotPassword() {
    FocusManager.instance.primaryFocus?.unfocus();
    Get.toNamed(
      AppRoutes.forgotPassword,
      arguments: {
        'client': clientController.text.trim(),
        'userName': userController.text.trim(),
      },
    );
  }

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
        if (res.mfaStep.isEmpty || res.pendingToken.isEmpty) {
          return AppToast.show(ApiClient.unreachable, kind: ToastKind.bad);
        }
        // The server asks for a second step.
        passwordController.clear();
        Get.toNamed(
          res.mfaStep == 'enroll' ? AppRoutes.mfaSetup : AppRoutes.otp,
          arguments: {'step': res, 'client': client},
        );
        return;
      }
      await SessionViewModel.to.start(res, client);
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
}
