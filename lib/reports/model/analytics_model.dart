// analytics_model.dart

enum KpiTrend { up, down, flat }

/// One KPI card: "Net sales ₹17.92 L +12.4%". [amount] is set for money values, [text] otherwise.
class AnalyticsKpiModel {
  final String label;
  final double? amount;
  final String text;
  final String delta;
  final KpiTrend trend; // up = good (green), down = bad (red), flat = grey
  final String note; // a second figure under the amount; empty for none

  AnalyticsKpiModel({
    this.note = '',
    required this.label,
    required this.amount,
    required this.text,
    required this.delta,
    required this.trend,
  });

  factory AnalyticsKpiModel.fromJson(Map<String, dynamic> json) =>
      AnalyticsKpiModel(
        label: json['label']?.toString() ?? '',
        amount: double.tryParse(json['amount']?.toString() ?? ''),
        text: json['text']?.toString() ?? '',
        delta: json['delta']?.toString() ?? '',
        trend: switch (json['trend']) {
          'up' => KpiTrend.up,
          'down' => KpiTrend.down,
          _ => KpiTrend.flat,
        },
      );
}

/// One month of the trend chart; [value] is null for months still to come.
class TrendPointModel {
  final String label;
  final double? value;

  TrendPointModel({required this.label, required this.value});

  factory TrendPointModel.fromJson(Map<String, dynamic> json) =>
      TrendPointModel(
        label: json['label']?.toString() ?? '',
        value: double.tryParse(json['value']?.toString() ?? ''),
      );
}

/// A ranked row (top customers) or a share (sales by category).
class ShareModel {
  final String name;
  final double value;
  final int percent;

  ShareModel({required this.name, required this.value, required this.percent});

  factory ShareModel.fromJson(Map<String, dynamic> json) => ShareModel(
    name: json['name']?.toString() ?? '',
    value: double.tryParse(json['value']?.toString() ?? '') ?? 0,
    percent: int.tryParse(json['percent']?.toString() ?? '') ?? 0,
  );
}

class AnalyticsModel {
  final List<AnalyticsKpiModel> kpis;
  final String trendTitle;
  final String finYear;
  final List<TrendPointModel> trend;
  final String topTitle;
  final List<ShareModel> top;
  final String splitTitle;
  final List<ShareModel> split;

  AnalyticsModel({
    required this.kpis,
    required this.trendTitle,
    required this.finYear,
    required this.trend,
    required this.topTitle,
    required this.top,
    required this.splitTitle,
    required this.split,
  });

  factory AnalyticsModel.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> list(String k) => (json[k] as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    return AnalyticsModel(
      kpis: list('kpis').map(AnalyticsKpiModel.fromJson).toList(),
      trendTitle: json['trendTitle']?.toString() ?? '',
      finYear: json['finYear']?.toString() ?? '',
      trend: list('trend').map(TrendPointModel.fromJson).toList(),
      topTitle: json['topTitle']?.toString() ?? '',
      top: list('top').map(ShareModel.fromJson).toList(),
      splitTitle: json['splitTitle']?.toString() ?? '',
      split: list('split').map(ShareModel.fromJson).toList(),
    );
  }
}
