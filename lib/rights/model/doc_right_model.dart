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
