// entry_form_field_model.dart
// Dynamic form field, picker record, line, action, and save response models for Entry APIs.

enum EntryFieldType {
  text,
  multiline,
  number,
  qty,
  money,
  date,
  yesno,
  choice,
  record,
}

class EntryChoiceOption {
  final String value;
  final String label;

  const EntryChoiceOption({required this.value, required this.label});

  factory EntryChoiceOption.fromJson(dynamic json) {
    if (json is Map) {
      final v = json['value']?.toString() ?? '';
      final l = json['label']?.toString() ?? v;
      return EntryChoiceOption(value: v, label: l);
    }
    final s = json?.toString() ?? '';
    return EntryChoiceOption(value: s, label: s);
  }
}

class EntryFormFieldModel {
  final String key;
  final String label;
  final EntryFieldType type;
  final bool required;
  final dynamic defaultValue;
  final String help;
  final String suffix;
  final List<EntryChoiceOption> options;
  final String recordKind; // customer | vendor | party | ledger | item | store
  final bool many;
  final dynamic min;
  final dynamic max;
  final int? maxLength;
  final String notBefore;
  final String not;

  /// Fields whose answers this picker's list is narrowed by.
  final List<String> dependsOn;

  /// Shown, filled by a pick, not typed.
  final bool readOnly;

  const EntryFormFieldModel({
    required this.key,
    required this.label,
    required this.type,
    required this.required,
    this.defaultValue,
    this.help = '',
    this.suffix = '',
    this.options = const [],
    this.recordKind = '',
    this.many = false,
    this.min,
    this.max,
    this.maxLength,
    this.notBefore = '',
    this.not = '',
    this.dependsOn = const [],
    this.readOnly = false,
  });

  static EntryFieldType parseType(String? raw) => switch (raw) {
    'multiline' => EntryFieldType.multiline,
    'number' => EntryFieldType.number,
    'qty' => EntryFieldType.qty,
    'money' => EntryFieldType.money,
    'date' => EntryFieldType.date,
    'yesno' => EntryFieldType.yesno,
    'choice' => EntryFieldType.choice,
    'record' => EntryFieldType.record,
    _ => EntryFieldType.text,
  };

  factory EntryFormFieldModel.fromJson(Map<String, dynamic> json) =>
      EntryFormFieldModel(
        key: json['key']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        type: parseType(json['type']?.toString()),
        required: json['required'] == true,
        defaultValue: json['default'],
        help: json['help']?.toString() ?? '',
        suffix: json['suffix']?.toString() ?? '',
        options: [
          for (final o in json['options'] as List? ?? const [])
            EntryChoiceOption.fromJson(o),
        ],
        recordKind: json['recordKind']?.toString() ?? '',
        many: json['many'] == true,
        min: json['min'],
        max: json['max'],
        maxLength: int.tryParse(json['maxLength']?.toString() ?? ''),
        notBefore: json['notBefore']?.toString() ?? '',
        not: json['not']?.toString() ?? '',
        dependsOn: [
          for (final k in json['dependsOn'] as List? ?? const []) '$k',
        ],
        readOnly: json['readOnly'] == true,
      );
}

class EntryLinesSpecModel {
  final String label;
  final int min;
  final String? uniqueBy;

  /// The line field every line must have (a product, a ledger, an order line).
  final String? idKey;
  final List<EntryFormFieldModel> fields;

  const EntryLinesSpecModel({
    required this.label,
    required this.min,
    this.uniqueBy,
    this.idKey,
    required this.fields,
  });

  factory EntryLinesSpecModel.fromJson(Map<String, dynamic> json) =>
      EntryLinesSpecModel(
        label: json['label']?.toString() ?? 'Items',
        min: int.tryParse(json['min']?.toString() ?? '') ?? 0,
        uniqueBy: json['uniqueBy']?.toString(),
        idKey: json['idKey']?.toString(),
        fields: [
          for (final f in json['fields'] as List? ?? const [])
            if (f is Map)
              EntryFormFieldModel.fromJson(Map<String, dynamic>.from(f)),
        ],
      );
}

class EntryActionModel {
  final String key;
  final String label;
  final bool submit;
  final bool allowed;

  const EntryActionModel({
    required this.key,
    required this.label,
    required this.submit,
    required this.allowed,
  });

  factory EntryActionModel.fromJson(Map<String, dynamic> json) =>
      EntryActionModel(
        key: json['key']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        submit: json['submit'] == true,
        allowed: json['allowed'] != false,
      );
}

class EntryFormSpecModel {
  final String documentType;
  final String title;
  final List<EntryFormFieldModel> fields;
  final EntryLinesSpecModel? lines;
  final List<EntryActionModel> actions;
  final List<String> notes;

  const EntryFormSpecModel({
    required this.documentType,
    required this.title,
    required this.fields,
    this.lines,
    required this.actions,
    required this.notes,
  });

  factory EntryFormSpecModel.fromJson(Map<String, dynamic> json) =>
      EntryFormSpecModel(
        documentType: json['documentType']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        fields: [
          for (final f in json['fields'] as List? ?? const [])
            if (f is Map)
              EntryFormFieldModel.fromJson(Map<String, dynamic>.from(f)),
        ],
        lines: json['lines'] is Map
            ? EntryLinesSpecModel.fromJson(
                Map<String, dynamic>.from(json['lines'] as Map),
              )
            : null,
        actions: [
          for (final a in json['actions'] as List? ?? const [])
            if (a is Map)
              EntryActionModel.fromJson(Map<String, dynamic>.from(a)),
        ],
        notes: [
          for (final n in json['notes'] as List? ?? const [])
            if (n != null && n.toString().trim().isNotEmpty) n.toString(),
        ],
      );
}

/// Record returned by `records/find` (store, item, customer, vendor, party, ledger).
class EntryRecordModel {
  final String id;
  final String name;
  final String code;
  final String detail;
  final String unit;
  final int decimals;

  /// Fields this record sets when it is picked.
  final Map<String, dynamic> fill;

  const EntryRecordModel({
    required this.id,
    required this.name,
    this.code = '',
    this.detail = '',
    this.unit = '',
    this.decimals = 2,
    this.fill = const {},
  });

  factory EntryRecordModel.fromJson(Map<String, dynamic> json) =>
      EntryRecordModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        code: json['code']?.toString() ?? '',
        detail: json['detail']?.toString() ?? '',
        unit: json['unit']?.toString() ?? '',
        decimals: int.tryParse(json['decimals']?.toString() ?? '') ?? 2,
        fill: json['fill'] is Map
            ? Map<String, dynamic>.from(json['fill'] as Map)
            : const {},
      );
}

/// One line row on the dynamic entry form.
class EntryLineRowModel {
  final Map<String, dynamic> values;
  final Map<String, EntryRecordModel> selectedRecords;

  /// Changes when the app itself fills the line, so its text boxes are redrawn.
  final int revision;

  EntryLineRowModel({
    required this.values,
    this.selectedRecords = const {},
    int? revision,
  }) : revision = revision ?? _nextRevision++;

  static int _nextRevision = 0;

  EntryLineRowModel copyWith({
    Map<String, dynamic>? values,
    Map<String, EntryRecordModel>? selectedRecords,
    bool redraw = false,
  }) => EntryLineRowModel(
    revision: redraw ? null : revision,
    values: values ?? Map<String, dynamic>.from(this.values),
    selectedRecords:
        selectedRecords ??
        Map<String, EntryRecordModel>.from(this.selectedRecords),
  );
}

/// Answer of `POST /api/mobile/v1/entry/save`.
class EntrySaveResponseModel {
  final String documentType;
  final String documentId;
  final String number;
  final String status;
  final String approvalStatus;
  final String waitingOn;
  final String message;
  final String warning;

  const EntrySaveResponseModel({
    required this.documentType,
    required this.documentId,
    required this.number,
    required this.status,
    required this.approvalStatus,
    required this.waitingOn,
    required this.message,
    required this.warning,
  });

  factory EntrySaveResponseModel.fromJson(Map<String, dynamic> json) =>
      EntrySaveResponseModel(
        documentType: json['documentType']?.toString() ?? '',
        documentId: json['documentId']?.toString() ?? '',
        number: json['number']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        approvalStatus: json['approvalStatus']?.toString() ?? '',
        waitingOn: json['waitingOn']?.toString() ?? '',
        message: json['message']?.toString() ?? '',
        warning: json['warning']?.toString() ?? '',
      );
}
