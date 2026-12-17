// rights_repository.dart
// Only fetches and parses the user's access rights.
// STATIC for now: returns the JSON the rights API will send (set by the administrator on the web).

import 'package:erp_app/rights/model/doc_right_model.dart';

class RightsRepository {
  Future<List<DocRightModel>> getRights() async {
    return _static.map(DocRightModel.fromJson).toList();
  }

  static const List<Map<String, dynamic>> _static = [
    {
      'code': 'IND',
      'view': true,
      'create': true,
      'approve': true,
      'rate': false,
    },
    {'code': 'PO', 'view': true, 'create': true, 'approve': true, 'rate': true},
    {'code': 'SO', 'view': true, 'create': true, 'approve': true, 'rate': true},
    {
      'code': 'GRN',
      'view': true,
      'create': true,
      'approve': true,
      'rate': false,
    },
    {'code': 'RC', 'view': true, 'create': true, 'approve': true, 'rate': true},
  ];
}
