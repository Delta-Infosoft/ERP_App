// scope_model.dart
// A company and a financial year the user may work in (from `start/bootstrap`).

class ScopeCompany {
  final String id;
  final String name;

  const ScopeCompany({required this.id, required this.name});

  factory ScopeCompany.fromJson(Map<String, dynamic> json) => ScopeCompany(
    id: json['companyId']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
  );
}

class ScopeYear {
  final String id;
  final String name;
  final bool isCurrent;
  final bool isLocked; // closed: read only

  const ScopeYear({
    required this.id,
    required this.name,
    required this.isCurrent,
    required this.isLocked,
  });

  factory ScopeYear.fromJson(Map<String, dynamic> json) => ScopeYear(
    id: json['fiscalYearId']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    isCurrent: json['isCurrent'] == true,
    isLocked: json['isLocked'] == true,
  );
}
