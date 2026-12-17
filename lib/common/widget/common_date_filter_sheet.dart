// common_date_filter_sheet.dart — ported from the Denim app (colours follow the theme).

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

/// Shows the common date filter bottom sheet and returns the selected
/// [DateTimeRange], or `null` if the user dismisses without selecting.
///
/// [initialDateRange] – the currently active range (used for the check-mark).
/// [themeColor]       – accent color for the selection indicator & Custom picker.
Future<DateTimeRange?> showCommonDatePicker({
  required BuildContext context,
  required DateTimeRange initialDateRange,
  Color? themeColor,
  List<DatePreset>? allowedPresets,

  /// If set, the custom date picker will not allow ranges longer than this.
  int? maxCustomDays,
}) async {
  return await showModalBottomSheet<DateTimeRange>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _CommonDateFilterSheet(
      selectedRange: initialDateRange,
      themeColor: themeColor ?? kBrandColor,
      allowedPresets: allowedPresets,
      maxCustomDays: maxCustomDays,
    ),
  );
}

// ---------------------------------------------------------------------------
// Preset definitions
// ---------------------------------------------------------------------------

enum DatePreset {
  today,
  thisWeek,
  thisMonth,
  thisQuarter,
  thisYear,
  yesterday,
  previousWeek,
  previousMonth,
  previousQuarter,
  previousYear,
  custom,
}

extension DatePresetLabel on DatePreset {
  String get label {
    switch (this) {
      case DatePreset.today:
        return 'Today';
      case DatePreset.thisWeek:
        return 'This Week';
      case DatePreset.thisMonth:
        return 'This Month';
      case DatePreset.thisQuarter:
        return 'This Quarter';
      case DatePreset.thisYear:
        return 'This Year';
      case DatePreset.yesterday:
        return 'Yesterday';
      case DatePreset.previousWeek:
        return 'Previous Week';
      case DatePreset.previousMonth:
        return 'Previous Month';
      case DatePreset.previousQuarter:
        return 'Previous Quarter';
      case DatePreset.previousYear:
        return 'Previous Year';
      case DatePreset.custom:
        return 'Custom';
    }
  }
}

// ---------------------------------------------------------------------------
// Date calculation helpers
// ---------------------------------------------------------------------------

DateTimeRange _getRangeForPreset(DatePreset preset) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  switch (preset) {
    case DatePreset.today:
      return DateTimeRange(start: today, end: today);

    case DatePreset.thisWeek:
      // Monday -> Sunday of the current week
      final monday = today.subtract(Duration(days: today.weekday - 1));
      final sunday = monday.add(Duration(days: 6));
      return DateTimeRange(start: monday, end: sunday);

    case DatePreset.thisMonth:
      final start = DateTime(today.year, today.month, 1);
      final end = DateTime(today.year, today.month + 1, 0);
      return DateTimeRange(start: start, end: end);

    case DatePreset.thisQuarter:
      final q = _quarterStart(today.month);
      final start = DateTime(today.year, q, 1);
      final end = DateTime(today.year, q + 3, 0);
      return DateTimeRange(start: start, end: end);

    case DatePreset.thisYear:
      return DateTimeRange(
        start: DateTime(today.year, 1, 1),
        end: DateTime(today.year, 12, 31),
      );

    case DatePreset.yesterday:
      final yesterday = today.subtract(Duration(days: 1));
      return DateTimeRange(start: yesterday, end: yesterday);

    case DatePreset.previousWeek:
      final thisMonday = today.subtract(Duration(days: today.weekday - 1));
      final prevMonday = thisMonday.subtract(Duration(days: 7));
      final prevSunday = prevMonday.add(Duration(days: 6));
      return DateTimeRange(start: prevMonday, end: prevSunday);

    case DatePreset.previousMonth:
      final firstOfThisMonth = DateTime(today.year, today.month, 1);
      final lastOfPrevMonth = firstOfThisMonth.subtract(Duration(days: 1));
      final firstOfPrevMonth = DateTime(
        lastOfPrevMonth.year,
        lastOfPrevMonth.month,
        1,
      );
      return DateTimeRange(start: firstOfPrevMonth, end: lastOfPrevMonth);

    case DatePreset.previousQuarter:
      final q = _quarterStart(today.month);
      final prevQEndMonth = q - 1;
      final prevQEndMonthResolved = prevQEndMonth < 1
          ? prevQEndMonth + 12
          : prevQEndMonth;
      final prevQYear = prevQEndMonth < 1 ? today.year - 1 : today.year;
      final end = DateTime(prevQYear, prevQEndMonthResolved + 1, 0);
      final prevQStart = _quarterStart(prevQEndMonthResolved);
      final start = DateTime(prevQYear, prevQStart, 1);
      return DateTimeRange(start: start, end: end);

    case DatePreset.previousYear:
      return DateTimeRange(
        start: DateTime(today.year - 1, 1, 1),
        end: DateTime(today.year - 1, 12, 31),
      );

    case DatePreset.custom:
      return DateTimeRange(start: today, end: today);
  }
}

/// Returns the first month of the calendar quarter containing [month].
int _quarterStart(int month) {
  if (month <= 3) return 1;
  if (month <= 6) return 4;
  if (month <= 9) return 7;
  return 10;
}

bool _isSameRange(DateTimeRange a, DateTimeRange b) {
  return _fmtDay(a.start) == _fmtDay(b.start) &&
      _fmtDay(a.end) == _fmtDay(b.end);
}

String _fmtDay(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

String _fmtLabel(DateTimeRange r) {
  final f = DateFormat(PrefConfig.dateFormat);
  if (_fmtDay(r.start) == _fmtDay(r.end)) return f.format(r.start);
  return '${f.format(r.start)}  -  ${f.format(r.end)}';
}

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

class _CommonDateFilterSheet extends StatefulWidget {
  final DateTimeRange selectedRange;
  final Color themeColor;
  final List<DatePreset>? allowedPresets;
  final int? maxCustomDays;

  const _CommonDateFilterSheet({
    required this.selectedRange,
    required this.themeColor,
    this.allowedPresets,
    this.maxCustomDays,
  });

  @override
  State<_CommonDateFilterSheet> createState() => _CommonDateFilterSheetState();
}

class _CommonDateFilterSheetState extends State<_CommonDateFilterSheet> {
  List<DatePreset> get _presets {
    if (widget.allowedPresets != null) {
      return widget.allowedPresets!;
    }
    return [
      DatePreset.today,
      DatePreset.thisWeek,
      DatePreset.thisMonth,
      DatePreset.thisQuarter,
      DatePreset.thisYear,
      DatePreset.yesterday,
      DatePreset.previousWeek,
      DatePreset.previousMonth,
      DatePreset.previousQuarter,
      DatePreset.previousYear,
      DatePreset.custom,
    ];
  }

  /// Which preset (if any) matches the currently selected range.
  DatePreset? get _activePreset {
    for (final p in _presets) {
      if (p == DatePreset.custom) continue;
      if (_isSameRange(_getRangeForPreset(p), widget.selectedRange)) return p;
    }
    return null;
  }

  Future<void> _onCustomTap() async {
    final maxDays = widget.maxCustomDays;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: widget.selectedRange,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.light(
            primary: kBrandColor,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: Colors.black,
          ),
          datePickerTheme: DatePickerThemeData(
            rangeSelectionBackgroundColor: Color(0xFFE8E8FC),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: kBrandColor),
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null && mounted) {
      if (maxDays != null) {
        final days = picked.end.difference(picked.start).inDays + 1;
        if (days > maxDays) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Custom range cannot exceed $maxDays days. Please select a shorter period.',
              ),
              backgroundColor: kBrandColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
          return;
        }
      }
      Navigator.of(context).pop(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activePreset = _activePreset;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 12, bottom: 4),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header row
          Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 8, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Date Range',
                  style: appTextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E),
                    letterSpacing: -0.3,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: Colors.black54),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          // Active range chip
          Padding(
            padding: EdgeInsets.only(left: 20, bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [kBrandColor, kAccentColor],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: kBrandColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  _fmtLabel(widget.selectedRange),
                  style: appTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),

          Divider(height: 1, thickness: 0.6),

          // Preset list
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.60,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: ClampingScrollPhysics(),
              itemCount: _presets.length,
              separatorBuilder: (_, _) =>
                  Divider(height: 1, thickness: 0.5, indent: 20, endIndent: 20),
              itemBuilder: (_, index) {
                final preset = _presets[index];
                final isCustom = preset == DatePreset.custom;
                final range = isCustom ? null : _getRangeForPreset(preset);
                final isSelected = activePreset == preset;

                return InkWell(
                  onTap: isCustom
                      ? _onCustomTap
                      : () => Navigator.of(context).pop(range),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      children: [
                        // Radio indicator
                        AnimatedContainer(
                          duration: Duration(milliseconds: 180),
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? kBrandColor
                                  : Colors.grey.shade300,
                              width: 2,
                            ),
                          ),
                          child: isSelected
                              ? Center(
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [kBrandColor, kAccentColor],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        SizedBox(width: 14),

                        // Label + sub-label
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              isSelected
                                  ? ShaderMask(
                                      shaderCallback: (bounds) =>
                                          LinearGradient(
                                            colors: [kBrandColor, kAccentColor],
                                          ).createShader(bounds),
                                      child: Text(
                                        preset.label,
                                        style: appTextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      preset.label,
                                      style: appTextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF1A1A2E),
                                      ),
                                    ),
                              if (range != null) ...[
                                SizedBox(height: 2),
                                Text(
                                  _fmtLabel(range),
                                  style: appTextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[500],
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        // Trailing calendar icon for Custom
                        if (isCustom)
                          ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: [kBrandColor, kAccentColor],
                            ).createShader(bounds),
                            child: Icon(
                              Icons.calendar_month_rounded,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
