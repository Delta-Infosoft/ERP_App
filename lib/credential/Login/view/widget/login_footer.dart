// login_footer.dart
// Divider + version / copyright, as on the web sign-in.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:flutter/material.dart';

class LoginFooter extends StatelessWidget {
  final String appVersion;

  const LoginFooter({super.key, required this.appVersion});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final style = b.font(size: 12, color: b.textMuted);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: b.border)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text('Delta iERP 2.0 · v$appVersion', style: style),
          Text(
            '© ${DateTime.now().year} Delta Infosoft Pvt. Ltd.',
            style: style,
          ),
        ],
      ),
    );
  }
}
