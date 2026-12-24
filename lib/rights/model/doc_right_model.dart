// doc_right_model.dart

/// The user's rights on one document type: View, Create, Approve, Rate (edit rate).
class DocRightModel {
  final String code; // IND / PO / SO / GRN / RC
  final bool view;
  final bool create;
  final bool approve;
  final bool rate;

  DocRightModel({
    required this.code,
    required this.view,
    required this.create,
    required this.approve,
    required this.rate,
  });

  factory DocRightModel.fromJson(Map<String, dynamic> json) => DocRightModel(
    code: json['code']?.toString() ?? '',
    view: json['view'] == true,
    create: json['create'] == true,
    approve: json['approve'] == true,
    rate: json['rate'] == true,
  );
}

/// The user's rights on one ERP screen (from "start/bootstrap").
class ScreenRightModel {
  final String name;
  final String module;
  final bool view;
  final bool create;
  final bool edit;
  final bool delete;

  ScreenRightModel({
    required this.name,
    required this.module,
    required this.view,
    required this.create,
    required this.edit,
    required this.delete,
  });

  factory ScreenRightModel.fromJson(Map<String, dynamic> json) {
    final rights = json['rights'] is Map ? json['rights'] as Map : const {};
    return ScreenRightModel(
      name: json['name']?.toString() ?? '',
      module: json['module']?.toString() ?? '',
      view: rights['view'] == true,
      create: rights['create'] == true,
      edit: rights['edit'] == true,
      delete: rights['delete'] == true,
    );
  }
}
