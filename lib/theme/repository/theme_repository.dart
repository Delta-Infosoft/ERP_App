// theme_repository.dart
// Only fetches and parses the company theme (set on the website; changes over time).
// STATIC for now: returns the JSON the theme API will send. When the API is ready,
// replace the body of getTheme() with the API call — nothing else changes.
// To try another theme now, change the colours / font below.

import 'package:erp_app/theme/model/company_theme_model.dart';

class ThemeRepository {
  Future<ThemeResponse> getTheme() async {
    return ThemeResponse.fromJson(_staticResponse);
  }

  static const Map<String, dynamic> _staticResponse = {
    'logoUrl': null,
    'theme': {
      'source': 'company',
      'name': 'Delta Green',
      'primary': '#0B7A54',
      'primaryLight': '#16A34A',
      'primaryDark': '#0B5E45',
      'accent': '#16A34A',
      'gradientFrom': '#0B5E45',
      'gradientTo': '#0B5E45',
      'onPrimary': '#FFFFFF',
      'light': {
        'background': '#F4F6F8',
        'surface': '#FFFFFF',
        'text': '#17212B',
        'textMuted': '#5B6472',
        'border': '#E4E8EC',
      },
      'status': {
        'approved': '#16A34A',
        'rejected': '#B42318',
        'pending': '#E8890C',
        'info': '#2F6FEB',
      },
      'font': {'family': 'Inter', 'baseSize': 14},
    },
  };
}
