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

  /// Who is signed in, and the companies they may open.
  Future<({UserModel user, List<CompanyModel> companies})> me() async {
    final json = await _api.post(ApiUrl.me, const {}, auth: true);
    final user = json['user'];
    return (
      user: UserModel.fromJson(
        user is Map ? Map<String, dynamic>.from(user) : const {},
      ),
      companies: [
        for (final c in json['companies'] as List? ?? const [])
          if (c is Map) CompanyModel.fromJson(Map<String, dynamic>.from(c)),
      ],
    );
  }

  /// This phone stays signed in; every other session ends.
  Future<MessageResponseModel> changePassword(
    String currentPassword,
    String newPassword,
  ) async => MessageResponseModel.fromJson(
    await _api.post(ApiUrl.changePassword, {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    }, auth: true),
  );

  /// End the session on the server.
  Future<void> logout() => _api.post(ApiUrl.logout, const {}, auth: true);
}
