// mfa_viewmodel.dart
// Second step of sign-in ("challenge"): a code from an authenticator app or
// WhatsApp, or a recovery code.

import 'dart:async';

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/credential/Login/model/login_request_model.dart';
import 'package:erp_app/credential/Login/model/login_response_model.dart';
import 'package:erp_app/credential/Login/repository/login_repository.dart';
import 'package:erp_app/credential/Login/viewmodel/session_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MfaViewModel extends GetxController {
  MfaViewModel({LoginResponseModel? step})
    : step = step ?? (Get.arguments as Map)['step'] as LoginResponseModel,
      client = step != null ? '' : '${(Get.arguments as Map)['client']}';

  static const int codeLength = 6;

  /// The login answer that asked for this step.
  final LoginResponseModel step;
  final String client;

  final LoginRepository _repository = LoginRepository();

  final TextEditingController recoveryController = TextEditingController();
  final RxString method = ''.obs;
  final RxString otp = ''.obs;
  final RxString sentTo = ''.obs;
  final RxBool isLoading = false.obs;
  String _codeId = '';
  Timer? _verifyTimer;

  late final List<String> methods = _methods();

  List<String> _methods() {
    final list = [
      for (final m in step.methods)
        if (m == 'totp' || m == 'whatsapp') m,
    ];
    if (list.isEmpty) list.add('totp');
    if (step.recoveryAvailable) list.add('recovery');
    return list;
  }

  static String label(String method) => switch (method) {
    'whatsapp' => 'WhatsApp',
    'recovery' => 'Recovery code',
    _ => 'Authenticator',
  };

  String get whatsappTo =>
      step.whatsappTo.isEmpty ? 'your number' : step.whatsappTo;

  bool get isRecovery => method.value == 'recovery';

  @override
  void onInit() {
    super.onInit();
    method.value = methods.first;
  }

  @override
  void onClose() {
    _verifyTimer?.cancel();
    recoveryController.dispose();
    super.onClose();
  }

  void choose(String m) {
    if (isLoading.value) return;
    _verifyTimer?.cancel();
    otp.value = '';
    method.value = m;
  }

  void pressDigit(String d) {
    if (isLoading.value || otp.value.length >= codeLength) return;
    otp.value = otp.value + d;
    if (otp.value.length == codeLength) {
      _verifyTimer?.cancel();
      _verifyTimer = Timer(const Duration(milliseconds: 120), verify);
    }
  }

  void deleteDigit() {
    if (isLoading.value || otp.value.isEmpty) return;
    _verifyTimer?.cancel();
    otp.value = otp.value.substring(0, otp.value.length - 1);
  }

  Future<void> sendCode() => _run(() async {
    final res = await _repository.sendMfaCode(step.pendingToken);
    if (isClosed) return;
    _codeId = res.codeId;
    otp.value = '';
    sentTo.value = res.sentTo.isEmpty ? whatsappTo : res.sentTo;
    AppToast.show('Code sent on WhatsApp', kind: ToastKind.ok);
  });

  Future<void> verify() async {
    final code = isRecovery ? recoveryController.text.trim() : otp.value;
    if (code.isEmpty) return;
    final byWhatsapp = method.value == 'whatsapp';
    if (byWhatsapp && _codeId.isEmpty) {
      otp.value = '';
      AppToast.show('Tap "Send code" first', kind: ToastKind.bad);
      return;
    }
    await _run(() async {
      final res = await _repository.verifyMfaCode(
        MfaVerifyRequestModel(
          pendingToken: step.pendingToken,
          method: method.value,
          code: code,
          codeId: byWhatsapp ? _codeId : '',
          device: await _repository.device(await PrefConfig.installId()),
        ),
      );
      if (res.token.isEmpty) throw const ApiException(ApiClient.unreachable);
      await SessionViewModel.to.start(res, client);
      Get.offAllNamed(AppRoutes.home);
      AppToast.show('Signed in as ${res.user.name}', kind: ToastKind.ok);
    });
  }

  /// Back to Sign in.
  void back() {
    _verifyTimer?.cancel();
    // An open toast would be closed instead of this screen.
    Get.closeAllSnackbars();
    Get.back();
  }

  /// One call at a time, with the server's words on failure.
  Future<void> _run(Future<void> Function() work) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      await work();
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Two-step sign-in');
      }
      otp.value = '';
      AppToast.show(
        e is ApiException ? e.message : 'Please try again.',
        kind: ToastKind.bad,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
