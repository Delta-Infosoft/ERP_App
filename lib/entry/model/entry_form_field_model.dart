// entry_form_field_model.dart
// Header fields of an entry form (Supplier, Delivery date, …) and the items that can be added.

enum EntryFieldType { pick, text }

class EntryFormFieldModel {
  final String key;
  final String label;
  final EntryFieldType type;
  final bool required;
  final List<String> options; // pick fields
  final String placeholder; // text fields

  EntryFormFieldModel({
    required this.key,
    required this.label,
    required this.type,
    required this.required,
    required this.options,
    required this.placeholder,
  });

  factory EntryFormFieldModel.fromJson(Map<String, dynamic> json) =>
      EntryFormFieldModel(
        key: json['k']?.toString() ?? '',
        label: json['l']?.toString() ?? '',
        type: json['t'] == 'text' ? EntryFieldType.text : EntryFieldType.pick,
        required: json['req'] == true,
        options: (json['opts'] as List? ?? const [])
            .map((e) => e.toString())
            .toList(),
        placeholder: json['ph']?.toString() ?? '',
      );
}

/// An item that can be added to an entry, with its unit and list rate.
class EntryItemModel {
  final String name;
  final String unit;
  final double rate;

  EntryItemModel({required this.name, required this.unit, required this.rate});

  factory EntryItemModel.fromJson(Map<String, dynamic> json) => EntryItemModel(
    name: json['name']?.toString() ?? '',
    unit: json['unit']?.toString() ?? '',
    rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
  );
}

/// One line on the form being filled in.
class EntryLineModel {
  final String name;
  final String unit;
  final int qty;
  final double rate;

  EntryLineModel({
    required this.name,
    required this.unit,
    required this.qty,
    required this.rate,
  });

  double get amount => qty * rate;

  EntryLineModel copyWith({int? qty, double? rate}) => EntryLineModel(
    name: name,
    unit: unit,
    qty: qty ?? this.qty,
    rate: rate ?? this.rate,
  );
}
