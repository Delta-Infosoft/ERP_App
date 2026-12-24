// entry_denied_screen.dart
// "Access restricted" when the role has no Create right (as the prototype): rights for the type,
// Request access, Go back.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/form_widgets.dart';
import 'package:erp_app/rights/model/doc_right_model.dart';
import 'package:erp_app/rights/repository/rights_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EntryDeniedScreen extends StatelessWidget {
  const EntryDeniedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final code =
        ((Get.arguments as Map?) ?? const {})['code']?.toString() ?? 'PO';
    final d = DocTypeModel.of(code);
    final b = AppBrand.of(context);

    return Scaffold(
      backgroundColor: b.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SquareIconButton(
                    icon: AppIcons.back,
                    onTap: Get.back,
                    tooltip: 'Back',
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      d.name,
                      style: b.font(size: 16, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: ResultHero(
                        icon: AppIcons.lockKeyhole,
                        bg: Color(0xFFFFF4DB),
                        fg: Color(0xFF8A4B06),
                        round: false,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Access restricted',
                      textAlign: TextAlign.center,
                      style: b.font(size: 22, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    Text.rich(
                      TextSpan(
                        style: b.font(size: 13, color: b.textMuted),
                        children: [
                          const TextSpan(text: 'Your role '),
                          TextSpan(
                            text: PrefConfig.userRole,
                            style: b.font(
                              size: 13,
                              weight: FontWeight.w700,
                              color: b.text,
                            ),
                          ),
                          TextSpan(
                            text:
                                " in ${PrefConfig.companyName} doesn't have the ",
                          ),
                          TextSpan(
                            text: 'Create',
                            style: b.font(
                              size: 13,
                              weight: FontWeight.w700,
                              color: b.text,
                            ),
                          ),
                          TextSpan(text: ' right for ${d.name}.'),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FutureBuilder<List<ScreenRightModel>>(
                      future: RightsRepository().getScreens(),
                      builder: (context, snap) {
                        // The screen of this document, as the server lists it.
                        final name = d.name.toLowerCase();
                        final r = snap.data?.firstWhereOrNull(
                          (x) => x.name.toLowerCase().contains(name),
                        );
                        final rights = [
                          ('View', r?.view ?? false),
                          ('Create', r?.create ?? false),
                          ('Edit', r?.edit ?? false),
                          ('Delete', r?.delete ?? false),
                        ];
                        return AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Your rights for ${d.code}',
                                style: b.font(size: 12, color: b.textMuted),
                              ),
                              const SizedBox(height: 8),
                              TwoColumnGrid(
                                children: [
                                  for (final (label, ok) in rights)
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: StatusBadge(
                                        '${ok ? '✓' : '✕'} $label',
                                        kind: ok ? BadgeKind.ok : BadgeKind.no,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ActionButton(
                    label: 'Request access',
                    kind: ActionKind.ok,
                    large: true,
                    onTap: () => AppToast.show(
                      'Access request sent to your administrator',
                      kind: ToastKind.ok,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ActionButton(
                    label: 'Go back',
                    kind: ActionKind.soft,
                    large: true,
                    onTap: Get.back,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
