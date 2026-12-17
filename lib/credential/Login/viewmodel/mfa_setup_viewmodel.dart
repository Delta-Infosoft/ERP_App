// mfa_setup_viewmodel.dart
// First-time setup of the second step ("enroll"): choose a method, confirm a code,
// then keep the recovery codes (shown once).

import 'dart:convert';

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
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class MfaSetupViewModel extends GetxController {
  MfaSetupViewModel()
    : step = (Get.arguments as Map)['step'] as LoginResponseModel,
      client = '${(Get.arguments as Map)['client']}';

  /// The login answer that asked for this step.
  final LoginResponseModel step;
  final String client;

  final LoginRepository _repository = LoginRepository();

  final TextEditingController codeController = TextEditingController();
  final RxBool isLoading = false.obs;

  /// Empty until chosen: totp or whatsapp.
  final RxString method = ''.obs;
  final Rxn<TotpSetupModel> totp = Rxn<TotpSetupModel>();
  final RxString sentTo = ''.obs;
  final RxList<String> recoveryCodes = <String>[].obs;
  String _codeId = '';

  late final List<String> methods = [
    if (step.methods.isEmpty || step.methods.contains('totp')) 'totp',
    if (step.whatsappAvailable) 'whatsapp',
  ];

  /// The QR picture, when the server sends it as an image.
  Uint8List? get qrImage {
    final qr = totp.value?.qr ?? '';
    final comma = qr.indexOf(',');
    if (!qr.startsWith('data:image/png') && !qr.startsWith('data:image/jpeg')) {
      return null;
    }
    try {
      return base64Decode(qr.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  void onClose() {
    codeController.dispose();
    super.onClose();
  }

  Future<MfaSetupRequestModel> _request(
    String action, {
    String code = '',
    String codeId = '',
  }) async => MfaSetupRequestModel(
    pendingToken: step.pendingToken,
    action: action,
    code: code,
    codeId: codeId,
    device: await _repository.device(await PrefConfig.installId()),
  );

  /// Start (or send again) with the chosen method.
  Future<void> start(String chosen) => _run(() async {
    if (chosen == 'whatsapp') {
      final res = await _repository.startWhatsappSetup(
        await _request('whatsapp-start'),
      );
      if (isClosed) return;
      _codeId = res.codeId;
      sentTo.value = res.sentTo;
    } else {
      final res = await _repository.startTotpSetup(
        await _request('totp-start'),
      );
      if (isClosed) return;
      totp.value = res;
    }
    codeController.clear();
    method.value = chosen;
  });

  void changeMethod() {
    codeController.clear();
    method.value = '';
  }

  Future<void> confirm() async {
    final code = codeController.text.trim();
    if (code.isEmpty) {
      AppToast.show('Enter the code', kind: ToastKind.bad);
      return;
    }
    final byWhatsapp = method.value == 'whatsapp';
    await _run(() async {
      final res = await _repository.confirmMfaSetup(
        await _request(
          '${method.value}-confirm',
          code: code,
          codeId: byWhatsapp ? _codeId : '',
        ),
      );
      if (res.token.isEmpty) throw const ApiException(ApiClient.unreachable);
      await SessionViewModel.to.start(res, client);
      if (res.recoveryCodes.isEmpty) return finish();
      recoveryCodes.assignAll(res.recoveryCodes);
    });
  }

  Future<void> copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    AppToast.show('Copied', kind: ToastKind.ok);
  }

  /// Signed in: open Home.
  void finish() => Get.offAllNamed(AppRoutes.home);

  void back() {
    Get.closeAllSnackbars();
    Get.back();
  }

  Future<void> _run(Future<void> Function() work) async {
    if (isLoading.value) return;
    FocusManager.instance.primaryFocus?.unfocus();
    isLoading.value = true;
    try {
      await work();
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Two-step setup');
      }
      AppToast.show(
        e is ApiException ? e.message : 'Please try again.',
        kind: ToastKind.bad,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
