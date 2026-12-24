// entry_form_model.dart

/// One entry form the user may open from `start/bootstrap` (`menu.entries`).
class EntryFormModel {
  final String code; // IND / PO / SO / GRN / RC or raw documentType
  final String documentType; // exact server documentType (e.g. "Indent")
  final String label;
  final bool canCreate;
  final bool canEditRate;
  final bool yearClosed;

  EntryFormModel({
    required this.code,
    String? documentType,
    this.label = '',
    required this.canCreate,
    this.canEditRate = false,
    this.yearClosed = false,
  }) : documentType = documentType ?? code;

  static String codeForDocumentType(String type) {
    final plain = type.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    return switch (plain) {
      'indent' => 'IND',
      'purchaseorder' => 'PO',
      'salesorder' => 'SO',
      'grn' || 'goodsreceipt' || 'goodsreceiptnote' => 'GRN',
      'ratecontract' => 'RC',
      _ => type,
    };
  }

  factory EntryFormModel.fromBootstrapJson(
    Map<String, dynamic> json, {
    bool yearClosed = false,
  }) {
    final docType = json['documentType']?.toString() ?? '';
    return EntryFormModel(
      code: codeForDocumentType(docType),
      documentType: docType,
      label: json['label']?.toString() ?? docType,
      canCreate: (json['allowed'] == true) && !yearClosed,
      yearClosed: yearClosed,
    );
  }

  factory EntryFormModel.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('documentType')) {
      return EntryFormModel.fromBootstrapJson(json);
    }
    final code = json['code']?.toString() ?? '';
    return EntryFormModel(
      code: code,
      documentType: json['documentType']?.toString() ?? code,
      label: json['label']?.toString() ?? '',
      canCreate: json['canCreate'] == true,
      canEditRate: json['canEditRate'] == true,
    );
  }
}
