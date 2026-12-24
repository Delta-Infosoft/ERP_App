// report_group_model.dart

import 'package:erp_app/entry/model/entry_form_field_model.dart';

class ReportPresetModel {
  final String key;
  final String label;
  final Map<String, dynamic> filters;

  const ReportPresetModel({
    required this.key,
    required this.label,
    required this.filters,
  });

  factory ReportPresetModel.fromJson(Map<String, dynamic> json) =>
      ReportPresetModel(
        key: json['key']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        filters: json['filters'] is Map
            ? Map<String, dynamic>.from(json['filters'] as Map)
            : const {},
      );
}

/// One report the user can open (from `reports/list`).
class ReportItemModel {
  final String id; // server `report` key
  final String name; // server `title`
  final String desc;
  final String group;
  final bool access;
  final List<ReportPresetModel> presets;
  final List<EntryFormFieldModel> filters;
  final List<String> needs;

  ReportItemModel({
    required this.id,
    required this.name,
    this.desc = '',
    this.group = '',
    this.access = true,
    this.presets = const [],
    this.filters = const [],
    this.needs = const [],
  });

  factory ReportItemModel.fromApiJson(Map<String, dynamic> json) {
    final presets = [
      for (final p in json['presets'] as List? ?? const [])
        if (p is Map) ReportPresetModel.fromJson(Map<String, dynamic>.from(p)),
    ];
    final filters = [
      for (final f in json['filters'] as List? ?? const [])
        if (f is Map)
          EntryFormFieldModel.fromJson(Map<String, dynamic>.from(f)),
    ];
    final needs = [
      for (final n in json['needs'] as List? ?? const [])
        if (n != null && n.toString().isNotEmpty) n.toString(),
    ];
    final desc = presets.isNotEmpty
        ? presets.map((p) => p.label).join(' · ')
        : (filters.isNotEmpty
              ? '${filters.length} filter${filters.length == 1 ? '' : 's'}'
              : '');
    return ReportItemModel(
      id: json['report']?.toString() ?? json['id']?.toString() ?? '',
      name: json['title']?.toString() ?? json['name']?.toString() ?? '',
      desc: json['desc']?.toString() ?? desc,
      group: json['group']?.toString() ?? 'REPORTS',
      access: json['access'] != false,
      presets: presets,
      filters: filters,
      needs: needs,
    );
  }

  factory ReportItemModel.fromJson(Map<String, dynamic> json) =>
      json.containsKey('report')
      ? ReportItemModel.fromApiJson(json)
      : ReportItemModel(
          id: json['id']?.toString() ?? '',
          name: json['name']?.toString() ?? '',
          desc: json['desc']?.toString() ?? '',
        );
}

/// Report group (FINANCIAL / SALES / PURCHASE / INVENTORY / ...).
class ReportGroupModel {
  final String title;
  final bool locked;
  final List<ReportItemModel> items;

  ReportGroupModel({
    required this.title,
    required this.locked,
    required this.items,
  });

  factory ReportGroupModel.fromJson(Map<String, dynamic> json) =>
      ReportGroupModel(
        title: json['title']?.toString() ?? '',
        locked: json['locked'] == true,
        items: (json['items'] as List? ?? const [])
            .whereType<Map>()
            .map((e) => ReportItemModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}
