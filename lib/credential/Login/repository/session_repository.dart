// session_repository.dart
// Calls for a signed-in session. Only calls APIs and parses models.

import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/credential/Login/model/login_response_model.dart';

class SessionRepository {
  SessionRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  /// A new token for the one in use.
  Future<RefreshResponseModel> refresh() async => RefreshResponseModel.fromJson(
    await _api.post(ApiUrl.refresh, const {}, auth: true),
  );

  /// End the session on the server.
  Future<void> logout() => _api.post(ApiUrl.logout, const {}, auth: true);
}
