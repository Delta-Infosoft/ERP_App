// scope_repository.dart
// The one place that asks `start/bootstrap`, with the company and year the user chose.
// Every screen that needs them goes through here, so a switch reaches all of them.

import 'package:erp_app/common/upgrade/server_update.dart';
import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:flutter/foundation.dart';

class ScopeRepository {
  /// Set when the server answers 404 to `documents/print` (older than 1.3.0);
  /// asked again after the next bootstrap.
  static bool documentPrintMissing = false;

  /// `start/bootstrap` for the chosen company and year. If the server refuses a saved
  /// choice (no longer allowed, year gone), the choice is dropped and the default is used.
  static Future<Map<String, dynamic>> bootstrap(ApiClient api) async {
    final requestedCompanyId = PrefConfig.companyId;
    final requestedYearId = PrefConfig.fiscalYearId;
    final requestBody = PrefConfig.scopeBody;
    final sw = Stopwatch()..start();
    if (kDebugMode) {
      debugPrint(
        '[Bootstrap] start companyId=$requestedCompanyId body=$requestBody',
      );
    }
    final Map<String, dynamic> json;
    try {
      json = await api.post(ApiUrl.bootstrap, requestBody, auth: true);
      if (kDebugMode) {
        debugPrint(
          '[Bootstrap] end 200 companyId=$requestedCompanyId in ${sw.elapsedMilliseconds}ms',
        );
      }
    } on ApiException catch (e) {
      if (kDebugMode) {
        debugPrint(
          '[Bootstrap] end status=${e.status} companyId=$requestedCompanyId '
          'in ${sw.elapsedMilliseconds}ms error=${e.message}',
        );
      }
      final saved =
          PrefConfig.companyId.isNotEmpty || PrefConfig.fiscalYearId.isNotEmpty;
      if (PrefConfig.companyId == requestedCompanyId &&
          saved &&
          const [400, 403, 409].contains(e.status)) {
        await PrefConfig.saveScope(
          companyId: '',
          fiscalYearId: '',
          companyName: PrefConfig.companyName,
          finYearName: '',
        );
        return bootstrap(api);
      }
      rethrow;
    }
    // A newer company or year switch happened while this request was in flight: never overwrite it.
    if (PrefConfig.companyId != requestedCompanyId ||
        PrefConfig.fiscalYearId != requestedYearId) {
      if (kDebugMode) {
        debugPrint(
          '[Bootstrap] stale ignored requested=$requestedCompanyId '
          'current=${PrefConfig.companyId}',
        );
      }
      return json;
    }
    documentPrintMissing = false;
    ServerUpdate.check(json['api']);
    final company = json['company'];
    final year = json['financialYear'];
    final companyId = company is Map
        ? company['companyId']?.toString() ?? ''
        : '';
    final yearId = year is Map ? year['fiscalYearId']?.toString() ?? '' : '';
    final companyName = company is Map
        ? company['name']?.toString() ?? ''
        : PrefConfig.companyName;
    final yearName = year is Map ? year['name']?.toString() ?? '' : '';
    if (companyId != PrefConfig.companyId ||
        yearId != PrefConfig.fiscalYearId ||
        companyName != PrefConfig.companyName ||
        yearName != PrefConfig.finYearName) {
      await PrefConfig.saveScope(
        companyId: companyId,
        fiscalYearId: yearId,
        companyName: companyName,
        finYearName: yearName,
      );
    }
    return json;
  }

  /// The chosen company and year ids; asks the server only when none are saved yet.
  static Future<({String companyId, String fiscalYearId})> ids(
    ApiClient api,
  ) async {
    if (PrefConfig.companyId.isEmpty || PrefConfig.fiscalYearId.isEmpty) {
      await bootstrap(api);
    }
    return (
      companyId: PrefConfig.companyId,
      fiscalYearId: PrefConfig.fiscalYearId,
    );
  }
}
