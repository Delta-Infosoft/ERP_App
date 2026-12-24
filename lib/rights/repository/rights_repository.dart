// rights_repository.dart
// Only fetches and parses the user's access rights (set by the administrator on the web).
// "My rights" reads them from "start/bootstrap"; the sample list below is still used by
// the Entry screens, which are not connected yet.

import 'package:erp_app/scope/repository/scope_repository.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/rights/model/doc_right_model.dart';

class RightsRepository {
  RightsRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  /// Every screen the server lists for this user, in the server's order.
  Future<List<ScreenRightModel>> getScreens() async {
    final json = await ScopeRepository.bootstrap(_api);
    return [
      for (final s in json['screens'] as List? ?? const [])
        if (s is Map) ScreenRightModel.fromJson(Map<String, dynamic>.from(s)),
    ];
  }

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
