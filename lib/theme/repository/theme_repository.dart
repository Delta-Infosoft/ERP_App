// theme_repository.dart
// Only fetches and parses the company theme (set on the website; changes over time).

import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/theme/model/company_theme_model.dart';
import 'package:flutter/foundation.dart';

class ThemeRepository {
  ThemeRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  /// The theme of [companyName], or the server's default theme if it is not listed.
  Future<ThemeResponse> getTheme(String companyName) async {
    final json = await _api.post(ApiUrl.theme, const {}, auth: true);
    Map? company;
    for (final c in json['companies'] as List? ?? const []) {
      if (c is Map && c['name']?.toString() == companyName) {
        company = c;
        break;
      }
    }
    final theme = company?['theme'] ?? json['default'];
    if (theme is! Map) throw const FormatException('Theme answer has no theme');
    debugPrint(
      'Theme: ${company == null ? 'default' : companyName} '
      '(${theme['source']}, ${theme['name']}, ${theme['primary']})',
    );
    return ThemeResponse.fromJson({
      'theme': theme,
      'logoUrl': company?['logoUrl'],
    });
  }
}
