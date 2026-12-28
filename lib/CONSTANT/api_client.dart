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

  /// True when the call may have reached the server but its answer was lost
  /// (time-out, dropped link). A save that ends so may or may not have been made.
  final bool lost;
  const ApiException(this.message, {this.status, this.lost = false});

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

  /// Told when the server answers 403: rights may have changed, so ask bootstrap again.
  static void Function()? onForbidden;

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
    Duration timeout = const Duration(seconds: 30),
  }) {
    final token = auth ? PrefConfig.token : '';
    final key = '$token $url ${jsonEncode(body)}';
    final running = _running[key];
    if (running != null) {
      _log('[API] ↩️ ${_name(url)} is already running, not sent again');
      return running;
    }
    late final Future<Map<String, dynamic>> call;
    call = _send(url, body, token, timeout: timeout).whenComplete(() {
      if (identical(_running[key], call)) _running.remove(key);
    });
    return _running[key] = call;
  }

  static Map<String, dynamic> _decode(Uint8List bytes) =>
      Map<String, dynamic>.from(jsonDecode(utf8.decode(bytes)) as Map);

  Future<Map<String, dynamic>> _send(
    String url,
    Map<String, dynamic> body,
    String token, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final int status;
    int? wait;
    final Map<String, dynamic> json;
    final trace = ApiTrace('POST ${_name(url)}', _safe(body));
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
          .timeout(timeout);
      status = res.statusCode;
      wait = int.tryParse(res.headers['retry-after'] ?? '');
      trace.answer(status, _safeText(res.bodyBytes));
      json = res.bodyBytes.length > _backgroundFrom
          ? await compute(_decode, res.bodyBytes)
          : _decode(res.bodyBytes);
    } catch (e, s) {
      trace.fail(e);
      // No network, timed out, or the answer is not JSON.
      AppErrorReporter.report(e, s, reason: 'API call failed');
      final text = e.toString();
      // The call never left the phone: nothing can have been saved.
      final notSent =
          text.contains('Failed host lookup') ||
          text.contains('Connection refused') ||
          text.contains('Network is unreachable');
      throw ApiException(unreachable, lost: !notSent);
    }
    if (status < 200 || status >= 300) {
      trace.fail('${json['code'] ?? ''} ${json['error'] ?? ''}'.trim());
      _refuse(json, status, wait, token);
    }
    return json;
  }

  /// Throws the server's words for an answer that is not a 200.
  Never _refuse(
    Map<String, dynamic> json,
    int status,
    int? wait,
    String token,
  ) {
    var message = json['error']?.toString() ?? unreachable;
    // Too many attempts: say how long to wait (Retry-After).
    if (status == 429 && wait != null && wait > 0) {
      message = '$message Try again in $wait seconds.';
    }
    // Only for the token still in use: an old call must not end a new session.
    // BAD_CREDENTIALS is a wrong password typed by the user, not a dead session.
    if (status == 401 &&
        json['code'] != 'BAD_CREDENTIALS' &&
        token.isNotEmpty &&
        token == PrefConfig.token) {
      onSessionEnded?.call(message);
    }
    if (status == 403 && token.isNotEmpty && token == PrefConfig.token) {
      onForbidden?.call();
    }
    throw ApiException(message, status: status);
  }

  /// POST whose 200 answer is a file (a PDF) instead of JSON.
  Future<Uint8List> postFile(
    String url,
    Map<String, dynamic> body, {
    Duration timeout = const Duration(seconds: 60),
  }) async {
    final token = PrefConfig.token;
    final http.Response res;
    Map<String, dynamic> error = const {};
    final trace = ApiTrace('POST ${_name(url)}', _safe(body));
    try {
      res = await _client
          .post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(timeout);
      trace.answer(res.statusCode, '${res.bodyBytes.length} bytes');
      if (res.statusCode != 200) error = _decode(res.bodyBytes);
    } catch (e, s) {
      trace.fail(e);
      AppErrorReporter.report(e, s, reason: 'API call failed');
      throw ApiException(unreachable);
    }
    if (res.statusCode != 200) {
      trace.fail('${error['code'] ?? ''} ${error['error'] ?? ''}'.trim());
      _refuse(
        error,
        res.statusCode,
        int.tryParse(res.headers['retry-after'] ?? ''),
        token,
      );
    }
    return res.bodyBytes;
  }

  // ── Debug prints (debug builds only) ──

  /// `…/api/mobile/v1/reports/run` → `reports/run`.
  static String _name(String url) {
    final path = Uri.tryParse(url)?.path ?? url;
    return path.replaceFirst(RegExp(r'^.*?/api/(mobile/v1/)?'), '');
  }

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
    // A short-lived download link opens the file without signing in.
    'url',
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
    if (!kDebugMode) return;
    // The phone log cuts a long line, so a long answer is printed in pieces.
    const piece = 3000;
    for (var i = 0; i < text.length; i += piece) {
      debugPrint(
        text.substring(i, i + piece > text.length ? text.length : i + piece),
        wrapWidth: null,
      );
    }
  }
}

/// The debug lines of one request. Search the log for `[API]`; the number pairs
/// a request with its answer. Never give it a token, password or signed link.
class ApiTrace {
  ApiTrace(this.name, [String request = ''])
    : number = ++_count,
      _watch = Stopwatch()..start() {
    ApiClient._log('[API] ➡️ #$number $name $request'.trimRight());
  }

  static int _count = 0;

  final String name;
  final int number;
  final Stopwatch _watch;

  String get _time => '${_watch.elapsedMilliseconds} ms';

  void answer(int status, String body) => ApiClient._log(
    '[API] ⬅️ #$number $status $name · $_time\n   $body'.trimRight(),
  );

  void fail(Object why) =>
      ApiClient._log('[API] ❌ #$number $name · $_time · $why');
}
