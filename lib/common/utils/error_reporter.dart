// error_reporter.dart
// One place for every error in the app. Today it logs (debug) and shows a short toast where
// asked. To add Firebase Crashlytics later, only fill in [_send]; nothing else changes.

import 'dart:async';
import 'dart:ui';

import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppErrorReporter {
  AppErrorReporter._();

  /// Call once in main(), before runApp.
  static void init() {
    // Errors while building / laying out / painting widgets.
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      report(
        details.exception,
        details.stack,
        reason: details.context?.toDescription() ?? 'Flutter error',
        fatal: true,
      );
    };

    // Uncaught async errors (futures, timers, platform channels).
    PlatformDispatcher.instance.onError = (error, stack) {
      report(error, stack, reason: 'Uncaught async error', fatal: true);
      return true; // handled: keep the app running
    };

    // Release builds: a broken widget shows a quiet grey box, not the red screen.
    if (kReleaseMode) {
      ErrorWidget.builder = (details) => const _BrokenWidget();
    }
  }

  /// Records an error. [reason] says where it happened.
  static void report(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) {
    if (kDebugMode) {
      debugPrint('⚠️ ${reason ?? 'Error'}: $error');
      if (stack != null) debugPrint(stack.toString());
    }
    _send(error, stack, reason: reason, fatal: fatal);
  }

  /// Hook for Crashlytics:
  ///   FirebaseCrashlytics.instance.recordError(error, stack, reason: reason, fatal: fatal);
  static void _send(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) {}

  /// Hook for Crashlytics user id (call after login / logout).
  ///   FirebaseCrashlytics.instance.setUserIdentifier(id);
  static void setUser(String id) {}

  /// Runs [action]; on error reports it, optionally shows [toast], and returns null.
  static Future<T?> guard<T>(
    Future<T> Function() action, {
    required String reason,
    String? toast,
  }) async {
    try {
      return await action();
    } catch (e, s) {
      report(e, s, reason: reason);
      if (toast != null) AppToast.show(toast, kind: ToastKind.bad);
      return null;
    }
  }

  /// Same as [guard] for synchronous code (tap handlers, parsing).
  static T? guardSync<T>(
    T Function() action, {
    required String reason,
    String? toast,
  }) {
    try {
      return action();
    } catch (e, s) {
      report(e, s, reason: reason);
      if (toast != null) AppToast.show(toast, kind: ToastKind.bad);
      return null;
    }
  }
}

class _BrokenWidget extends StatelessWidget {
  const _BrokenWidget();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Color(0xFFF0F1F5),
    child: SizedBox(height: 24, width: double.infinity),
  );
}
