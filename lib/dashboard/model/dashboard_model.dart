// dashboard_model.dart

import 'package:erp_app/reports/model/analytics_model.dart';
import 'package:erp_app/scope/model/scope_model.dart';

/// An amount for a module (Receivables, Sales, Bank, …). [key] picks its title, icon and colours.
class ModuleAmountModel {
  final String key;
  final double amount;
  final String delta; // "+12.5% vs last period" (hero cards only)

  ModuleAmountModel({required this.key, required this.amount, this.delta = ''});
}

/// Approval card on Home: pending count of a document type.
class HomeApprovalModel {
  final String code;
  final int pending;
  final bool canApprove;

  HomeApprovalModel({
    required this.code,
    required this.pending,
    required this.canApprove,
  });
}

/// "New entry" tile on Home.
class HomeEntryModel {
  final String code;
  final bool canCreate;

  HomeEntryModel({required this.code, required this.canCreate});
}

class DashboardModel {
  final List<ModuleAmountModel> hero; // Receivables, Payables
  final List<ModuleAmountModel> overview;
  final int pendingApprovals;
  final double pendingAmount;
  final List<HomeApprovalModel> approvals;
  final List<HomeEntryModel> entries;
  final List<AnalyticsKpiModel> analyticsKpis;
  final String reportsText;

  DashboardModel({
    required this.hero,
    required this.overview,
    required this.pendingApprovals,
    required this.pendingAmount,
    required this.approvals,
    required this.entries,
    required this.analyticsKpis,
    required this.reportsText,
  });

  factory DashboardModel.empty() => DashboardModel(
    hero: const [],
    overview: const [],
    pendingApprovals: 0,
    pendingAmount: 0,
    approvals: const [],
    entries: const [],
    analyticsKpis: const [],
    reportsText: '',
  );
}

// ── Server answers ──

/// A figure tile this user may see on Home (from "bootstrap").
class HomeTileModel {
  final String key;
  final String label;

  /// balances · overview · documents
  final String group;
  final bool usesPeriod;

  HomeTileModel({
    required this.key,
    required this.label,
    required this.group,
    required this.usesPeriod,
  });

  factory HomeTileModel.fromJson(Map<String, dynamic> json) => HomeTileModel(
    key: json['key']?.toString() ?? '',
    label: json['label']?.toString() ?? '',
    group: json['group']?.toString() ?? '',
    usesPeriod: json['usesPeriod'] == true,
  );
}

List<Map<String, dynamic>> _maps(Object? value) => [
  for (final e in value as List? ?? const [])
    if (e is Map) Map<String, dynamic>.from(e),
];

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

/// The parts of "start/bootstrap" that Home uses.
class BootstrapModel {
  final String companyId;
  final String fiscalYearId;
  final String companyName;
  final String yearName;
  final String role;
  final List<HomeTileModel> tiles;

  /// The companies and financial years the user may switch to.
  final List<ScopeCompany> companies;
  final List<ScopeYear> years;

  /// Documents in the Entry hub: type, name and whether allowed.
  final List<({String type, bool allowed})> entries;
  final int reportCount;

  BootstrapModel({
    required this.companyId,
    required this.fiscalYearId,
    required this.companyName,
    required this.yearName,
    required this.role,
    required this.tiles,
    required this.companies,
    required this.years,
    required this.entries,
    required this.reportCount,
  });

  factory BootstrapModel.fromJson(Map<String, dynamic> json) {
    final menu = _map(json['menu']);
    return BootstrapModel(
      companyId: _map(json['company'])['companyId']?.toString() ?? '',
      fiscalYearId:
          _map(json['financialYear'])['fiscalYearId']?.toString() ?? '',
      companyName: _map(json['company'])['name']?.toString() ?? '',
      yearName: _map(json['financialYear'])['name']?.toString() ?? '',
      companies: [
        for (final c in _maps(json['companies'])) ScopeCompany.fromJson(c),
      ],
      years: [
        for (final y in _maps(json['financialYears'])) ScopeYear.fromJson(y),
      ],
      role: _map(json['user'])['role']?.toString() ?? '',
      tiles: _maps(_map(menu['home'])['tiles'])
          .map(HomeTileModel.fromJson)
          .toList(),
      entries: [
        for (final e in _maps(menu['entries']))
          (
            type: e['documentType']?.toString() ?? '',
            allowed: e['allowed'] == true,
          ),
      ],
      reportCount: (menu['reports'] as List?)?.length ?? 0,
    );
  }
}

/// One tile's figure from "start/home". Money arrives as text; it is only shown.
class HomeFigureModel {
  final String key;
  final double? value;
  final String type;
  final String suffix;
  final String note;

  /// The amount before GST, which the server sends with sales and purchase.
  final double? taxable;
  final String error;

  HomeFigureModel({
    required this.key,
    required this.value,
    required this.type,
    required this.suffix,
    required this.note,
    required this.error,
    this.taxable,
  });

  factory HomeFigureModel.fromJson(Map<String, dynamic> json) =>
      HomeFigureModel(
        key: json['key']?.toString() ?? '',
        value: double.tryParse(json['value']?.toString() ?? ''),
        type: json['type']?.toString() ?? '',
        suffix: json['suffix']?.toString() ?? '',
        note: json['note']?.toString() ?? '',
        error: json['error']?.toString() ?? '',
        taxable: _taxableIn(json['details']),
      );

  static double? _taxableIn(dynamic details) {
    for (final d in details is List ? details : const []) {
      if (d is Map && '${d['label']}'.toLowerCase() == 'taxable value') {
        return double.tryParse('${d['value']}');
      }
    }
    return null;
  }
}
