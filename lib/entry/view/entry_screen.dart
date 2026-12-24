// entry_screen.dart
// Entry tab ("New entry"): the forms the user may open from `start/bootstrap`, with their rights.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/entry/viewmodel/entry_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EntryScreen extends StatelessWidget {
  const EntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EntryViewModel vm = Get.put(EntryViewModel());
    final b = AppBrand.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabHeader(title: 'New entry', subtitle: vm.companyName),
        Expanded(
          child: Obx(() {
            if (vm.isLoading.value) {
              return Center(child: CircularProgressIndicator(color: b.brand));
            }
            return TabBody(
              onRefresh: vm.load,
              children: [
                Text(
                  'Entry forms enabled for you. Rights are checked before a form opens.',
                  style: b.font(size: 12, color: b.textMuted),
                ),
                const SizedBox(height: 10),
                if (vm.forms.isEmpty)
                  AppCard(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      children: [
                        Text(
                          'No entry forms available',
                          style: b.font(size: 14, weight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Your role does not have any mobile entry forms enabled.',
                          textAlign: TextAlign.center,
                          style: b.font(size: 13, color: b.textMuted),
                        ),
                      ],
                    ),
                  ),
                for (final f in vm.forms) ...[
                  Builder(
                    builder: (_) {
                      final doc = DocTypeModel.of(f.code);
                      return _EntryCard(
                        doc: doc,
                        title: f.label.isNotEmpty ? f.label : doc.name,
                        rightLabel: vm.rightLabel(f),
                        canCreate: f.canCreate,
                        onTap: () => vm.open(f),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            );
          }),
        ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  final DocTypeModel doc;
  final String title;
  final String rightLabel;
  final bool canCreate;
  final VoidCallback onTap;

  const _EntryCard({
    required this.doc,
    required this.title,
    required this.rightLabel,
    required this.canCreate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          IconTile(
            icon: doc.icon,
            bg: doc.bg,
            fg: doc.fg,
            size: 48,
            radius: 14,
            iconSize: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: b.font(size: 14, weight: FontWeight.w600)),
                if (doc.desc.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(doc.desc, style: b.font(size: 12, color: b.textMuted)),
                ],
                const SizedBox(height: 6),
                StatusBadge(
                  rightLabel,
                  kind: canCreate ? BadgeKind.ok : BadgeKind.mute,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          canCreate
              ? AppIcon(AppIcons.plus, size: 18, color: b.brand)
              : Semantics(
                  label: 'Locked',
                  child: AppIcon(AppIcons.lock, size: 18, color: b.chevron),
                ),
        ],
      ),
    );
  }
}
