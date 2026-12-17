// report_view_screen.dart
// Report view (as the prototype): back · title + company · export, date bar,
// one card per section with rows and a total line.

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/report_view/model/report_view_model.dart';
import 'package:erp_app/report_view/viewmodel/report_view_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReportViewScreen extends StatelessWidget {
  const ReportViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = (Get.arguments as Map?) ?? const {};
    final id = args['id']?.toString() ?? '';
    final vm = Get.put(
      ReportViewViewModel(id: id, title: args['title']?.toString() ?? 'Report'),
      tag: id,
    );
    final b = AppBrand.of(context);

    return Scaffold(
      backgroundColor: b.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailHeader(
            title: vm.title,
            subtitle: PrefConfig.companyName,
            action: SquareIconButton(
              icon: AppIcons.download,
              onTap: vm.exportPdf,
              tooltip: 'Export PDF',
            ),
            bottom: Obx(
              () => PeriodBar(
                text: vm.periodText,
                onPrevious: vm.previousPeriod,
                onNext: vm.nextPeriod,
                onPick: vm.pickPeriod,
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (vm.isLoading.value) {
                return Center(child: CircularProgressIndicator(color: b.brand));
              }
              return TabBody(
                onRefresh: vm.load,
                children: [
                  for (final s in vm.sections) ...[
                    ReportSectionCard(section: s),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// One section card: title, rows (label, sub, amount), optional total.
class ReportSectionCard extends StatelessWidget {
  final ReportSectionModel section;

  const ReportSectionCard({super.key, required this.section});

  static Color toneColor(AppBrand b, AmountTone t) => switch (t) {
    AmountTone.cr => AppColors.amountCr,
    AmountTone.dr => AppColors.amountDr,
    AmountTone.plain => b.text,
  };

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(section.title, style: b.font(size: 16, weight: FontWeight.w700)),
          const SizedBox(height: 6),
          for (final r in section.rows)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.track)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: b.font(size: 13, color: b.text),
                        ),
                        if (r.sub.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            r.sub,
                            style: b.font(size: 12, color: b.textMuted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    AmountFormat.inr(r.amount),
                    style: b.font(
                      size: 14,
                      weight: FontWeight.w700,
                      color: toneColor(b, r.tone),
                    ),
                  ),
                ],
              ),
            ),
          if (section.hasTotal)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      section.totalLabel,
                      style: b.font(size: 14, weight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    AmountFormat.inr(section.totalAmount),
                    style: b.font(
                      size: 16,
                      weight: FontWeight.w700,
                      color: toneColor(b, section.totalTone),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
