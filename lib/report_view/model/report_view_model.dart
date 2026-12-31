// report_view_model.dart
// Dynamic report output from `POST /api/mobile/v1/reports/run`.

import 'package:erp_app/report_view/model/report_note.dart';

enum AmountTone { plain, cr, dr }

AmountTone parseReportTone(Object? v) => switch (v?.toString().toLowerCase()) {
  'cr' || 'good' => AmountTone.cr,
  'dr' || 'warn' || 'bad' => AmountTone.dr,
  _ => AmountTone.plain,
};

class ReportOpenModel {
  final String kind; // "document" | "documents" | "report"
  final String documentType;
  final String documentId;
  final List<String> documentTypes;
  final String report;
  final Map<String, dynamic> filters;

  const ReportOpenModel({
    required this.kind,
    this.documentType = '',
    this.documentId = '',
    this.documentTypes = const [],
    this.report = '',
    this.filters = const {},
  });

  factory ReportOpenModel.fromJson(Map<String, dynamic> json) =>
      ReportOpenModel(
        kind: json['kind']?.toString() ?? '',
        documentType: json['documentType']?.toString() ?? '',
        documentId: json['documentId']?.toString() ?? '',
        documentTypes: [
          for (final t in json['documentTypes'] as List? ?? const [])
            if (t != null && t.toString().isNotEmpty) t.toString(),
        ],
        report: json['report']?.toString() ?? '',
        filters: json['filters'] is Map
            ? Map<String, dynamic>.from(json['filters'] as Map)
            : const {},
      );
}

class ReportColumnModel {
  final String key;
  final String label;
  final String type; // text | money | qty | count | date | days | percent

  const ReportColumnModel({
    required this.key,
    required this.label,
    required this.type,
  });

  bool get isNumeric =>
      type == 'money' ||
      type == 'qty' ||
      type == 'count' ||
      type == 'days' ||
      type == 'percent';

  factory ReportColumnModel.fromJson(Map<String, dynamic> json) =>
      ReportColumnModel(
        key: json['key']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        type: json['type']?.toString() ?? 'text',
      );
}

class ReportFigureModel {
  final String label;
  final String value;
  final String type;
  final String suffix;
  final AmountTone tone;

  const ReportFigureModel({
    required this.label,
    required this.value,
    required this.type,
    this.suffix = '',
    this.tone = AmountTone.plain,
  });

  factory ReportFigureModel.fromJson(Map<String, dynamic> json) =>
      ReportFigureModel(
        label: json['label']?.toString() ?? '',
        value: json['value']?.toString() ?? '',
        type: json['type']?.toString() ?? 'text',
        suffix: json['suffix']?.toString() ?? '',
        tone: parseReportTone(json['tone']),
      );
}

class ReportChartPointModel {
  final String label;
  final List<double?> values;

  const ReportChartPointModel({required this.label, required this.values});

  factory ReportChartPointModel.fromJson(Map<String, dynamic> json) =>
      ReportChartPointModel(
        label: json['x']?.toString() ?? '',
        values: [
          for (final v in json['values'] as List? ?? const [])
            double.tryParse(v?.toString() ?? ''),
        ],
      );
}

class ReportChartModel {
  final String id;
  final String title;
  final String type; // bar | hbar | line | doughnut
  final List<String> series;
  final List<ReportChartPointModel> points;

  const ReportChartModel({
    required this.id,
    required this.title,
    required this.type,
    required this.series,
    required this.points,
  });

  factory ReportChartModel.fromJson(Map<String, dynamic> json) =>
      ReportChartModel(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        type: json['type']?.toString() ?? 'bar',
        series: [
          for (final s in json['series'] as List? ?? const [])
            if (s != null) s.toString(),
        ],
        points: [
          for (final p in json['points'] as List? ?? const [])
            if (p is Map)
              ReportChartPointModel.fromJson(Map<String, dynamic>.from(p)),
        ],
      );
}

class ReportRunResponseModel {
  final String report;
  final String title;
  final String subtitle;
  final String scope;
  final List<ReportColumnModel> columns;
  final List<Map<String, dynamic>> rows;
  final Map<String, dynamic>? totals;
  final List<ReportFigureModel> kpis;
  final List<ReportChartModel> charts;
  final int rowCount;
  final bool truncated;
  final List<ReportNote> notes;
  final String message;

  const ReportRunResponseModel({
    required this.report,
    required this.title,
    required this.subtitle,
    required this.scope,
    required this.columns,
    required this.rows,
    this.totals,
    required this.kpis,
    required this.charts,
    required this.notes,
    required this.rowCount,
    required this.truncated,
    required this.message,
  });

  factory ReportRunResponseModel.fromJson(
    Map<String, dynamic> json,
  ) => ReportRunResponseModel(
    report: json['report']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    subtitle: json['subtitle']?.toString() ?? '',
    scope: json['scope']?.toString() ?? '',
    columns: [
      for (final c in json['columns'] as List? ?? const [])
        if (c is Map) ReportColumnModel.fromJson(Map<String, dynamic>.from(c)),
    ],
    rows: [
      for (final r in json['rows'] as List? ?? const [])
        if (r is Map) Map<String, dynamic>.from(r),
    ],
    totals: json['totals'] is Map
        ? Map<String, dynamic>.from(json['totals'] as Map)
        : null,
    kpis: [
      for (final k in json['kpis'] as List? ?? const [])
        if (k is Map) ReportFigureModel.fromJson(Map<String, dynamic>.from(k)),
    ],
    charts: [
      for (final ch in json['charts'] as List? ?? const [])
        if (ch is Map) ReportChartModel.fromJson(Map<String, dynamic>.from(ch)),
    ],
    notes: [
      for (final n in json['notes'] as List? ?? const [])
        ?ReportNote.from('$n'),
    ],
    rowCount: int.tryParse(json['rowCount']?.toString() ?? '') ?? 0,
    truncated: json['truncated'] == true,
    message: json['message']?.toString() ?? '',
  );
}
