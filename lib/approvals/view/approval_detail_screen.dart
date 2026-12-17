// approval_detail_screen.dart
// One document: party, amount, status, info tiles, line items, totals, approval trail,
// and Reject / Approve (or "View only") at the bottom (as the prototype).

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/approvals/model/approval_document_model.dart';
import 'package:erp_app/approvals/view/widget/approval_doc_card.dart';
import 'package:erp_app/approvals/view/widget/approval_status_badge.dart';
import 'package:erp_app/approvals/view/widget/approval_timeline.dart';
import 'package:erp_app/approvals/view/widget/reject_reason_sheet.dart';
import 'package:erp_app/approvals/viewmodel/approval_list_viewmodel.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ApprovalDetailScreen extends StatelessWidget {
  const ApprovalDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = (Get.arguments as Map?) ?? const {};
    final code = args['code']?.toString() ?? 'PO';
    final id = args['id']?.toString() ?? '';
    final vm = Get.find<ApprovalListViewModel>(tag: code);
    final d = DocTypeModel.of(code);
    final b = AppBrand.of(context);
    final party = code == 'SO' ? 'Customer' : 'Supplier';

    return Obx(() {
      final doc = vm.byId(id);
      if (doc == null) return Scaffold(backgroundColor: b.background);
      final canAct = doc.isPending && vm.canApprove;
      final viewOnly = doc.isPending && !vm.canApprove;
      String money(double v) => d.hasRate ? AmountFormat.inr(v) : '—';

      Future<void> reject() async {
        final reason = await showRejectReasonSheet(context, count: 1);
        if (reason != null) await vm.reject([doc.id], reason);
      }

      return Scaffold(
        backgroundColor: b.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DetailHeader(
              title: doc.no,
              subtitle: d.name,
              action: SquareIconButton(
                icon: AppIcons.download,
                onTap: () => AppToast.show('PDF opens here'),
                tooltip: 'Download PDF',
              ),
            ),
            Expanded(
              child: TabBody(
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                party,
                                style: b.font(size: 13, color: b.textMuted),
                              ),
                            ),
                            ApprovalStatusBadge(doc.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          doc.party,
                          style: b.font(size: 16, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            money(doc.grandTotal),
                            maxLines: 1,
                            style: b.font(
                              size: 26,
                              weight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Incl. GST · ${ApprovalDocCard.itemsText(doc)}',
                          style: b.font(size: 12, color: b.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TwoColumnGrid(
                    children: [
                      _Info(k: 'Raised by', v: doc.raisedBy),
                      _Info(k: 'Date', v: ApprovalDocCard.dateText(doc.date)),
                      _Info(k: 'Company', v: PrefConfig.companyName),
                      _Info(
                        k: 'Your right',
                        v: vm.canApprove ? 'Approve' : 'View only',
                      ),
                    ],
                  ),
                  const SectionHeader(title: 'Line items'),
                  for (final l in doc.lines) ...[
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.name,
                                  style: b.font(
                                    size: 14,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  d.hasRate
                                      ? '${_qty(l.qty)} ${l.unit} × ${AmountFormat.inr(l.rate)}'
                                      : '${_qty(l.qty)} ${l.unit}',
                                  style: b.font(size: 12, color: b.textMuted),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            d.hasRate
                                ? AmountFormat.inr(l.amount)
                                : '${_qty(l.qty)} ${l.unit}',
                            style: b.font(size: 14, weight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 2),
                  TotalsCard(
                    subTotal: money(doc.subTotal),
                    gst: money(doc.gst),
                    grandTotal: money(doc.grandTotal),
                  ),
                  const SectionHeader(title: 'Approval trail'),
                  ApprovalTimeline(steps: _trail(doc, vm.canApprove)),
                ],
              ),
            ),
            if (canAct)
              BottomActionBar(
                children: [
                  Expanded(
                    child: ActionButton(
                      label: 'Reject',
                      kind: ActionKind.no,
                      large: true,
                      onTap: reject,
                    ),
                  ),
                  Expanded(
                    child: ActionButton(
                      label: 'Approve',
                      kind: ActionKind.ok,
                      large: true,
                      onTap: () => vm.approve([doc.id]),
                    ),
                  ),
                ],
              ),
            if (viewOnly)
              BottomActionBar(
                children: [
                  Expanded(
                    child: Center(
                      child: StatusBadge(
                        'View only · no Approve right for ${d.code}',
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      );
    });
  }

  static String _qty(double q) =>
      q == q.roundToDouble() ? q.toInt().toString() : q.toString();

  static List<TimelineStep> _trail(
    ApprovalDocumentModel doc,
    bool canApprove,
  ) => [
    TimelineStep(
      title: 'Created by ${doc.raisedBy}',
      sub:
          '${ApprovalDocCard.dateText(doc.date)} · ${ApprovalDocCard.ageText(doc.date)}',
      color: const Color(0xFF5CB88E),
    ),
    if (doc.isPending)
      TimelineStep(
        title: canApprove ? 'Pending with you' : 'Pending with approver',
        sub: canApprove
            ? 'Your action is required'
            : 'You have view-only access',
        color: const Color(0xFFF2B96E),
      )
    else
      TimelineStep(
        title:
            '${doc.status == ApprovalStatus.approved ? 'Approved' : 'Rejected'} by ${doc.actedBy}',
        sub: doc.remark.isNotEmpty
            ? 'Remark: ${doc.remark}'
            : ApprovalDocCard.dateText(DateTime.now()),
        color: doc.status == ApprovalStatus.approved
            ? const Color(0xFF6CC7B8)
            : const Color(0xFFEE8F8F),
      ),
  ];
}

class _Info extends StatelessWidget {
  final String k;
  final String v;

  const _Info({required this.k, required this.v});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: b.font(size: 12, color: b.textMuted)),
          const SizedBox(height: 4),
          Text(
            v,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: b.font(size: 14, weight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
