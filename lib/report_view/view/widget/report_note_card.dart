// report_note_card.dart
// One short message about a report's figures.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/report_view/model/report_note.dart';
import 'package:flutter/material.dart';

class ReportNoteCard extends StatelessWidget {
  final ReportNote note;

  const ReportNoteCard({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final color = note.warning ? b.noteText : b.textMuted;
    return AppCard(
      color: note.warning ? b.noteBg : null,
      borderColor: note.warning ? b.noteBorder : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIcon(
            note.warning ? AppIcons.alert : AppIcons.info,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(note.text, style: b.font(size: 13, color: color)),
          ),
        ],
      ),
    );
  }
}
