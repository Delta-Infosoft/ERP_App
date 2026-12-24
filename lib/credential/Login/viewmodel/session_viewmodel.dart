// session_viewmodel.dart
// The signed-in session, app-wide (a permanent GetX service).
//
// - Launch: renew the token; if the session has ended, go to Sign in.
// - App back on screen with less than a day left: renew it.
// - Server refuses the token (401) on any call: clear it and go to Sign in.
// - Log out: tell the server, then clear the phone.

import 'dart:async';

import 'package:erp_app/dashboard/viewmodel/dashboard_viewmodel.dart';
import 'package:erp_app/scope/repository/scope_repository.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/credential/Login/model/login_response_model.dart';
import 'package:erp_app/credential/Login/repository/session_repository.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Result of the check at launch; [message] says why the person must sign in again.
class SessionState {
  final bool signedIn;
  final String message;
  const SessionState(this.signedIn, [this.message = '']);
}

class SessionViewModel extends GetxService with WidgetsBindingObserver {
  SessionViewModel({SessionRepository? repository})
    : _repository = repository ?? SessionRepository();

  static SessionViewModel get to => Get.isRegistered<SessionViewModel>()
      ? Get.find<SessionViewModel>()
      : Get.put(SessionViewModel(), permanent: true);

  static const String endedMessage = 'Your session has ended. Sign in again.';

  /// How long the splash waits for the server before opening the app anyway.
  static const Duration _launchWait = Duration(seconds: 8);
  static const Duration _meWait = Duration(seconds: 3);

  final SessionRepository _repository;

  /// At launch the splash does the navigation itself.
  bool _restoring = false;
  String _restoreMessage = '';

  /// A sign-out is already running.
  bool _ending = false;

  /// Keep the session of a finished sign-in (password, or second step).
  Future<void> start(LoginResponseModel res, String client) async {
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
  }

  @override
  void onInit() {
    super.onInit();
    ApiClient.onSessionEnded = expired;
    ApiClient.onForbidden = refreshRights;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    ApiClient.onSessionEnded = null;
    ApiClient.onForbidden = null;
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _leftAt = DateTime.now();
    if (state != AppLifecycleState.resumed || !PrefConfig.isLoggedIn) return;
    // Back after 5 minutes: menu and rights may have changed on the web.
    final left = _leftAt;
    _leftAt = null;
    if (left != null &&
        DateTime.now().difference(left) > const Duration(minutes: 5)) {
      refreshRights();
    }
    final end = PrefConfig.tokenExpiresAt;
    if (end != null &&
        end.difference(DateTime.now()) < const Duration(days: 1)) {
      renew();
    }
  }

  DateTime? _leftAt;
  DateTime? _rightsAt;

  /// Ask bootstrap again (rights, menu, companies) and redraw Home. Not more than
  /// once in 20 seconds, and never while signed out.
  Future<void> refreshRights() async {
    final now = DateTime.now();
    if (!PrefConfig.isLoggedIn ||
        (_rightsAt != null &&
            now.difference(_rightsAt!) < const Duration(seconds: 20))) {
      return;
    }
    _rightsAt = now;
    if (Get.isRegistered<DashboardViewModel>()) {
      await Get.find<DashboardViewModel>().load();
    } else {
      try {
        await ScopeRepository.bootstrap(ApiClient());
      } catch (_) {}
    }
  }

  /// Renew the token. No network keeps the current one; a 401 ends the session.
  Future<void> renew() async {
    final old = PrefConfig.token;
    if (old.isEmpty) return;
    try {
      final res = await _repository.refresh();
      // Signed out (or in again) while waiting: leave that session alone.
      if (res.token.isEmpty || PrefConfig.token != old) return;
      await PrefConfig.saveToken(res.token, res.expiresAt);
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Token refresh');
      }
    }
  }

  /// Update the saved user. Offline keeps what is saved; a 401 ends the session.
  Future<void> loadMe() async {
    final old = PrefConfig.token;
    try {
      final res = await _repository.me();
      // Signed out (or in again) while waiting: leave that session alone.
      if (PrefConfig.token != old) return;
      await PrefConfig.saveUser(
        userName: res.user.userName,
        displayName: res.user.name,
        role: res.user.role,
        mobileNo: res.user.mobileNo,
        companyName: '', // the company shown is the one the user chose
      );
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Who is signed in');
      }
    }
  }

  /// At launch: is there still a session?
  Future<SessionState> restore() async {
    if (!PrefConfig.isLoggedIn) return const SessionState(false);
    _restoring = true;
    _restoreMessage = '';
    try {
      // A slow server must not hold the splash; the answer is still saved later.
      await renew().timeout(_launchWait, onTimeout: () {});
      final end = PrefConfig.tokenExpiresAt;
      if (PrefConfig.isLoggedIn &&
          end != null &&
          end.isBefore(DateTime.now())) {
        expired(endedMessage);
      }
      // Name, role and company may have changed on the web since sign-in.
      if (PrefConfig.isLoggedIn) {
        await loadMe().timeout(_meWait, onTimeout: () {});
      }
      return SessionState(
        _restoreMessage.isEmpty && PrefConfig.isLoggedIn,
        _restoreMessage,
      );
    } finally {
      _restoring = false;
    }
  }

  /// The server ended the session, or the token ran out.
  Future<void> expired(String message) async {
    if (_ending || PrefConfig.token.isEmpty) return;
    _ending = true;
    if (_restoring) _restoreMessage = message;
    final showHere = !_restoring;
    await AppErrorReporter.guard(
      PrefConfig.clearSession,
      reason: 'Session end',
    );
    _ending = false;
    if (showHere) {
      Get.offAllNamed(AppRoutes.login);
      AppToast.show(message, kind: ToastKind.bad);
    }
  }

  /// Log out. The phone is cleared even when the server cannot be reached.
  Future<void> signOut() async {
    if (_ending) return;
    _ending = true;
    try {
      await _repository.logout().timeout(const Duration(seconds: 5));
    } catch (e, s) {
      if (e is! ApiException && e is! TimeoutException) {
        AppErrorReporter.report(e, s, reason: 'Logout');
      }
    }
    await AppErrorReporter.guard(PrefConfig.clearSession, reason: 'Logout');
    _ending = false;
    Get.offAllNamed(AppRoutes.login);
    AppToast.show('Logged out');
  }
}
