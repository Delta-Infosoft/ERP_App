// server_update.dart
// The server's own app-version rules, from `start/bootstrap` → `api`:
// `minimumAppVersion` higher than this app = blocking "Update required";
// `latestAppVersion` higher = a closable banner on Home.

import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class ServerUpdate {
  /// This app is older than the server allows.
  static final RxBool required = false.obs;

  /// A newer app exists (the user may close the banner).
  static final RxBool available = false.obs;

  static String _version = '';

  static Future<void> check(Object? api) async {
    if (api is! Map) return;
    if (_version.isEmpty) {
      try {
        _version = (await PackageInfo.fromPlatform()).version;
      } catch (_) {
        return;
      }
    }
    final min = api['minimumAppVersion']?.toString() ?? '';
    final latest = api['latestAppVersion']?.toString() ?? '';
    required.value = min.isNotEmpty && _older(_version, min);
    final newer = latest.isNotEmpty && _older(_version, latest);
    // Once closed it stays closed until the app restarts, unless nothing newer is left.
    if (!newer) available.value = false;
    if (newer && !_closed) available.value = true;
  }

  static bool _closed = false;

  static void closeBanner() {
    _closed = true;
    available.value = false;
  }

  /// Is [a] older than [b]? Compares the numbers of "1.2.3" (a "+build" part is ignored).
  static bool _older(String a, String b) {
    List<int> parts(String v) => [
      for (final p in v.split('+').first.split('.')) int.tryParse(p) ?? 0,
    ];
    final x = parts(a), y = parts(b);
    for (var i = 0; i < 3; i++) {
      final p = i < x.length ? x[i] : 0, q = i < y.length ? y[i] : 0;
      if (p != q) return p < q;
    }
    return false;
  }
}
