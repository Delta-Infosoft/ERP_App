// login_repository.dart
// Only calls APIs and parses models.

import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/credential/Login/model/login_request_model.dart';
import 'package:erp_app/credential/Login/model/login_response_model.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

class LoginRepository {
  LoginRepository({ApiClient? api, this.allowHttp = kDebugMode})
    : _api = api ?? ApiClient();

  final ApiClient _api;

  /// TEMPORARY, for testing: debug builds also accept an http address (the password is
  /// then sent unencrypted). Release builds accept https only.
  final bool allowHttp;

  /// Client URLs already found since the app started (client name in lower case).
  final Map<String, String> _clientUrls = {};

  /// The client's server (base URL of every later call). https only, except see [allowHttp].
  Future<String> getClientUrl(ClientUrlRequestModel request) async {
    // Same name again (a wrong password, then Sign in again): no second call.
    final name = request.clientName.trim().toLowerCase();
    final known = _clientUrls[name];
    if (known != null) return known;

    final res = ClientUrlResponseModel.fromJson(
      await _api.post(ApiUrl.clientUrl, request.toJson()),
    );
    final uri = Uri.tryParse(res.url);
    final secure = uri?.scheme == 'https';
    if (uri == null ||
        uri.host.isEmpty ||
        !(secure || (allowHttp && uri.scheme == 'http'))) {
      throw const ApiException(ApiClient.unreachable);
    }
    return _clientUrls[name] = res.url.replaceFirst(RegExp(r'/+$'), '');
  }

  /// Sign in on the client's server.
  Future<LoginResponseModel> login(LoginRequestModel request) async =>
      LoginResponseModel.fromJson(
        await _api.post(ApiUrl.login, request.toJson()),
      );

  /// Second step: send a WhatsApp code.
  Future<CodeSentModel> sendMfaCode(String pendingToken) async =>
      CodeSentModel.fromJson(
        await _api.post(ApiUrl.mfaSend, {'pendingToken': pendingToken}),
      );

  /// Second step: check the code; the answer is a session.
  Future<LoginResponseModel> verifyMfaCode(
    MfaVerifyRequestModel request,
  ) async => LoginResponseModel.fromJson(
    await _api.post(ApiUrl.mfaVerify, request.toJson()),
  );

  /// First-time setup: the key for an authenticator app.
  Future<TotpSetupModel> startTotpSetup(MfaSetupRequestModel request) async =>
      TotpSetupModel.fromJson(
        await _api.post(ApiUrl.mfaSetup, request.toJson()),
      );

  /// First-time setup: send a WhatsApp code.
  Future<CodeSentModel> startWhatsappSetup(
    MfaSetupRequestModel request,
  ) async => CodeSentModel.fromJson(
    await _api.post(ApiUrl.mfaSetup, request.toJson()),
  );

  /// First-time setup: confirm the code; the answer is a session and recovery codes.
  Future<LoginResponseModel> confirmMfaSetup(
    MfaSetupRequestModel request,
  ) async => LoginResponseModel.fromJson(
    await _api.post(ApiUrl.mfaSetup, request.toJson()),
  );

  /// E-mail a reset code to the user.
  Future<MessageResponseModel> forgotPassword(
    ForgotPasswordRequestModel request,
  ) async => MessageResponseModel.fromJson(
    await _api.post(ApiUrl.forgotPassword, request.toJson()),
  );

  /// Set a new password with that code.
  Future<MessageResponseModel> resetPassword(
    ResetPasswordRequestModel request,
  ) async => MessageResponseModel.fromJson(
    await _api.post(ApiUrl.resetPassword, request.toJson()),
  );

  /// This phone's details. [installId] is made once per install.
  Future<DeviceModel> device(String installId) async {
    var name = defaultTargetPlatform.name;
    var version = '';
    try {
      final info = DeviceInfoPlugin();
      if (defaultTargetPlatform == TargetPlatform.android) {
        final a = await info.androidInfo;
        name = '${a.manufacturer} ${a.model}';
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        name = (await info.iosInfo).name;
      }
      version = (await PackageInfo.fromPlatform()).version;
    } catch (e, s) {
      AppErrorReporter.report(e, s, reason: 'Device details');
    }
    return DeviceModel(
      id: installId,
      name: name,
      platform: defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      appVersion: version,
    );
  }
}
