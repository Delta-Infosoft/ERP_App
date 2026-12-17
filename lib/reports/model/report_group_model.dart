// report_group_model.dart

/// One report the user can open (Profit & Loss, Day Book, …). [id] also picks its icon.
class ReportItemModel {
  final String id;
  final String name;
  final String desc;

  ReportItemModel({required this.id, required this.name, required this.desc});

  factory ReportItemModel.fromJson(Map<String, dynamic> json) =>
      ReportItemModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        desc: json['desc']?.toString() ?? '',
      );
}

/// FINANCIAL / SALES / PURCHASE / INVENTORY. [locked] = the role has no rights for this group.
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
