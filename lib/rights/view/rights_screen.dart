// rights_screen.dart
// "My access rights": role, then a matrix of documents × View / Create / Approve / Rate.
// View only: the rights come from the API (set by the administrator on the web); nothing here is editable.

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/rights/model/doc_right_model.dart';
import 'package:erp_app/rights/viewmodel/rights_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RightsScreen extends StatelessWidget {
  const RightsScreen({super.key});

  static const _columns = ['View', 'Create', 'Approve', 'Rate'];

  @override
  Widget build(BuildContext context) {
    final RightsViewModel vm = Get.put(RightsViewModel());
    final b = AppBrand.of(context);

    return Scaffold(
      backgroundColor: b.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailHeader(title: 'My access rights', subtitle: vm.companyName),
          Expanded(
            child: Obx(() {
              if (vm.isLoading.value) {
                return Center(child: CircularProgressIndicator(color: b.brand));
              }
              return TabBody(
                onRefresh: vm.load,
                children: [
                  AppCard(
                    child: Row(
                      children: [
                        IconTile(
                          icon: AppIcons.user,
                          bg: b.tint(0.10),
                          fg: b.brand,
                          size: 40,
                          radius: 12,
                          iconSize: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Role in this company',
                                style: b.font(size: 12, color: b.textMuted),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                vm.role,
                                style: b.font(
                                  size: 14,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _MatrixRow(
                          first: Text(
                            'Document',
                            style: b.font(
                              size: 12,
                              weight: FontWeight.w700,
                              color: b.textMuted,
                            ),
                          ),
                          cells: [
                            for (final c in _columns)
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  c,
                                  style: b.font(
                                    size: 12,
                                    weight: FontWeight.w700,
                                    color: b.textMuted,
                                  ),
                                ),
                              ),
                          ],
                          showLine: true,
                          vertical: 8,
                        ),
                        for (final r in vm.rights) _rightRow(b, r),
                        const SizedBox(height: 12),
                        Text(
                          'Rights are managed by your administrator in the ERP web console. '
                          'The app reads them at sign-in and on every sync.',
                          style: b.font(size: 12, color: b.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _rightRow(AppBrand b, DocRightModel r) {
    final d = DocTypeModel.of(r.code);
    return _MatrixRow(
      first: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(d.code, style: b.font(size: 13, weight: FontWeight.w600)),
          Text(
            d.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: b.font(size: 12, color: b.textMuted),
          ),
        ],
      ),
      cells: [
        _Cell(allowed: r.view),
        _Cell(allowed: r.create),
        _Cell(allowed: r.approve),
        _Cell(allowed: r.rate, notApplicable: !d.hasRate),
      ],
      showLine: true,
      vertical: 10,
    );
  }
}

/// Document column (wider) + 4 equal right columns, with a thin line below.
class _MatrixRow extends StatelessWidget {
  final Widget first;
  final List<Widget> cells;
  final bool showLine;
  final double vertical;

  const _MatrixRow({
    required this.first,
    required this.cells,
    required this.showLine,
    required this.vertical,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: vertical),
      decoration: BoxDecoration(
        border: showLine
            ? const Border(bottom: BorderSide(color: Color(0xFFEEF0F4)))
            : null,
      ),
      child: Row(
        children: [
          Expanded(flex: 18, child: first),
          for (final c in cells) ...[
            const SizedBox(width: 4),
            Expanded(flex: 10, child: Center(child: c)),
          ],
        ],
      ),
    );
  }
}

/// ✓ allowed (green), ✕ not allowed (red), – not applicable (grey).
class _Cell extends StatelessWidget {
  final bool allowed;
  final bool notApplicable;

  const _Cell({required this.allowed, this.notApplicable = false});

  @override
  Widget build(BuildContext context) {
    final (String icon, Color bg, Color fg, String label) = notApplicable
        ? (
            AppIcons.dash,
            AppColors.badgeMuteBg,
            AppColors.badgeMuteText,
            'Not applicable',
          )
        : allowed
        ? (
            AppIcons.check,
            AppColors.toastOkBg,
            AppColors.badgeOkText,
            'Allowed',
          )
        : (
            AppIcons.cross,
            AppColors.toastBadBg,
            AppColors.badgeNoText,
            'Not allowed',
          );
    return Semantics(
      label: label,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: AppIcon(icon, size: 14, color: fg, strokeWidth: 2.2),
      ),
    );
  }
}
