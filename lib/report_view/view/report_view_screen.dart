// report_view_screen.dart
// Dynamic report viewer (`reports/run`): presets, filters, KPIs, charts, table, totals, tap-through.

import 'package:erp_app/CONSTANT/app_features.dart';
import 'package:intl/intl.dart';
import 'package:text_scroll/text_scroll.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_text_field.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/form_widgets.dart';
import 'package:erp_app/common/widget/pagination_bar.dart';
import 'package:erp_app/entry/model/entry_form_field_model.dart';
import 'package:erp_app/report_view/model/report_view_model.dart';
import 'package:erp_app/report_view/viewmodel/report_view_viewmodel.dart';
import 'package:erp_app/reports/model/report_group_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReportViewScreen extends StatelessWidget {
  const ReportViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = (Get.arguments as Map?) ?? const {};
    final id = args['id']?.toString() ?? '';
    final initialFilters = args['initialFilters'] is Map
        ? Map<String, dynamic>.from(args['initialFilters'] as Map)
        : null;
    final tag = '$id-${initialFilters?.toString() ?? 'root'}';
    final vm = Get.put(
      ReportViewViewModel(
        id: id,
        title: args['title']?.toString() ?? 'Report',
        companyId: args['companyId']?.toString() ?? '',
        fiscalYearId: args['fiscalYearId']?.toString() ?? '',
        reportMeta: args['report'] is ReportItemModel
            ? args['report'] as ReportItemModel
            : null,
        initialFilters: initialFilters,
      ),
      tag: tag,
    );
    final b = AppBrand.of(context);

    return Scaffold(
      backgroundColor: b.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () => DetailHeader(
              title: vm.title.value,
              subtitle: vm.response.value?.scope.isNotEmpty == true
                  ? vm.response.value!.scope
                  : PrefConfig.companyName,
              action: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (vm.filterFields.isNotEmpty) ...[
                    Badge(
                      isLabelVisible: vm.appliedFilters.isNotEmpty,
                      label: Text('${vm.appliedFilters.length}'),
                      backgroundColor: b.brand,
                      textColor: b.onBrand,
                      child: SquareIconButton(
                        icon: AppIcons.sliders,
                        onTap: () => _showFilterSheet(context, vm),
                        tooltip: 'Filters',
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (kPdfReady)
                    SquareIconButton(
                      icon: AppIcons.download,
                      onTap: vm.exportPdf,
                      tooltip: 'Export PDF',
                    ),
                ],
              ),
              // A report with no date filter ignores any dates, so it gets no
              // date bar.
              bottom: vm.reportMeta.value == null || vm.supportsPeriod
                  ? PeriodBar(
                      text: vm.periodText,
                      onPrevious: vm.previousPeriod,
                      onNext: vm.nextPeriod,
                      onPick: () => vm.pickPeriod(context),
                    )
                  : null,
            ),
          ),
          Obx(() {
            final applied = vm.appliedFilters;
            if (applied.isEmpty) return const SizedBox.shrink();
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 0),
              child: Row(
                children: [
                  for (final f in applied) ...[
                    _AppliedFilterChip(
                      label: f.text,
                      onRemove: f.removable
                          ? () => vm.removeFilter(f.key)
                          : null,
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            );
          }),
          Expanded(
            child: Obx(() {
              final res = vm.response.value;
              if (vm.isLoading.value && res == null) {
                return Center(child: CircularProgressIndicator(color: b.brand));
              }
              if (vm.errorMessage.value.isNotEmpty && res == null) {
                final pick = vm.needsFilters.value ? vm.missingRecord : null;
                // The report cannot run without it: ask at once. If the list
                // is closed without a choice, the button below opens it again.
                if (pick != null && !vm.askedForRecord) {
                  vm.askedForRecord = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (context.mounted) _pickRecord(context, vm, pick);
                  });
                }
                return Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: AppCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            pick == null
                                ? vm.errorMessage.value
                                : 'Choose a ${pick.label.toLowerCase()} to see '
                                      'this report.',
                            textAlign: TextAlign.center,
                            style: b.font(size: 14, weight: FontWeight.w600),
                          ),
                          const SizedBox(height: 12),
                          ActionButton(
                            label: pick != null
                                ? 'Choose ${pick.label.toLowerCase()}'
                                : vm.needsFilters.value
                                ? 'Choose filters'
                                : 'Retry',
                            kind: ActionKind.soft,
                            onTap: pick != null
                                ? () => _pickRecord(context, vm, pick)
                                : vm.needsFilters.value
                                ? () => _showFilterSheet(context, vm)
                                : vm.load,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }
              if (res == null) return const SizedBox.shrink();

              return TabBody(
                onRefresh: vm.load,
                children: [
                  if (vm.presets.isNotEmpty) ...[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final p in vm.presets) ...[
                            _PresetChip(
                              label: p.label,
                              selected: vm.selectedPresetKey.value == p.key,
                              onTap: () => vm.applyPreset(p),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  // The cash and bank books list every account here, after
                  // the dates the date bar already shows.
                  if (res.subtitle.isNotEmpty &&
                      vm.id != 'cash_bank_position') ...[
                    Text(
                      res.subtitle,
                      style: b.font(size: 12, color: b.textMuted),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (res.kpis.isNotEmpty) ...[
                    TwoColumnGrid(
                      children: [
                        for (var i = 0; i < res.kpis.length; i++)
                          _ReportKpiCard(k: res.kpis[i], index: i),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  for (final chart in res.charts) ...[
                    _ReportChartCard(chart: chart),
                    const SizedBox(height: 12),
                  ],
                  if (res.message.isNotEmpty && res.rows.isEmpty)
                    AppCard(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        res.message,
                        textAlign: TextAlign.center,
                        style: b.font(size: 13, color: b.textMuted),
                      ),
                    )
                  else if (res.columns.isNotEmpty && res.rows.isNotEmpty)
                    _PagedReportTable(
                      columns: res.columns,
                      rows: res.rows,
                      totals: res.totals,
                      onOpenRow: vm.openRow,
                    ),
                  if (res.notes.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final n in res.notes) ...[
                            Text(
                              n,
                              style: b.font(size: 12, color: b.textMuted),
                            ),
                            const SizedBox(height: 4),
                          ],
                        ],
                      ),
                    ),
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

String _formatCell(dynamic raw, String type) {
  if (raw == null) return '—';
  final str = raw.toString().trim();
  if (str.isEmpty) return '—';
  switch (type) {
    case 'money':
      final n = double.tryParse(str);
      return n != null ? AmountFormat.inrPaise(n) : str;
    case 'date':
      final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(str);
      if (m == null) return str;
      return AmountFormat.date('${m.group(3)}-${m.group(2)}-${m.group(1)}');
    case 'percent':
      return str.endsWith('%') ? str : '$str%';
    default:
      return str;
  }
}

class _PresetChip extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_PresetChip> createState() => _PresetChipState();
}

class _PresetChipState extends State<_PresetChip> {
  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(_PresetChip old) {
    super.didUpdateWidget(old);
    if (!old.selected) _reveal();
  }

  /// Brings the selected tab fully into its row. Only the row scrolls, so the
  /// page below stays where it is.
  void _reveal() {
    if (!widget.selected) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final box = mounted ? context.findRenderObject() : null;
      if (box == null) return;
      Scrollable.maybeOf(context)?.position.ensureVisible(box, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: widget.selected ? b.brand : b.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: widget.selected ? b.brand : b.border),
        ),
        child: Text(
          widget.label,
          style: b.font(
            size: 12,
            weight: FontWeight.w600,
            color: widget.selected ? b.onBrand : b.text,
          ),
        ),
      ),
    );
  }
}

/// A filter in use, with a cross to take it off.
class _AppliedFilterChip extends StatelessWidget {
  final String label;
  final VoidCallback? onRemove;

  const _AppliedFilterChip({required this.label, this.onRemove});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return GestureDetector(
      onTap: onRemove,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: b.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: b.brand),
        ),
        child: Row(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.6,
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: b.font(size: 12, weight: FontWeight.w600),
              ),
            ),
            if (onRemove != null) ...[
              const SizedBox(width: 6),
              Icon(Icons.close, size: 14, color: b.brand),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReportKpiCard extends StatelessWidget {
  final ReportFigureModel k;
  final int index;

  const _ReportKpiCard({required this.k, required this.index});

  static const _accents = [
    AppColors.kpiGreen,
    AppColors.kpiOrange,
    AppColors.kpiBlue,
    AppColors.kpiRed,
  ];

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final val = k.type == 'money'
        ? (double.tryParse(k.value) != null
              ? AmountFormat.short(double.parse(k.value))
              : k.value)
        : k.value;
    final text = [val, k.suffix].where((s) => s.isNotEmpty).join(' ');
    final color = switch (k.tone) {
      AmountTone.cr => b.amountCr,
      AmountTone.dr => b.amountDr,
      AmountTone.plain => b.text,
    };

    return KpiCard(
      accent: _accents[index % _accents.length],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KpiLabel(k.label, maxLines: 2),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              text.isEmpty ? '—' : text,
              maxLines: 1,
              style: b.font(
                size: 18,
                weight: FontWeight.w700,
                color: color,
                letterSpacing: -0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportChartCard extends StatelessWidget {
  final ReportChartModel chart;

  const _ReportChartCard({required this.chart});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    if (chart.points.isEmpty) return const SizedBox.shrink();

    final maxVal = chart.points.fold<double>(0.01, (m, p) {
      var top = m;
      for (final v in p.values) {
        top = math.max(top, (v ?? 0).abs());
      }
      return top;
    });
    // Charts such as "Money in and out" carry one value per series.
    final grouped = chart.series.length > 1;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(chart.title, style: b.font(size: 15, weight: FontWeight.w700)),
          if (grouped) ...[const SizedBox(height: 8), _key(b)],
          const SizedBox(height: 12),
          if (chart.type == 'hbar' || chart.type == 'doughnut')
            for (var i = 0; i < chart.points.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              Builder(
                builder: (_) {
                  final p = chart.points[i];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!grouped)
                        ..._hbar(
                          b,
                          p.label,
                          p.values.isNotEmpty ? (p.values.first ?? 0) : 0.0,
                          maxVal,
                          AppColors.split[i % AppColors.split.length],
                        )
                      else ...[
                        Text(p.label, style: b.font(size: 12)),
                        for (var s = 0; s < chart.series.length; s++)
                          if (s < p.values.length && p.values[s] != null) ...[
                            const SizedBox(height: 4),
                            ..._hbar(
                              b,
                              chart.series[s],
                              p.values[s]!,
                              maxVal,
                              _seriesColor(b, s),
                            ),
                          ],
                      ],
                    ],
                  );
                },
              ),
            ]
          else
            SizedBox(
              height: 130,
              child: LayoutBuilder(
                builder: (_, area) {
                  // Bars share the width; too many to read side by side, they scroll.
                  final count = chart.points.length;
                  final fits = (area.maxWidth - 6 * (count - 1)) / count >= 18;
                  final row = Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < count; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        if (fits)
                          Expanded(child: _bar(b, i, maxVal))
                        else
                          SizedBox(width: 52, child: _bar(b, i, maxVal)),
                      ],
                    ],
                  );
                  return fits
                      ? row
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: row,
                        );
                },
              ),
            ),
        ],
      ),
    );
  }

  static Color _seriesColor(AppBrand b, int s) =>
      s == 0 ? b.brand : AppColors.split[(s + 1) % AppColors.split.length];

  /// Which colour is which series.
  Widget _key(AppBrand b) => Wrap(
    spacing: 14,
    runSpacing: 4,
    children: [
      for (var s = 0; s < chart.series.length; s++)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: _seriesColor(b, s),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            Text(chart.series[s], style: b.font(size: 12, color: b.textMuted)),
          ],
        ),
    ],
  );

  List<Widget> _hbar(
    AppBrand b,
    String label,
    double v,
    double maxVal,
    Color color,
  ) => [
    Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: b.font(size: 12),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          AmountFormat.short(v),
          style: b.font(size: 12, weight: FontWeight.w600),
        ),
      ],
    ),
    const SizedBox(height: 4),
    ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: (v.abs() / maxVal).clamp(0.0, 1.0),
        minHeight: 7,
        backgroundColor: b.track,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    ),
  ];

  Widget _bar(AppBrand b, int i, double maxVal) => Builder(
    builder: (_) {
      final p = chart.points[i];
      final count = math.max(1, chart.series.length);
      return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (_, box) {
                Widget column(int s) {
                  final v = s < p.values.length ? p.values[s] : null;
                  final frac = v == null
                      ? 0.04
                      : (v.abs() / maxVal).clamp(0.04, 1.0);
                  return Container(
                    width: math.min(20 / count, box.maxWidth / count),
                    height: box.maxHeight * frac,
                    decoration: BoxDecoration(
                      color: v == null ? b.chartEmpty : _seriesColor(b, s),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                        bottom: Radius.circular(2),
                      ),
                    ),
                  );
                }

                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [for (var s = 0; s < count; s++) column(s)],
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(p.label, style: b.font(size: 10, color: b.textMuted)),
          ),
        ],
      );
    },
  );
}

/// The table with its page bar, the same bar as the bill lists. Only the rows are
/// split into pages; the totals are the server's figures for the whole report.
class _PagedReportTable extends StatefulWidget {
  final List<ReportColumnModel> columns;
  final List<Map<String, dynamic>> rows;
  final Map<String, dynamic>? totals;
  final void Function(Map<String, dynamic> row) onOpenRow;

  const _PagedReportTable({
    required this.columns,
    required this.rows,
    this.totals,
    required this.onOpenRow,
  });

  @override
  State<_PagedReportTable> createState() => _PagedReportTableState();
}

class _PagedReportTableState extends State<_PagedReportTable> {
  int _page = 1;
  int _size = 10;

  @override
  void didUpdateWidget(_PagedReportTable old) {
    super.didUpdateWidget(old);
    // A new period or filter brings new rows: start again at the first page.
    if (!identical(old.rows, widget.rows)) _page = 1;
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.rows;
    final pages = math.max(1, (rows.length / _size).ceil());
    final page = math.min(_page, pages);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ReportTableCard(
          columns: widget.columns,
          rows: rows.skip((page - 1) * _size).take(_size).toList(),
          allRows: rows,
          totals: widget.totals,
          onOpenRow: widget.onOpenRow,
        ),
        if (rows.length > 10) ...[
          const SizedBox(height: 8),
          // The page is inside the screen already, so no system bar padding.
          MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: PaginationBar(
              currentPage: page,
              totalPages: pages,
              pageSize: _size,
              totalRecords: rows.length,
              onPageChanged: (p) => setState(() => _page = p),
              onPageSizeChanged: (n) => setState(() {
                _size = n;
                _page = 1;
              }),
            ),
          ),
        ],
      ],
    );
  }
}

class _ReportTableCard extends StatelessWidget {
  final List<ReportColumnModel> columns;
  final List<Map<String, dynamic>> rows;
  final Map<String, dynamic>? totals;
  final void Function(Map<String, dynamic> row) onOpenRow;

  /// Every page's rows, so the columns keep one width while paging.
  final List<Map<String, dynamic>> allRows;

  const _ReportTableCard({
    required this.columns,
    required this.rows,
    required this.allRows,
    this.totals,
    required this.onOpenRow,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final first = columns.first;
    final rest = columns.skip(1).toList();

    // Simple 2-column card layout when only 1–2 columns exist
    if (columns.length <= 2) {
      final second = rest.isNotEmpty ? rest.first : null;
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              InkWell(
                onTap: rows[i]['open'] is Map ? () => onOpenRow(rows[i]) : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: b.track)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _formatCell(rows[i][first.key], first.type),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: b.font(size: 13, weight: FontWeight.w500),
                        ),
                      ),
                      if (second != null) ...[
                        const SizedBox(width: 12),
                        Text(
                          _formatCell(rows[i][second.key], second.type),
                          style: b.font(size: 14, weight: FontWeight.w700),
                        ),
                      ],
                      if (rows[i]['open'] is Map) ...[
                        const SizedBox(width: 6),
                        AppIcon(
                          AppIcons.chevronRight,
                          size: 16,
                          color: b.chevron,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            if (totals != null && second != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        totals![first.key]?.toString() ?? 'Total',
                        style: b.font(size: 14, weight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      _formatCell(totals![second.key], second.type),
                      style: b.font(size: 15, weight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }

    // Each column is as wide as its longest value, so an amount is never cut
    // off or moving. Only long names are held to a limit, and those scroll.
    double widest(ReportColumnModel c, double limit) {
      final scaler = MediaQuery.textScalerOf(context);
      double measure(String text, double size) {
        final painter = TextPainter(
          text: TextSpan(
            text: text,
            style: DefaultTextStyle.of(context).style
                .merge(b.font(size: size, weight: FontWeight.w700)),
          ),
          maxLines: 1,
          textDirection: Directionality.of(context),
          textScaler: scaler,
        )..layout();
        final width = painter.width;
        painter.dispose();
        return width;
      }

      var width = measure(c.label, 12);
      for (final row in [...allRows, ?totals]) {
        if (row[c.key] == null) continue;
        width = math.max(width, measure(_formatCell(row[c.key], c.type), 13));
      }
      return (c.isNumeric ? width : math.min(width, limit)).ceilToDouble() + 1;
    }

    final firstWidth = widest(first, 150);
    final widths = {for (final c in rest) c.key: widest(c, 180)};

    // Every column in one line; the whole line swipes sideways, as Home's tiles do.
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: firstWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      first.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: b.font(
                        size: 12,
                        weight: FontWeight.w700,
                        color: b.textMuted,
                      ),
                    ),
                  ),
                  for (final row in rows)
                    InkWell(
                      onTap: row['open'] is Map ? () => onOpenRow(row) : null,
                      child: Container(
                        height: 36,
                        alignment: Alignment.centerLeft,
                        child: _ScrollingText(
                          _formatCell(row[first.key], first.type),
                          style: b.font(
                            size: 13,
                            weight: row['open'] is Map
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: row['open'] is Map ? b.brand : b.text,
                          ),
                        ),
                      ),
                    ),
                  if (totals != null)
                    Container(
                      height: 36,
                      alignment: Alignment.centerLeft,
                      child: _ScrollingText(
                        totals![first.key]?.toString() ?? 'Total',
                        style: b.font(size: 13, weight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      for (final c in rest)
                        _Cell(
                          width: widths[c.key]!,
                          child: _ScrollingText(
                            c.label,
                            textAlign: c.isNumeric
                                ? TextAlign.right
                                : TextAlign.left,
                            style: b.font(
                              size: 12,
                              weight: FontWeight.w700,
                              color: b.textMuted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                for (final row in rows)
                  InkWell(
                    onTap: row['open'] is Map ? () => onOpenRow(row) : null,
                    child: SizedBox(
                      height: 36,
                      child: Row(
                        children: [
                          for (final c in rest)
                            _Cell(
                              width: widths[c.key]!,
                              child: _ScrollingText(
                                _formatCell(row[c.key], c.type),
                                textAlign: c.isNumeric
                                    ? TextAlign.right
                                    : TextAlign.left,
                                style: b.font(size: 13),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (totals != null)
                  SizedBox(
                    height: 36,
                    child: Row(
                      children: [
                        for (final c in rest)
                          _Cell(
                            width: widths[c.key]!,
                            child: _ScrollingText(
                              totals![c.key] != null
                                  ? _formatCell(totals![c.key], c.type)
                                  : '',
                              textAlign: c.isNumeric
                                  ? TextAlign.right
                                  : TextAlign.left,
                              style: b.font(size: 13, weight: FontWeight.w700),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One cell of the columns after the first, with a gap before the next one.
class _Cell extends StatelessWidget {
  final double width;
  final Widget child;

  const _Cell({required this.width, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 18),
    child: SizedBox(width: width, child: child),
  );
}

/// A table value on one line. A name too long for its column scrolls by itself,
/// as in the bill lists; amounts always fit their column.
class _ScrollingText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final TextAlign textAlign;

  const _ScrollingText(
    this.text, {
    required this.style,
    this.textAlign = TextAlign.left,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        maxLines: 1,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final fits = painter.width <= box.maxWidth;
      painter.dispose();
      if (fits) {
        return SizedBox(
          width: box.maxWidth,
          child: Text(text, maxLines: 1, textAlign: textAlign, style: style),
        );
      }
      return TextScroll(
        '$text    ',
        style: style,
        mode: TextScrollMode.endless,
        velocity: const Velocity(pixelsPerSecond: Offset(30, 0)),
        delayBefore: const Duration(milliseconds: 500),
        pauseBetween: const Duration(milliseconds: 1000),
      );
    },
  );
}

/// Opens the list for one required choice and runs the report with it.
Future<void> _pickRecord(
  BuildContext context,
  ReportViewViewModel vm,
  EntryFormFieldModel field,
) async {
  final b = AppBrand.of(context);
  final kind = field.recordKind.isEmpty ? 'party' : field.recordKind;
  final rec = await showModalBottomSheet<EntryRecordModel>(
    context: context,
    isScrollControlled: true,
    backgroundColor: b.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _FilterRecordPicker(
      title: field.label,
      kind: kind,
      allFn: vm.allRecords(kind),
      searchFn: (q) => vm.findRecords(kind: kind, search: q),
    ),
  );
  if (rec == null) return;
  vm.applyFilters(
    // A filter that takes several (such as parties) is read only as a list.
    {
      ...vm.filters,
      field.key: field.many ? [rec.id] : rec.id,
    },
    {...vm.filterLabels, field.key: rec.name},
  );
}

Future<void> _showFilterSheet(
  BuildContext context,
  ReportViewViewModel vm,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppBrand.of(context).surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ReportFilterSheet(vm: vm),
  );
}

class _ReportFilterSheet extends StatefulWidget {
  final ReportViewViewModel vm;

  const _ReportFilterSheet({required this.vm});

  @override
  State<_ReportFilterSheet> createState() => _ReportFilterSheetState();
}

class _ReportFilterSheetState extends State<_ReportFilterSheet> {
  late final Map<String, dynamic> _draft;
  late final Map<String, String> _labels;
  final Map<String, TextEditingController> _ctrls = {};

  @override
  void initState() {
    super.initState();
    _draft = Map<String, dynamic>.from(widget.vm.filters);
    _labels = Map<String, String>.from(widget.vm.filterLabels);
    for (final f in widget.vm.filterFields) {
      if (f.type == EntryFieldType.text ||
          f.type == EntryFieldType.multiline ||
          f.type == EntryFieldType.number ||
          f.type == EntryFieldType.qty ||
          f.type == EntryFieldType.money) {
        _ctrls[f.key] = TextEditingController(
          text: _draft[f.key]?.toString() ?? '',
        );
      }
    }
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: b.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text('Filters', style: b.font(size: 16, weight: FontWeight.w700)),
              const SizedBox(height: 12),
              for (final f in widget.vm.filterFields) ...[
                if (f.type != EntryFieldType.yesno)
                  FieldLabel(f.label, required: f.required),
                _buildField(context, b, f),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: ActionButton(
                      label: 'Reset',
                      kind: ActionKind.soft,
                      large: true,
                      onTap: () {
                        widget.vm.applyFilters(const {}, const {});
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ActionButton(
                      label: 'Apply',
                      kind: ActionKind.ok,
                      large: true,
                      onTap: () {
                        widget.vm.applyFilters(_draft, _labels);
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(BuildContext context, AppBrand b, EntryFormFieldModel f) {
    switch (f.type) {
      case EntryFieldType.choice:
        final current = _draft[f.key]?.toString() ?? '';
        final label = f.options
            .firstWhereOrNull((o) => o.value == current)
            ?.label;
        return PickerField(
          value: label ?? current,
          placeholder: 'Select ${f.label.toLowerCase()}',
          onTap: () async {
            final i = await showOptionPicker(
              context,
              title: f.label,
              options: [for (final o in f.options) PickerOption(o.label)],
              selected: label,
            );
            if (i != null) {
              setState(() => _draft[f.key] = f.options[i].value);
            }
          },
        );
      case EntryFieldType.date:
        final raw = _draft[f.key]?.toString() ?? '';
        final date = DateTime.tryParse(raw);
        return PickerField(
          value: date == null
              ? raw
              : DateFormat(PrefConfig.dateFormat).format(date),
          placeholder: 'Select ${f.label.toLowerCase()}',
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: DateTime.tryParse(raw) ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(DateTime.now().year + 5),
            );
            if (picked != null) {
              final ymd =
                  '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
              setState(() => _draft[f.key] = ymd);
            }
          },
        );
      case EntryFieldType.record:
        return PickerField(
          value: _labels[f.key] ?? _draft[f.key]?.toString(),
          placeholder: 'Select ${f.label.toLowerCase()}',
          onTap: () async {
            final rec = await showModalBottomSheet<EntryRecordModel>(
              context: context,
              isScrollControlled: true,
              backgroundColor: b.surface,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              builder: (_) => _FilterRecordPicker(
                title: f.label,
                allFn: widget.vm.allRecords(
                  f.recordKind.isEmpty ? 'party' : f.recordKind,
                ),
                kind: f.recordKind.isEmpty ? 'party' : f.recordKind,
                searchFn: (q) => widget.vm.findRecords(
                  kind: f.recordKind.isEmpty ? 'party' : f.recordKind,
                  search: q,
                ),
              ),
            );
            if (rec != null) {
              setState(() {
                _draft[f.key] = f.many ? [rec.id] : rec.id;
                _labels[f.key] = rec.name;
              });
            }
          },
        );
      case EntryFieldType.yesno:
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(f.label, style: b.font(size: 14)),
          value: _draft[f.key] == true,
          activeThumbColor: b.brand,
          onChanged: (v) => setState(() => _draft[f.key] = v),
        );
      default:
        return AppTextField(
          controller: _ctrls[f.key]!,
          hint: f.help.isNotEmpty ? f.help : f.label,
          borderColor: b.inputBorder,
          onChanged: (v) => _draft[f.key] = v,
        );
    }
  }
}

class _FilterRecordPicker extends StatefulWidget {
  final String title;
  final String kind;

  /// Lists everything before anything is typed.
  final Future<List<EntryRecordModel>> Function()? allFn;
  final Future<({List<EntryRecordModel> records, String message})> Function(
    String query,
  )
  searchFn;

  const _FilterRecordPicker({
    required this.title,
    required this.kind,
    this.allFn,
    required this.searchFn,
  });

  @override
  State<_FilterRecordPicker> createState() => _FilterRecordPickerState();
}

class _FilterRecordPickerState extends State<_FilterRecordPicker> {
  final TextEditingController _ctrl = TextEditingController();
  Timer? _debounce;
  bool _loading = false;
  String _message = '';
  List<EntryRecordModel> _records = const [];

  @override
  void initState() {
    super.initState();
    if (widget.allFn != null) {
      _showAll();
    } else if (widget.kind == 'store') {
      _run('');
    } else {
      _message = 'Type at least 2 letters to search';
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  List<EntryRecordModel>? _all;

  Future<void> _showAll() async {
    setState(() {
      _loading = true;
      _message = '';
    });
    try {
      final all = await widget.allFn!();
      if (!mounted) return;
      _all = all;
    } catch (_) {
      // No right to that report: searching by name still works.
    }
    if (!mounted || _ctrl.text.trim().length >= 2) return;
    setState(() {
      _records = _all ?? const [];
      _message = _records.isEmpty ? 'Type at least 2 letters to search' : '';
      _loading = false;
    });
  }

  /// A name from the full list has a name only; its id is looked up.
  Future<void> _select(EntryRecordModel record) async {
    if (record.id.isNotEmpty) {
      Navigator.of(context).pop(record);
      return;
    }
    try {
      final res = await widget.searchFn(record.name);
      if (!mounted) return;
      final found = res.records.firstWhereOrNull(
        (r) => r.name.trim().toLowerCase() == record.name.toLowerCase(),
      );
      if (found == null) {
        AppToast.show('Could not select this name', kind: ToastKind.bad);
        return;
      }
      Navigator.of(context).pop(found);
    } catch (e) {
      if (!mounted) return;
      AppToast.show(
        e is ApiException ? e.message : 'Could not select this name',
        kind: ToastKind.bad,
      );
    }
  }

  Future<void> _run(String q) async {
    setState(() {
      _loading = true;
      _message = '';
    });
    try {
      final res = await widget.searchFn(q);
      if (!mounted) return;
      setState(() {
        _records = res.records;
        _message = res.records.isEmpty
            ? (res.message.isNotEmpty ? res.message : 'No matching records')
            : '';
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final msg = e is ApiException ? e.message : 'Search failed';
      setState(() {
        _loading = false;
        _message = msg;
      });
      AppToast.show(msg, kind: ToastKind.bad);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.65,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.title,
                      style: b.font(size: 16, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    AppTextField(
                      controller: _ctrl,
                      hint: 'Search ${widget.title.toLowerCase()}...',
                      onChanged: (v) {
                        _debounce?.cancel();
                        final q = v.trim();
                        if (widget.kind != 'store' && q.length < 2) {
                          // Too short to search: narrow the full list.
                          final part = q.toLowerCase();
                          setState(() {
                            _records = [
                              for (final r
                                  in _all ?? const <EntryRecordModel>[])
                                if (r.name.toLowerCase().contains(part)) r,
                            ];
                            _message = _records.isEmpty
                                ? 'Type at least 2 letters to search'
                                : '';
                            _loading = false;
                          });
                          return;
                        }
                        _debounce = Timer(
                          const Duration(milliseconds: 300),
                          () => _run(q),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? Center(child: CircularProgressIndicator(color: b.brand))
                    : _records.isEmpty
                    ? Center(
                        child: Text(
                          _message,
                          style: b.font(size: 13, color: b.textMuted),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        itemCount: _records.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          onTap: () => _select(_records[i]),
                          child: Text(
                            _records[i].name,
                            style: b.font(size: 14, weight: FontWeight.w600),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
