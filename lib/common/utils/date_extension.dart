// date_extension.dart — ported from the Denim app.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension DateExtention on DateTime {
  String formatDateTime(String format) {
    return DateFormat(format).format(this);
  }
}

extension DateTimeRangeExtension on DateTimeRange {
  /// Backward compatible alias for dynamic date range shifting.
  DateTimeRange shiftFinancialYear(int direction) => shiftDynamic(direction);

  /// Dynamically shifts the date range backwards (direction = -1)
  /// or forwards (direction = 1) based on the range type (day, month, quarter,
  /// calendar year, financial year, week, or custom range).
  DateTimeRange shiftDynamic(int direction) {
    if (direction == 0) return this;

    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // 1. Single Day
    if (s.year == e.year && s.month == e.month && s.day == e.day) {
      final newDate = DateTime(s.year, s.month, s.day + direction);
      return DateTimeRange(start: newDate, end: newDate);
    }

    // 2. Full Calendar Month OR Month-to-Date (Starts on 1st of month)
    final lastDayOfStartMonth = DateTime(s.year, s.month + 1, 0);
    final isFullMonth =
        s.day == 1 &&
        e.year == s.year &&
        e.month == s.month &&
        e.day == lastDayOfStartMonth.day;
    final isMonthToDate =
        s.day == 1 &&
        s.year == today.year &&
        s.month == today.month &&
        e.year == today.year &&
        e.month == today.month;

    if (isFullMonth || isMonthToDate) {
      final targetMonthStart = DateTime(s.year, s.month + direction, 1);
      final targetMonthLastDay = DateTime(
        targetMonthStart.year,
        targetMonthStart.month + 1,
        0,
      );
      DateTime targetMonthEnd;
      if (targetMonthStart.year == today.year &&
          targetMonthStart.month == today.month) {
        targetMonthEnd = isMonthToDate ? today : targetMonthLastDay;
      } else {
        targetMonthEnd = targetMonthLastDay;
      }
      return DateTimeRange(start: targetMonthStart, end: targetMonthEnd);
    }

    // 3. Full Calendar Quarter (e.g. Jan-Mar, Apr-Jun, Jul-Sep, Oct-Dec)
    final isQuarterStart =
        s.day == 1 &&
        (s.month == 1 || s.month == 4 || s.month == 7 || s.month == 10);
    if (isQuarterStart) {
      final expectedQuarterEnd = DateTime(s.year, s.month + 3, 0);
      if (e.year == expectedQuarterEnd.year &&
          e.month == expectedQuarterEnd.month &&
          e.day == expectedQuarterEnd.day) {
        final targetQStart = DateTime(s.year, s.month + (direction * 3), 1);
        final targetQEnd = DateTime(
          targetQStart.year,
          targetQStart.month + 3,
          0,
        );
        return DateTimeRange(start: targetQStart, end: targetQEnd);
      }
    }

    // 4. Full Calendar Year (Jan 1 to Dec 31)
    final isFullCalendarYear =
        s.month == 1 &&
        s.day == 1 &&
        e.month == 12 &&
        e.day == 31 &&
        s.year == e.year;
    if (isFullCalendarYear) {
      final targetYear = s.year + direction;
      return DateTimeRange(
        start: DateTime(targetYear, 1, 1),
        end: DateTime(targetYear, 12, 31),
      );
    }

    // 5. Financial Year (Starts April 1st)
    // Any range starting on April 1st and ending within that FY (e.g. 31-Mar or any to-date date)
    final currentRealFYStartYear = today.month >= 4
        ? today.year
        : today.year - 1;
    final isFYStartDate = s.month == 4 && s.day == 1;
    final maxFYEnd = DateTime(s.year + 1, 3, 31);
    final isWithinFY = isFYStartDate && !e.isAfter(maxFYEnd);

    if (isWithinFY) {
      final currentFYStartYear = s.year;
      final targetFYStartYear = currentFYStartYear + direction;
      final targetStart = DateTime(targetFYStartYear, 4, 1);

      DateTime targetEnd;
      if (targetFYStartYear == currentRealFYStartYear) {
        targetEnd = today;
      } else {
        targetEnd = DateTime(targetFYStartYear + 1, 3, 31);
      }
      return DateTimeRange(start: targetStart, end: targetEnd);
    }

    // 6. Full Calendar Week / 7-Day Range (e.g. Mon to Sun or exact 7 days)
    final totalDays = e.difference(s).inDays + 1;
    if (totalDays == 7) {
      final newStart = DateTime(s.year, s.month, s.day + (direction * 7));
      final newEnd = DateTime(e.year, e.month, e.day + (direction * 7));
      return DateTimeRange(start: newStart, end: newEnd);
    }

    // 7. General Custom / Arbitrary Range of N days
    final newStart = DateTime(s.year, s.month, s.day + (direction * totalDays));
    final newEnd = DateTime(e.year, e.month, e.day + (direction * totalDays));
    return DateTimeRange(start: newStart, end: newEnd);
  }
}
