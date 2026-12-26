// approval_history_card.dart
// The approval history, drawn as the web does: rounds, one icon per event, the
// date and time on the right, who did it, and any reason in its own box.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/approvals/model/approval_document_model.dart';
import 'package:erp_app/approvals/view/widget/approval_doc_card.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:flutter/material.dart';

enum _Kind { sent, resent, approved, rejected, withdrawn, waiting, other }

class ApprovalHistoryCard extends StatelessWidget {
  final List<ApprovalHistoryModel> history;

  const ApprovalHistoryCard({super.key, required this.history});

  /// As the web: nothing to tell for a document sent once and still waiting.
  static bool hasStory(List<ApprovalHistoryModel> history) => history.any((h) {
    final kind = _kind(h.action);
    return h.round > 1 || (kind != _Kind.sent && kind != _Kind.waiting);
  });

  static const _green = Color(0xFF2E9E6B);
  static const _red = Color(0xFFD9534F);
  static const _orange = Color(0xFFD9822B);
  static const _grey = Color(0xFF6B7280);

  static _Kind _kind(String action) {
    final a = action.toLowerCase();
    if (a.contains('resent') || a.contains('again')) return _Kind.resent;
    if (a.contains('raised') || a.contains('sent') || a.contains('submit')) {
      return _Kind.sent;
    }
    if (a.contains('reject')) return _Kind.rejected;
    if (a.contains('approv')) return _Kind.approved;
    if (a.contains('withdr')) return _Kind.withdrawn;
    if (a.contains('wait') || a.contains('pending')) return _Kind.waiting;
    return _Kind.other;
  }

  static String _capital(String s) =>
      s.isEmpty ? 'Update' : s[0].toUpperCase() + s.substring(1);

  /// How a round ended, or where it stands.
  static (String, Color) _state(ApprovalHistoryModel last) =>
      switch (_kind(last.action)) {
        _Kind.approved => ('Approved', _green),
        _Kind.rejected => ('Rejected', _red),
        _Kind.withdrawn => ('Withdrawn', _grey),
        _Kind.waiting || _Kind.sent || _Kind.resent => ('Waiting', _orange),
        _Kind.other => (_capital(last.action), _grey),
      };

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final rounds = <int, List<ApprovalHistoryModel>>{};
    for (final h in history) {
      rounds.putIfAbsent(h.round, () => []).add(h);
    }
    final now = _state(history.last);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(Icons.history_rounded, size: 18, color: b.textMuted),
              Text(
                'Approval history',
                style: b.font(size: 14, weight: FontWeight.w700),
              ),
              _chip(
                b,
                rounds.length == 1
                    ? 'Sent once'
                    : 'Sent ${rounds.length} times',
                b.textMuted,
              ),
              _chip(b, 'Now: ${now.$1}', now.$2),
            ],
          ),
          for (final round in rounds.entries) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  'ROUND ${round.key}',
                  style: b.font(
                    size: 11,
                    weight: FontWeight.w700,
                    color: b.textMuted,
                  ),
                ),
                const SizedBox(width: 8),
                _chip(
                  b,
                  _state(round.value.last).$1,
                  _state(round.value.last).$2,
                ),
                const SizedBox(width: 8),
                Expanded(child: Divider(color: b.border, height: 1)),
              ],
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < round.value.length; i++)
              _entry(b, round.value[i], i == round.value.length - 1),
          ],
        ],
      ),
    );
  }

  Widget _chip(AppBrand b, String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: 0.35)),
    ),
    child: Text(
      text,
      style: b.font(size: 11, weight: FontWeight.w600, color: color),
    ),
  );

  Widget _entry(AppBrand b, ApprovalHistoryModel h, bool last) {
    final kind = _kind(h.action);
    final (icon, color) = switch (kind) {
      _Kind.sent => (Icons.send_outlined, b.brand),
      _Kind.resent => (Icons.refresh_rounded, b.brand),
      _Kind.approved => (Icons.check_rounded, _green),
      _Kind.rejected => (Icons.close_rounded, _red),
      _Kind.withdrawn => (Icons.undo_rounded, _grey),
      _Kind.waiting => (Icons.schedule_rounded, _orange),
      _Kind.other => (Icons.circle_outlined, _grey),
    };
    final waiting = kind == _Kind.waiting;
    final title = switch (kind) {
      _Kind.sent => 'Created & sent for approval',
      _Kind.resent => 'Edited & sent again',
      _Kind.waiting => 'Waiting on ${h.by}',
      _ => _capital(h.action),
    };
    final step = h.step.isEmpty
        ? ''
        : (int.tryParse(h.step) == null ? h.step : 'Step ${h.step}');
    final on = h.on;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.10),
                  border: Border.all(color: color.withValues(alpha: 0.45)),
                ),
                child: Icon(icon, size: 15, color: color),
              ),
              if (!last) Expanded(child: Container(width: 2, color: b.border)),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: b.font(
                            size: 13,
                            weight: FontWeight.w700,
                            color:
                                kind == _Kind.approved ||
                                    kind == _Kind.rejected ||
                                    waiting
                                ? color
                                : b.text,
                          ),
                        ),
                      ),
                      if (on != null) ...[
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              ApprovalDocCard.dateText(on),
                              style: b.font(size: 11, weight: FontWeight.w600),
                            ),
                            Text(
                              '${on.hour.toString().padLeft(2, '0')}:'
                              '${on.minute.toString().padLeft(2, '0')}',
                              style: b.font(size: 11, color: b.textMuted),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                  if ((!waiting && h.by.isNotEmpty) || step.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (!waiting && h.by.isNotEmpty) ...[
                          _chip(b, _initials(h.by), b.textMuted),
                          Text(h.by, style: b.font(size: 12)),
                        ],
                        if (step.isNotEmpty) _chip(b, step, b.textMuted),
                        // As the web: the place is named when it was not there.
                        if (h.via.isNotEmpty && h.via != 'Web')
                          Text(
                            'via ${h.via}',
                            style: b.font(size: 11, color: b.textMuted),
                          ),
                      ],
                    ),
                  ],
                  if (h.note.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _reason(b, h.note),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reason(AppBrand b, String note) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
    decoration: BoxDecoration(
      color: b.fieldFill,
      border: Border(left: BorderSide(color: b.textMuted, width: 3)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'REASON',
          style: b.font(size: 10, weight: FontWeight.w700, color: b.textMuted),
        ),
        const SizedBox(height: 2),
        Text(note, style: b.font(size: 12)),
      ],
    ),
  );

  static String _initials(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .take(2)
      .map((w) => w.isEmpty ? '' : w[0].toUpperCase())
      .join();
}
