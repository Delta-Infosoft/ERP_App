// entry_done_screen.dart
// After submit: ✓, server message & warning, summary card, View in approvals / Create another / Back.

import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/approvals/viewmodel/approvals_viewmodel.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/form_widgets.dart';
import 'package:erp_app/entry/viewmodel/entry_form_viewmodel.dart';
import 'package:erp_app/entry/viewmodel/entry_viewmodel.dart';
import 'package:erp_app/home/viewmodel/home_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EntryDoneScreen extends StatelessWidget {
  const EntryDoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final r = Get.arguments as EntryResult;
    final d = DocTypeModel.of(r.code);
    final b = AppBrand.of(context);

    void backToEntry() {
      Get.until((route) => route.settings.name == AppRoutes.home);
      if (Get.isRegistered<HomeViewModel>()) HomeViewModel.to.changeTab(2);
    }

    return Scaffold(
      backgroundColor: b.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 16),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 64),
                    Center(
                      child: ResultHero(
                        icon: AppIcons.check,
                        bg: b.toastOkBg,
                        fg: b.badgeOkText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      r.sentForApproval
                          ? 'Submitted for approval'
                          : 'Entry saved',
                      textAlign: TextAlign.center,
                      style: b.font(size: 22, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      r.message.isNotEmpty
                          ? r.message
                          : (r.sentForApproval
                                ? '${d.name} ${r.no} is now pending with the approver.'
                                : '${d.name} ${r.no} has been saved.'),
                      textAlign: TextAlign.center,
                      style: b.font(size: 13, color: b.textMuted),
                    ),
                    if (r.warning.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      NoteCard(
                        icon: AppIcons.info,
                        text: TextSpan(text: r.warning),
                      ),
                    ],
                    const SizedBox(height: 20),
                    AppCard(
                      child: Column(
                        children: [
                          KeyValueRow(
                            label: 'Document',
                            value: r.no.isNotEmpty ? r.no : r.documentType,
                          ),
                          if (r.status.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            KeyValueRow(label: 'Status', value: r.status),
                          ],
                          if (r.waitingOn.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            KeyValueRow(
                              label: 'Waiting on',
                              value: r.waitingOn,
                            ),
                          ],
                          const SizedBox(height: 8),
                          KeyValueRow(label: 'Items', value: '${r.itemCount}'),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: 20),
                    if (r.sentForApproval &&
                        Get.isRegistered<ApprovalsViewModel>()) ...[
                      ActionButton(
                        label: 'View in approvals',
                        kind: ActionKind.ok,
                        large: true,
                        onTap: () {
                          backToEntry();
                          Get.find<ApprovalsViewModel>().openCode(r.code);
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    ActionButton(
                      label: 'Create another',
                      kind: ActionKind.soft,
                      large: true,
                      onTap: () {
                        backToEntry();
                        if (Get.isRegistered<EntryViewModel>()) {
                          Get.find<EntryViewModel>().openCode(r.documentType);
                        }
                      },
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: TextButton(
                        onPressed: backToEntry,
                        child: Text(
                          'Back to entry forms',
                          style: b.font(
                            size: 13,
                            weight: FontWeight.w600,
                            color: b.brand,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
