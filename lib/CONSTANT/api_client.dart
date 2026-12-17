// api_client.dart
// The one place that calls the network. Repositories use it and parse models.

import 'dart:convert';

import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// A refused or failed call; [message] is shown to the user as it is.
class ApiException implements Exception {
  final String message;

  /// HTTP status of a refusal; null when the server was not reached.
  final int? status;
  const ApiException(this.message, {this.status});

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String unreachable =
      'Could not reach the server. Check your internet and try again.';

  /// Told when the server refuses the signed-in token (401).
  static void Function(String message)? onSessionEnded;

  /// Calls still waiting for their answer.
  static final Map<String, Future<Map<String, dynamic>>> _running = {};

  /// Answers larger than this are read on a background isolate, so the screen stays smooth.
  static const int _backgroundFrom = 50 * 1024;

  /// POST with a JSON body. Returns the answer of a 200; anything else throws.
  /// With [auth], the signed-in token is sent too (never printed).
  /// The same call made again while it is running is not sent twice: both get one answer.
  Future<Map<String, dynamic>> post(
    String url,
    Map<String, dynamic> body, {
    bool auth = false,
  }) {
    final token = auth ? PrefConfig.token : '';
    final key = '$token $url ${jsonEncode(body)}';
    final running = _running[key];
    if (running != null) return running;
    late final Future<Map<String, dynamic>> call;
    call = _send(url, body, token).whenComplete(() {
      if (identical(_running[key], call)) _running.remove(key);
    });
    return _running[key] = call;
  }

  static Map<String, dynamic> _decode(Uint8List bytes) =>
      Map<String, dynamic>.from(jsonDecode(utf8.decode(bytes)) as Map);

  Future<Map<String, dynamic>> _send(
    String url,
    Map<String, dynamic> body,
    String token,
  ) async {
    final int status;
    final Map<String, dynamic> json;
    _log('➡️ POST $url\n   ${_safe(body)}');
    try {
      final res = await _client
          .post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              if (token.isNotEmpty) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      status = res.statusCode;
      _log('⬅️ $status $url\n   ${_safeText(res.bodyBytes)}');
      json = res.bodyBytes.length > _backgroundFrom
          ? await compute(_decode, res.bodyBytes)
          : _decode(res.bodyBytes);
    } catch (e, s) {
      // No network, timed out, or the answer is not JSON.
      AppErrorReporter.report(e, s, reason: 'API call failed');
      throw const ApiException(unreachable);
    }
    if (status != 200) {
      final message = json['error']?.toString() ?? unreachable;
      // Only for the token still in use: an old call must not end a new session.
      if (status == 401 && token.isNotEmpty && token == PrefConfig.token) {
        onSessionEnded?.call(message);
      }
      throw ApiException(message, status: status);
    }
    return json;
  }

  // ── Debug prints (debug builds only) ──

  /// Never printed: passwords, tokens and codes.
  static const Set<String> _secret = {
    'password',
    'currentPassword',
    'newPassword',
    'token',
    'pendingToken',
    'code',
    'otp',
    'recoveryCodes',
    'manualKey',
    'qr',
    'uri',
  };

  static Object? _hide(Object? value) {
    if (value is Map) {
      return {
        for (final e in value.entries)
          e.key: _secret.contains(e.key) ? '***' : _hide(e.value),
      };
    }
    if (value is List) return value.map(_hide).toList();
    return value;
  }

  static String _safe(Object? value) => jsonEncode(_hide(value));

  /// An answer that is not JSON (an error page) is not printed, only its size.
  static String _safeText(List<int> bytes) {
    if (bytes.length > _backgroundFrom) return '${bytes.length} bytes';
    try {
      return _safe(jsonDecode(utf8.decode(bytes)));
    } catch (_) {
      return 'not JSON, ${bytes.length} bytes';
    }
  }

  static void _log(String text) {
    if (kDebugMode) debugPrint(text);
  }
}
