// approval_detail_screen.dart
// One document: party, amount, status, info tiles, line items, totals, approval trail,
// and Reject / Approve (or "View only") at the bottom (as the prototype).

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/approvals/model/approval_document_model.dart';
import 'package:erp_app/approvals/model/approval_hub_model.dart';
import 'package:erp_app/approvals/model/decision_input_model.dart';
import 'package:erp_app/approvals/view/widget/decision_input_card.dart';
import 'package:erp_app/approvals/viewmodel/decision_form.dart';
import 'package:erp_app/approvals/view/widget/approval_doc_card.dart';
import 'package:erp_app/approvals/view/widget/approval_history_card.dart';
import 'package:erp_app/approvals/view/widget/approval_status_badge.dart';
import 'package:erp_app/approvals/view/widget/approval_timeline.dart';
import 'package:erp_app/approvals/view/widget/reject_reason_sheet.dart';
import 'package:erp_app/approvals/viewmodel/approval_list_viewmodel.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_loader.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ApprovalDetailScreen extends StatefulWidget {
  const ApprovalDetailScreen({super.key});

  @override
  State<ApprovalDetailScreen> createState() => _ApprovalDetailScreenState();
}

class _ApprovalDetailScreenState extends State<ApprovalDetailScreen> {
  late final String _code;
  late final String _id;
  late final ApprovalListViewModel _vm;

  /// False until the details are asked for, just after the first frame.
  bool _asked = false;

  @override
  void initState() {
    super.initState();
    final args = (Get.arguments as Map?) ?? const {};
    _code = args['code']?.toString() ?? 'PO';
    _id = args['id']?.toString() ?? '';
    _vm = Get.find<ApprovalListViewModel>(tag: _code);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _asked = true);
      _vm.loadDetail(_id);
    });
  }

  /// What the user is typing for the server's `decisionInput`.
  DecisionForm? _form;

  /// A new answer from the server starts the fields again from its values.
  DecisionForm? _formFor(DecisionInputModel? input) {
    if (identical(_form?.input, input)) return _form;
    final old = _form;
    if (old != null) {
      // After this frame, when no field uses the old controllers any more.
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    return _form = input == null || !input.isKnown ? null : DecisionForm(input);
  }

  @override
  void dispose() {
    _form?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = DocTypeModel.of(_code);
    final b = AppBrand.of(context);
    // An indent is raised by a store: it has no supplier and no amount.
    final isIndent = _code == 'IND';
    final party = switch (_code) {
      'SO' => 'Customer',
      'IND' => 'Indenting store',
      _ => 'Supplier',
    };
    // Other types (vouchers, opened from their bill) have no supplier or GST.
    final isTrade = const ['PO', 'SO', 'GRN', 'RC', 'IND'].contains(_code);

    return Obx(() {
      final detail = _vm.detail.value?.request.id == _id
          ? _vm.detail.value
          : null;
      final doc = detail?.request ?? _vm.byId(_id);
      if (doc == null) {
        return Scaffold(
          backgroundColor: b.background,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DetailHeader(title: d.name),
              Expanded(
                child: _vm.isLoadingDetail.value || !_asked
                    ? const AppLoader()
                    : TabBody(
                        onRefresh: () => _vm.loadDetail(_id),
                        children: [
                          Text(
                            'Could not load this document. Pull down to try again.',
                            textAlign: TextAlign.center,
                            style: b.font(size: 13, color: b.textMuted),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        );
      }

      final lines = detail != null ? detail.lines : doc.lines;
      final input = detail?.decisionInput;
      final onWeb = doc.decideOnWeb || (input != null && !input.isKnown);
      final hasActions = detail != null
          ? (detail.canApprove || detail.canReject) && doc.isPending && !onWeb
          : doc.isPending && _vm.canApprove && !onWeb;
      final canApprove = detail != null ? detail.canApprove : _vm.canApprove;
      final canReject = detail != null ? detail.canReject : _vm.canApprove;
      final viewOnly = doc.isPending && !hasActions;
      final form = hasActions && canApprove ? _formFor(input) : null;
      // A ledger is a record: it has no supplier and no amount.
      final isLedger = doc.entityType == 'Ledger';
      String money(double v) => d.hasRate ? AmountFormat.inr(v) : '—';

      Future<void> reject() async {
        final reason = await showRejectReasonSheet(context, count: 1);
        if (reason != null) await _vm.reject([doc.id], reason);
      }

      Future<void> approve() async {
        // Without the details it is not known what the server will ask for.
        if (detail == null && ApprovalTypeModel.mayNeedInput(doc.entityType)) {
          AppToast.show(
            _vm.isLoadingDetail.value
                ? 'Still loading the details'
                : 'Pull down to load the details first',
            kind: ToastKind.bad,
          );
          return;
        }
        if (form == null) return _vm.approve([doc.id]);
        final built = form.build();
        if (built.problem.isNotEmpty) {
          AppToast.show(built.problem, kind: ToastKind.bad);
          return;
        }
        await _vm.approve([doc.id], extra: built.extra);
      }

      return Scaffold(
        backgroundColor: b.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DetailHeader(
              title: doc.no,
              subtitle: doc.entityLabel.isNotEmpty ? doc.entityLabel : d.name,
              action: SquareIconButton(
                icon: AppIcons.download,
                onTap: () => _vm.printDoc(doc.id, doc.no),
                tooltip: 'Download PDF',
              ),
            ),
            Expanded(
              child: TabBody(
                onRefresh: () => _vm.loadDetail(_id),
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                isLedger || !isTrade ? doc.entityLabel : party,
                                style: b.font(size: 13, color: b.textMuted),
                              ),
                            ),
                            ApprovalStatusBadge(doc.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isLedger && doc.party.isEmpty ? doc.no : doc.party,
                          style: b.font(size: 16, weight: FontWeight.w700),
                        ),
                        if (!isLedger &&
                            !isIndent &&
                            doc.entityType != 'VendorApplication') ...[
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
                        ],
                        const SizedBox(height: 6),
                        Text(
                          lines.isNotEmpty
                              ? '${isIndent || !isTrade ? '' : 'Incl. GST · '}${lines.length} item${lines.length == 1 ? '' : 's'}'
                              : (doc.stepLabel.isNotEmpty
                                    ? doc.stepLabel
                                    : d.name),
                          style: b.font(size: 12, color: b.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (detail != null && detail.headerFacts.isNotEmpty)
                    TwoColumnGrid(
                      children: [
                        for (final f in detail.headerFacts)
                          _Info(k: f.label, v: f.value),
                      ],
                    )
                  else
                    TwoColumnGrid(
                      children: [
                        _Info(
                          k: 'Raised by',
                          v: doc.raisedBy.isEmpty ? '—' : doc.raisedBy,
                        ),
                        _Info(k: 'Date', v: ApprovalDocCard.dateText(doc.date)),
                        _Info(k: 'Company', v: PrefConfig.companyName),
                        _Info(
                          k: 'Your right',
                          v: hasActions ? 'Approve' : 'View only',
                        ),
                      ],
                    ),
                  if (detail != null && detail.changes.isNotEmpty) ...[
                    const SectionHeader(title: 'Changes'),
                    AppCard(
                      child: Column(
                        children: [
                          for (var i = 0; i < detail.changes.length; i++) ...[
                            if (i > 0) Divider(height: 16, color: b.border),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    detail.changes[i].label,
                                    style: b.font(size: 13, color: b.textMuted),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    '${detail.changes[i].from} → ${detail.changes[i].to}',
                                    textAlign: TextAlign.right,
                                    style: b.font(
                                      size: 13,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (_vm.isLoadingDetail.value && detail == null) ...[
                    const SizedBox(height: 18),
                    Center(child: CircularProgressIndicator(color: b.brand)),
                  ],
                  if (lines.isNotEmpty) ...[
                    const SectionHeader(title: 'Line items'),
                    for (final l in lines) ...[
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
                                  // A voucher line has no quantity.
                                  if (l.qty != 0 || l.rate != 0) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      d.hasRate
                                          ? '${_qty(l.qty)} ${l.unit} × ${AmountFormat.inr(l.rate)}'
                                          : '${_qty(l.qty)} ${l.unit}',
                                      style: b.font(
                                        size: 12,
                                        color: b.textMuted,
                                      ),
                                    ),
                                  ],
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
                  ],
                  if (detail != null && detail.totalFacts.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    AppCard(
                      child: Column(
                        children: [
                          for (
                            var i = 0;
                            i < detail.totalFacts.length;
                            i++
                          ) ...[
                            if (i > 0) const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  detail.totalFacts[i].label,
                                  style: b.font(
                                    size: detail.totalFacts[i].strong ? 14 : 13,
                                    weight: detail.totalFacts[i].strong
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                    color: detail.totalFacts[i].strong
                                        ? b.text
                                        : b.textMuted,
                                  ),
                                ),
                                Text(
                                  detail.totalFacts[i].value,
                                  style: b.font(
                                    size: detail.totalFacts[i].strong ? 15 : 13,
                                    weight: detail.totalFacts[i].strong
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    // An indent carries quantities only: no money to total.
                  ] else if (lines.isNotEmpty &&
                      DocTypeModel.of(doc.code).hasRate) ...[
                    const SizedBox(height: 2),
                    TotalsCard(
                      subTotal: money(doc.subTotal),
                      gst: money(doc.gst),
                      grandTotal: money(doc.grandTotal),
                    ),
                  ],
                  if (form != null) DecisionInputSection(form: form),
                  const SectionHeader(title: 'Approval trail'),
                  ApprovalTimeline(
                    steps: detail != null && detail.trail.isNotEmpty
                        ? _apiTrail(detail.trail)
                        : _trail(doc, canApprove),
                  ),
                  if (detail != null &&
                      ApprovalHistoryCard.hasStory(detail.history)) ...[
                    const SizedBox(height: 12),
                    ApprovalHistoryCard(history: detail.history),
                  ],
                ],
              ),
            ),
            if (hasActions)
              BottomActionBar(
                children: [
                  if (canReject)
                    Expanded(
                      child: ActionButton(
                        label: 'Reject',
                        kind: ActionKind.no,
                        large: true,
                        onTap: reject,
                      ),
                    ),
                  if (canApprove)
                    Expanded(
                      child: ActionButton(
                        label: 'Approve',
                        kind: ActionKind.ok,
                        large: true,
                        onTap: approve,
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
                        onWeb
                            ? 'Decide this one on the web'
                            : (detail != null && detail.reasonIfNot.isNotEmpty)
                            ? detail.reasonIfNot
                            : 'View only · no Approve right for ${d.code}',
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

  static List<TimelineStep> _apiTrail(List<ApprovalTrailStepModel> trail) {
    return [
      for (final t in trail)
        TimelineStep(
          title: t.name.isNotEmpty ? t.name : 'Step ${t.stepNo}',
          sub: [
            if (t.status.isNotEmpty) t.status,
            if (t.by.isNotEmpty) 'by ${t.by}',
            if (t.waitingOn.isNotEmpty && t.by.isEmpty)
              'waiting on ${t.waitingOn}',
            if (t.on != null) ApprovalDocCard.dateText(t.on!),
            if (t.note.isNotEmpty) 'Remark: ${t.note}',
          ].join(' · '),
          color: switch (t.status) {
            'Approved' => const Color(0xFF5CB88E),
            'Rejected' => const Color(0xFFEE8F8F),
            'Pending' => const Color(0xFFF2B96E),
            _ => const Color(0xFF9CA3AF),
          },
        ),
    ];
  }

  static List<TimelineStep> _trail(
    ApprovalDocumentModel doc,
    bool canApprove,
  ) => [
    TimelineStep(
      title: 'Created by ${doc.raisedBy.isEmpty ? 'user' : doc.raisedBy}',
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
            '${doc.status == ApprovalStatus.approved ? 'Approved' : 'Rejected'}${doc.actedBy.isNotEmpty ? ' by ${doc.actedBy}' : ''}',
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
