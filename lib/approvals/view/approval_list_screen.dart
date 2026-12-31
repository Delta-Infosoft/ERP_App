// approval_list_screen.dart
// "PO Approval": Waiting on me / Approved / Rejected, document cards with approve / reject,
// select-all and a bulk bar (as the prototype).

import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/approvals/view/widget/approval_doc_card.dart';
import 'package:erp_app/approvals/view/widget/reject_reason_sheet.dart';
import 'package:erp_app/approvals/viewmodel/approval_list_viewmodel.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_loader.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ApprovalListScreen extends StatelessWidget {
  const ApprovalListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = (Get.arguments as Map?) ?? const {};
    final code = args['code']?.toString() ?? 'PO';
    final entityType = args['entityType']?.toString() ?? code;
    final vm = Get.isRegistered<ApprovalListViewModel>(tag: code)
        ? Get.find<ApprovalListViewModel>(tag: code)
        : Get.put(
            ApprovalListViewModel(
              code: code,
              entityType: entityType,
              canApprove: args['canApprove'] == true,
            ),
            tag: code,
          );
    final d = DocTypeModel.of(code);
    final b = AppBrand.of(context);

    Future<void> reject(List<String> ids) async {
      final reason = await showRejectReasonSheet(context, count: ids.length);
      if (reason != null) await vm.reject(ids, reason);
    }

    return Scaffold(
      backgroundColor: b.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailHeader(
            title: '${d.code} Approval',
            subtitle: '${d.name} · ${PrefConfig.companyName}',
            action: vm.canApprove
                ? Obx(
                    () => vm.filter.value.index == 0
                        ? SquareIconButton(
                            icon: AppIcons.selectAll,
                            onTap: vm.selectAllPending,
                            tooltip: 'Select all pending',
                          )
                        : const SizedBox.shrink(),
                  )
                : null,
            bottom: Obx(
              () => SegmentedTabs(
                sizeByText: true,
                labels: [
                  for (final f in ApprovalListViewModel.filters)
                    '${ApprovalListViewModel.filterLabel(f)} (${vm.countOf(f)})',
                ],
                selected: ApprovalListViewModel.filters.indexOf(
                  vm.filter.value,
                ),
                onChanged: (i) =>
                    vm.setFilter(ApprovalListViewModel.filters[i]),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (vm.isLoading.value) {
                return Center(child: CircularProgressIndicator(color: b.brand));
              }
              final rows = vm.shown;
              return TabBody(
                onRefresh: vm.load,
                children: [
                  if (!vm.canApprove) ...[
                    NoteCard(
                      icon: AppIcons.eye,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'View only. ',
                            style: b.font(
                              size: 13,
                              weight: FontWeight.w700,
                              color: b.badgeWaitText,
                            ),
                          ),
                          TextSpan(
                            text:
                                "Your role (${PrefConfig.userRole}) doesn't have the Approve right for ${d.name}.",
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (rows.isEmpty && vm.isTabLoading)
                    const AppLoader(padding: EdgeInsets.symmetric(vertical: 40))
                  else if (rows.isEmpty)
                    AppCard(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        children: [
                          Text(
                            'Nothing here',
                            style: b.font(size: 14, weight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'No ${ApprovalListViewModel.filterLabel(vm.filter.value).toLowerCase()} documents for this period.',
                            textAlign: TextAlign.center,
                            style: b.font(size: 13, color: b.textMuted),
                          ),
                        ],
                      ),
                    ),
                  for (final doc in rows) ...[
                    ApprovalDocCard(
                      doc: doc,
                      canApprove: vm.canApprove,
                      selected: vm.selected.contains(doc.id),
                      onToggle: () => vm.toggle(doc.id),
                      onDetails: () => Get.toNamed(
                        AppRoutes.approvalDetail,
                        arguments: {'code': code, 'id': doc.id},
                      ),
                      onApprove: () => vm.needsOwnScreen(doc.id)
                          ? Get.toNamed(
                              AppRoutes.approvalDetail,
                              arguments: {'code': code, 'id': doc.id},
                            )
                          : vm.approve([doc.id]),
                      onReject: () => reject([doc.id]),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              );
            }),
          ),
          Obx(() {
            if (vm.selected.isEmpty) return const SizedBox.shrink();
            return BottomActionBar(
              children: [
                Expanded(
                  child: Text(
                    '${vm.selected.length} selected',
                    style: b.font(size: 14, weight: FontWeight.w600),
                  ),
                ),
                ActionButton(
                  label: 'Reject',
                  kind: ActionKind.no,
                  large: true,
                  onTap: () => reject(vm.selected.toList()),
                ),
                ActionButton(
                  label: 'Approve all',
                  kind: ActionKind.ok,
                  large: true,
                  onTap: () => vm.approveFromList(vm.selected.toList()),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
