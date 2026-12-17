import 'package:http/http.dart' as http;
import 'package:upgrader/upgrader.dart';
import 'package:version/version.dart';

/// ============================================================================
/// Store lookups for the force-upgrade gate.
///
/// Both stores mark whatever the store is serving as the MINIMUM acceptable
/// version (`minAppVersion: appStoreVersion` + `isCriticalUpdate: true`). That
/// is what turns `upgrader`'s normally-dismissible prompt into a hard block:
/// anything older than the live listing cannot be used.
///
/// That strictness is deliberate. A DPR entry written by an old build against a
/// changed API is not a crash — it is wrong site data that surfaces weeks later
/// in a report, with no clue which app version produced it.
///
/// Every failure path returns an EMPTY `UpgraderVersionInfo`, which upgrader
/// reads as "no update known" and shows nothing. A site engineer on poor
/// mobile data must never be locked out because a store lookup timed out.
/// ============================================================================

// No start-up delay: the popup (force_update_gate.dart) is drawn above the
// navigator, so the splash redirect can no longer dismiss it.

/// Reads the version Google Play is currently serving.
///
/// Play has no public version API, so this parses the store listing HTML. The
/// pattern is inherently fragile — Google changes that markup without notice —
/// which is exactly why a parse miss degrades to "no update" rather than to a
/// block.
class PlayStoreUpgraderStore extends UpgraderStore {
  @override
  Future<UpgraderVersionInfo> getVersionInfo({
    required UpgraderState state,
    required Version installedVersion,
    required String? country,
    required String? language,
  }) async {
    final packageInfo = state.packageInfo;
    if (packageInfo == null) return UpgraderVersionInfo();

    final url =
        'https://play.google.com/store/apps/details?id=${packageInfo.packageName}'
        '&gl=${country ?? 'IN'}&hl=${language ?? 'en'}';

    try {
      final response = await http
          .get(Uri.parse(url), headers: state.clientHeaders)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return UpgraderVersionInfo();
      }

      final match = RegExp(r'\[\[\["([0-9]+\.[0-9]+\.[0-9]+[^\\"]*)"\]\]')
          .firstMatch(response.body);
      final versionText = match?.group(1);
      if (versionText == null) return UpgraderVersionInfo();

      final storeVersion = Version.parse(versionText);
      return UpgraderVersionInfo(
        installedVersion: installedVersion,
        appStoreListingURL: url,
        appStoreVersion: storeVersion,
        isCriticalUpdate: true,
        minAppVersion: storeVersion,
      );
    } catch (_) {
      // Offline, timed out, or the markup moved — all mean "do not block".
      return UpgraderVersionInfo();
    }
  }
}

/// Reads the version the App Store is currently serving.
///
/// Unlike Play, Apple exposes a real lookup API, so this needs no scraping and
/// can carry the release notes straight into the dialog.
class AppStoreUpgraderStore extends UpgraderStore {
  @override
  Future<UpgraderVersionInfo> getVersionInfo({
    required UpgraderState state,
    required Version installedVersion,
    required String? country,
    required String? language,
  }) async {
    final packageInfo = state.packageInfo;
    if (packageInfo == null) return UpgraderVersionInfo();

    final iTunes = ITunesSearchAPI()
      ..debugLogging = state.debugLogging
      ..client = state.client
      ..clientHeaders = state.clientHeaders;

    try {
      final response = await iTunes.lookupByBundleId(
        packageInfo.packageName,
        country: country ?? state.countryCodeOverride ?? 'IN',
        language: language,
      );
      if (response == null) return UpgraderVersionInfo();

      final versionText = iTunes.version(response);
      if (versionText == null) return UpgraderVersionInfo();

      final storeVersion = Version.parse(versionText);
      return UpgraderVersionInfo(
        installedVersion: installedVersion,
        appStoreListingURL: iTunes.trackViewUrl(response),
        appStoreVersion: storeVersion,
        isCriticalUpdate: true,
        minAppVersion: storeVersion,
        releaseNotes: iTunes.releaseNotes(response),
      );
    } catch (_) {
      return UpgraderVersionInfo();
    }
  }
}
