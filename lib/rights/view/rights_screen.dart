// rights_screen.dart
// "My access rights": role, then per module a matrix of screens × View / Create / Edit / Delete.
// View only: the rights come from the API (set by the administrator on the web); nothing here is editable.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/rights/model/doc_right_model.dart';
import 'package:erp_app/rights/viewmodel/rights_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RightsScreen extends StatelessWidget {
  const RightsScreen({super.key});

  static const _columns = ['View', 'Create', 'Edit', 'Delete'];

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
                  for (final m in vm.modules.entries) ...[
                    const SizedBox(height: 12),
                    _moduleCard(b, m.key, m.value),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    vm.modules.isEmpty
                        ? 'No rights to show. Pull down to try again.'
                        : 'Rights are managed by your administrator in the ERP web console. '
                              'The app reads them at sign-in and on every sync.',
                    style: b.font(size: 12, color: b.textMuted),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _moduleCard(
    AppBrand b,
    String module,
    List<ScreenRightModel> screens,
  ) {
    final head = b.font(size: 12, weight: FontWeight.w700, color: b.textMuted);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MatrixRow(
            first: Text(
              module.isEmpty ? 'Other' : module,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: head,
            ),
            cells: [
              for (final c in _columns)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(c, style: head),
                ),
            ],
            showLine: true,
            vertical: 8,
          ),
          for (var i = 0; i < screens.length; i++)
            _rightRow(b, screens[i], showLine: i < screens.length - 1),
        ],
      ),
    );
  }

  Widget _rightRow(AppBrand b, ScreenRightModel r, {required bool showLine}) {
    return _MatrixRow(
      first: Text(
        r.name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: b.font(size: 13, weight: FontWeight.w600),
      ),
      cells: [
        _Cell(allowed: r.view),
        _Cell(allowed: r.create),
        _Cell(allowed: r.edit),
        _Cell(allowed: r.delete),
      ],
      showLine: showLine,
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
            ? Border(bottom: BorderSide(color: AppBrand.of(context).border))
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

/// ✓ allowed (green), ✕ not allowed (red).
class _Cell extends StatelessWidget {
  final bool allowed;

  const _Cell({required this.allowed});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final (String icon, Color bg, Color fg, String label) = allowed
        ? (AppIcons.check, b.toastOkBg, b.badgeOkText, 'Allowed')
        : (AppIcons.cross, b.toastBadBg, b.badgeNoText, 'Not allowed');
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
