// entry_form_model.dart

/// One entry form the user may open, with the user's rights on it.
class EntryFormModel {
  final String code; // IND / PO / SO / GRN / RC
  final bool canCreate;
  final bool canEditRate;

  EntryFormModel({
    required this.code,
    required this.canCreate,
    required this.canEditRate,
  });

  factory EntryFormModel.fromJson(Map<String, dynamic> json) => EntryFormModel(
    code: json['code']?.toString() ?? '',
    canCreate: json['canCreate'] == true,
    canEditRate: json['canEditRate'] == true,
  );
}
