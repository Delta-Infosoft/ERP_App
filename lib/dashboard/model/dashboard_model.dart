// dashboard_model.dart

import 'package:erp_app/reports/model/analytics_model.dart';

/// An amount for a module (Receivables, Sales, Bank, …). [key] picks its title, icon and colours.
class ModuleAmountModel {
  final String key;
  final double amount;
  final String delta; // "+12.5% vs last period" (hero cards only)

  ModuleAmountModel({required this.key, required this.amount, this.delta = ''});

  factory ModuleAmountModel.fromJson(Map<String, dynamic> json) =>
      ModuleAmountModel(
        key: json['key']?.toString() ?? '',
        amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0,
        delta: json['delta']?.toString() ?? '',
      );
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

  factory HomeApprovalModel.fromJson(Map<String, dynamic> json) =>
      HomeApprovalModel(
        code: json['code']?.toString() ?? '',
        pending: int.tryParse(json['pending']?.toString() ?? '') ?? 0,
        canApprove: json['canApprove'] == true,
      );
}

/// "New entry" tile on Home.
class HomeEntryModel {
  final String code;
  final bool canCreate;

  HomeEntryModel({required this.code, required this.canCreate});

  factory HomeEntryModel.fromJson(Map<String, dynamic> json) => HomeEntryModel(
    code: json['code']?.toString() ?? '',
    canCreate: json['canCreate'] == true,
  );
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

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> list(String k) => (json[k] as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    return DashboardModel(
      hero: list('hero').map(ModuleAmountModel.fromJson).toList(),
      overview: list('overview').map(ModuleAmountModel.fromJson).toList(),
      pendingApprovals:
          int.tryParse(json['pendingApprovals']?.toString() ?? '') ?? 0,
      pendingAmount:
          double.tryParse(json['pendingAmount']?.toString() ?? '') ?? 0,
      approvals: list('approvals').map(HomeApprovalModel.fromJson).toList(),
      entries: list('entries').map(HomeEntryModel.fromJson).toList(),
      analyticsKpis: list('analyticsKpis')
          .map(AnalyticsKpiModel.fromJson)
          .toList(),
      reportsText: json['reportsText']?.toString() ?? '',
    );
  }
}
