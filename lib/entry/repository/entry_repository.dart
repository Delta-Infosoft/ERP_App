// entry_repository.dart
// Fetches allowed entry forms from `start/bootstrap`, dynamic form schema from `entry/form`,
// pickers from `records/find`, and submits via `entry/save`.

import 'package:erp_app/report_view/repository/report_view_repository.dart';
import 'package:erp_app/scope/repository/scope_repository.dart';
import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/entry/model/entry_form_field_model.dart';
import 'package:erp_app/entry/model/entry_form_model.dart';

class EntryRepository {
  EntryRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  String _companyId = '';
  String _fiscalYearId = '';

  String get companyId => _companyId;
  String get fiscalYearId => _fiscalYearId;

  Future<void> _ensureScope() async {
    if (_companyId.isNotEmpty && _fiscalYearId.isNotEmpty) return;
    await getForms();
  }

  /// Reads `menu.entries` and scope (`companyId`, `fiscalYearId`) from `start/bootstrap`.
  Future<List<EntryFormModel>> getForms() async {
    final json = await ScopeRepository.bootstrap(_api);
    final comp = json['company'];
    final fy = json['financialYear'];
    final features = json['features'];
    final menu = json['menu'];

    if (comp is Map) _companyId = comp['companyId']?.toString() ?? '';
    if (fy is Map) _fiscalYearId = fy['fiscalYearId']?.toString() ?? '';

    final yearClosed =
        (fy is Map && fy['isLocked'] == true) ||
        (features is Map && features['yearClosed'] == true);

    final entries = menu is Map ? menu['entries'] as List? : null;
    return [
      for (final raw in entries ?? const [])
        if (raw is Map)
          EntryFormModel.fromBootstrapJson(
            Map<String, dynamic>.from(raw),
            yearClosed: yearClosed,
          ),
    ];
  }

  /// Fetches the dynamic header fields, line fields, actions, and notes from `entry/form`.
  Future<EntryFormSpecModel> getForm(String documentType) async {
    await _ensureScope();
    final json = await _api.post(ApiUrl.entryForm, {
      'companyId': _companyId,
      'fiscalYearId': _fiscalYearId,
      'documentType': documentType,
    }, auth: true);
    return EntryFormSpecModel.fromJson(json);
  }

  /// Searches records (`store`, `item`, `customer`, `vendor`, `party`, `ledger`) via `records/find`.
  Future<({List<EntryRecordModel> records, String message})> findRecords({
    required String kind,
    String search = '',
    Map<String, dynamic> values = const {},
    int limit = 50,
  }) async {
    await _ensureScope();
    final json = await _api.post(ApiUrl.recordsFind, {
      'companyId': _companyId,
      'fiscalYearId': _fiscalYearId,
      'kind': kind,
      'search': search,
      if (values.isNotEmpty) 'values': values,
      'limit': limit,
    }, auth: true);
    return (
      records: [
        for (final r in json['records'] as List? ?? const [])
          if (r is Map) EntryRecordModel.fromJson(Map<String, dynamic>.from(r)),
      ],
      message: json['message']?.toString() ?? '',
    );
  }

  /// The choices shown before anything is typed, for the kinds that have a
  /// list. Null for the others, which are found by typing.
  Future<List<EntryRecordModel>> Function()? allRecords(String kind) =>
      ReportViewRepository.canList(kind)
      ? () async {
          await _ensureScope();
          return ReportViewRepository(api: _api).allRecords(
            kind,
            companyId: _companyId,
            fiscalYearId: _fiscalYearId,
          );
        }
      : null;

  /// Saves or submits the entry via `entry/save` (returns 201).
  Future<EntrySaveResponseModel> saveEntry({
    required String documentType,
    required bool submit,
    required Map<String, dynamic> values,
    required List<Map<String, dynamic>> lines,
  }) async {
    await _ensureScope();
    final json = await _api.post(ApiUrl.entrySave, {
      'companyId': _companyId,
      'fiscalYearId': _fiscalYearId,
      'documentType': documentType,
      'submit': submit,
      'values': values,
      'lines': lines,
    }, auth: true);
    return EntrySaveResponseModel.fromJson(json);
  }
}
