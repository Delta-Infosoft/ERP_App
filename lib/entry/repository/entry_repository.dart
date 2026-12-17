// entry_repository.dart
// Only fetches entry forms and submits entries.
// STATIC for now (as the prototype): form fields and items are fixed; a submitted document that
// needs approval is added to the approvals, so it shows up there as pending.

import 'package:erp_app/approvals/repository/approvals_repository.dart';
import 'package:erp_app/entry/model/entry_form_field_model.dart';
import 'package:erp_app/entry/model/entry_form_model.dart';
import 'package:intl/intl.dart';

class EntryRepository {
  /// Next document number per session (as the prototype: …/26-27/143, 144, …).
  static int _seq = 143;

  Future<List<EntryFormModel>> getForms() async {
    return _forms.map(EntryFormModel.fromJson).toList();
  }

  /// Header fields of the form for [code].
  Future<List<EntryFormFieldModel>> getFields(String code) async {
    final dates = [2, 5, 10, 15, 31]
        .map(
          (d) =>
              DateFormat('dd MMM yyyy')
                  .format(DateTime.now().add(Duration(days: d))),
        )
        .toList();
    final fields = switch (code) {
      'IND' => [
        {
          'k': 'party',
          'l': 'Department',
          't': 'pick',
          'opts': _depts,
          'req': true,
        },
        {'k': 'reqDate', 'l': 'Required by', 't': 'pick', 'opts': dates},
        {
          'k': 'priority',
          'l': 'Priority',
          't': 'pick',
          'opts': ['Normal', 'Urgent', 'Critical'],
        },
      ],
      'PO' => [
        {
          'k': 'party',
          'l': 'Supplier',
          't': 'pick',
          'opts': _suppliers,
          'req': true,
        },
        {
          'k': 'ref',
          'l': 'Against indent',
          't': 'pick',
          'opts': [
            'IND/26-27/118',
            'IND/26-27/121',
            'IND/26-27/127',
            'Direct (no indent)',
          ],
        },
        {'k': 'delDate', 'l': 'Delivery date', 't': 'pick', 'opts': dates},
        {'k': 'terms', 'l': 'Payment terms', 't': 'pick', 'opts': _terms},
      ],
      'SO' => [
        {
          'k': 'party',
          'l': 'Customer',
          't': 'pick',
          'opts': _customers,
          'req': true,
        },
        {
          'k': 'cpo',
          'l': 'Customer PO no.',
          't': 'text',
          'ph': 'e.g. CPO-4471',
        },
        {'k': 'delDate', 'l': 'Delivery date', 't': 'pick', 'opts': dates},
        {'k': 'terms', 'l': 'Payment terms', 't': 'pick', 'opts': _terms},
      ],
      'GRN' => [
        {
          'k': 'party',
          'l': 'Supplier',
          't': 'pick',
          'opts': _suppliers,
          'req': true,
        },
        {
          'k': 'ref',
          'l': 'Against PO',
          't': 'pick',
          'opts': ['PO/26-27/131', 'PO/26-27/128', 'PO/26-27/122'],
        },
        {
          'k': 'challan',
          'l': 'Supplier challan no.',
          't': 'text',
          'ph': 'e.g. SC-2291',
        },
        {
          'k': 'vehicle',
          'l': 'Vehicle no.',
          't': 'text',
          'ph': 'GJ 01 AB 1234',
        },
      ],
      'RC' => [
        {
          'k': 'party',
          'l': 'Supplier',
          't': 'pick',
          'opts': _suppliers,
          'req': true,
        },
        {
          'k': 'from',
          'l': 'Valid from',
          't': 'pick',
          'opts': dates.take(2).toList(),
        },
        {
          'k': 'to',
          'l': 'Valid to',
          't': 'pick',
          'opts': ['31 Mar 2027', '30 Jun 2027', '30 Nov 2027'],
        },
      ],
      _ => <Map<String, dynamic>>[],
    };
    return fields.map(EntryFormFieldModel.fromJson).toList();
  }

  Future<List<EntryItemModel>> getItems() async =>
      _items.map(EntryItemModel.fromJson).toList();

  /// The number the next document of [code] will get.
  String nextNumber(String code) => '$code/26-27/$_seq';

  /// Saves the entry. Types that need approval go to the approvals as pending.
  /// Returns the document number.
  Future<String> submit({
    required String code,
    required bool needsApproval,
    required String party,
    required List<EntryLineModel> lines,
    required bool hasRate,
    required String remarks,
  }) async {
    final no = nextNumber(code);
    _seq++;
    if (needsApproval) {
      ApprovalsRepository.addPending({
        'id': '$code-new-$no',
        'code': code,
        'no': no,
        'party': party,
        'date': DateTime.now().toIso8601String(),
        'raisedBy': 'You',
        'status': 'Pending',
        'remark': remarks,
        'actedBy': '',
        'lines': [
          for (final l in lines)
            {
              'name': l.name,
              'unit': l.unit,
              'qty': l.qty,
              'rate': hasRate ? l.rate : 0,
            },
        ],
      });
    }
    return no;
  }

  static const _forms = [
    {'code': 'IND', 'canCreate': true, 'canEditRate': false},
    {'code': 'PO', 'canCreate': true, 'canEditRate': true},
    {'code': 'SO', 'canCreate': true, 'canEditRate': true},
    {'code': 'GRN', 'canCreate': true, 'canEditRate': false},
    {'code': 'RC', 'canCreate': true, 'canEditRate': true},
  ];
  static const _depts = [
    'Production',
    'Maintenance',
    'Stores',
    'Quality',
    'Admin',
  ];
  static const _terms = ['Advance', '15 days', '30 days', '45 days', '60 days'];
  static const _suppliers = [
    'Sunrise Steel Traders',
    'Gujarat Polymers',
    'Patel Hardware Co.',
    'Mahavir Packaging',
    'Kaveri Electricals',
    'Shakti Castings',
    'Om Copper Wires',
  ];
  static const _customers = [
    'Aadarsh Exotica',
    'Aaditya Poly Pipes',
    'Aagam Palace',
    'AB Esmer & Co.',
    'Rajubhai Gamda',
    'G T Traders',
    'Gurukrupa Pump',
    'Rimco Thermopack',
  ];
  static const _items = [
    {'name': 'Self priming FH-520 0.5 HP', 'unit': 'PCS', 'rate': 4300},
    {
      'name': '0.50 HP SP 1440 RPM foot mounted motor',
      'unit': 'PCS',
      'rate': 5500,
    },
    {
      'name': '0.50X10 V4 SP AR sub pump set silver',
      'unit': 'PCS',
      'rate': 6383,
    },
    {
      'name': '0.50X10 V4 SP CR sub pump set regular',
      'unit': 'PCS',
      'rate': 18000,
    },
    {
      'name': '0.50X9 V3 SP CR sub pump set regular',
      'unit': 'PCS',
      'rate': 4867,
    },
    {'name': '0.6 mm golden wire', 'unit': 'KG', 'rate': 812},
    {'name': '0.6 mm white wire', 'unit': 'KG', 'rate': 765},
    {'name': 'Cast iron impeller 4"', 'unit': 'PCS', 'rate': 1240},
    {'name': 'PVC column pipe 1.5"', 'unit': 'MTR', 'rate': 186},
  ];
}
