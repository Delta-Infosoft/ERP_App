// pagination_bar.dart — ported from the Denim app (colours follow the theme).

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:flutter/material.dart';

class PaginationBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int pageSize;
  final int totalRecords;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPageSizeChanged;
  final List<int> pageSizeOptions;

  const PaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.pageSize,
    required this.totalRecords,
    required this.onPageChanged,
    required this.onPageSizeChanged,
    this.pageSizeOptions = const [10, 20, 30, 40, 50],
  });

  static List<dynamic> getPageNumbers(int current, int total) {
    if (total <= 7) {
      return List.generate(total, (index) => index + 1);
    }

    if (current <= 4) {
      return [1, 2, 3, 4, 5, '...', total];
    } else if (current >= total - 3) {
      return [1, '...', total - 4, total - 3, total - 2, total - 1, total];
    } else {
      return [1, '...', current - 1, current, current + 1, '...', total];
    }
  }

  /// The theme's colour in dark mode, the usual light one otherwise.
  static Color _tone(
    BuildContext context,
    Color light,
    Color Function(AppBrand b) dark,
  ) {
    final b = AppBrand.of(context);
    return b.isDark ? dark(b) : light;
  }

  @override
  Widget build(BuildContext context) {
    if (totalRecords <= 10) {
      return SizedBox.shrink();
    }

    if (totalPages <= 1) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          MediaQuery.of(context).padding.bottom > 0
              ? MediaQuery.of(context).padding.bottom
              : 12,
        ),
        decoration: BoxDecoration(
          color: _tone(context, Colors.white, (b) => b.surface),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: Offset(0, -3),
            ),
          ],
          border: Border(
            top: BorderSide(
              color: _tone(context, Colors.grey[200]!, (b) => b.track),
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [_buildPageSizeDropdown(context)],
        ),
      );
    }

    final pageNumbers = getPageNumbers(currentPage, totalPages);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        12,
        8,
        12,
        MediaQuery.of(context).padding.bottom > 0
            ? MediaQuery.of(context).padding.bottom
            : 12,
      ),
      decoration: BoxDecoration(
        color: _tone(context, Colors.white, (b) => b.surface),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: Offset(0, -3),
          ),
        ],
        border: Border(
          top: BorderSide(
            color: _tone(context, Colors.grey[200]!, (b) => b.track),
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: BouncingScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width - 24,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Records per page dropdown
              _buildPageSizeDropdown(context),
              SizedBox(width: 8),

              // Previous page button
              _buildNavButton(
                context: context,
                icon: Icons.chevron_left_rounded,
                isEnabled: currentPage > 1,
                onTap: () => onPageChanged(currentPage - 1),
              ),
              SizedBox(width: 4),

              // Page numbers
              Row(
                mainAxisSize: MainAxisSize.min,
                children: pageNumbers.map((page) {
                  if (page == '...') {
                    return Container(
                      width: 28,
                      alignment: Alignment.center,
                      child: Text(
                        '...',
                        style: appTextStyle(
                          color: Colors.grey[500],
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    );
                  }
                  final int pageNum = page as int;
                  final bool isSelected = pageNum == currentPage;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onPageChanged(pageNum),
                    child: Container(
                      width: 40,
                      height: 40,
                      margin: EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected ? kBrandColor : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? kBrandColor
                              : _tone(
                                  context,
                                  Colors.grey[300]!,
                                  (b) => b.track,
                                ),
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$pageNum',
                        style: appTextStyle(
                          color: isSelected
                              ? Colors.white
                              : _tone(
                                  context,
                                  Color(0xFF0F172A),
                                  (b) => b.text,
                                ),
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(width: 4),

              // Next page button
              _buildNavButton(
                context: context,
                icon: Icons.chevron_right_rounded,
                isEnabled: currentPage < totalPages,
                onTap: () => onPageChanged(currentPage + 1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavButton({
    required BuildContext context,
    required IconData icon,
    required bool isEnabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isEnabled ? onTap : null,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isEnabled
              ? _tone(context, Colors.white, (b) => b.surface)
              : _tone(context, Colors.grey[100]!, (b) => b.track),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _tone(
              context,
              isEnabled ? Colors.grey[300]! : Colors.grey[200]!,
              (b) => b.track,
            ),
            width: 1,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 22,
          color: isEnabled ? kBrandColor : Colors.grey[400],
        ),
      ),
    );
  }

  List<int> getEffectivePageSizeOptions() {
    final List<int> sorted = List<int>.from(pageSizeOptions)..sort();
    final List<int> result = [];
    for (final opt in sorted) {
      if (opt < totalRecords) {
        result.add(opt);
      } else {
        result.add(opt);
        break;
      }
    }
    if (!result.contains(pageSize)) {
      result.add(pageSize);
      result.sort();
    }
    return result;
  }

  Widget _buildPageSizeDropdown(BuildContext context) {
    final effectiveOptions = getEffectivePageSizeOptions();
    return Theme(
      data: Theme.of(context).copyWith(
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
      ),
      child: PopupMenuButton<int>(
        tooltip: "Records per page",
        elevation: 6,
        shadowColor: Colors.black.withOpacity(0.18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: kBrandColor.withOpacity(0.20), width: 1),
        ),
        color: _tone(context, Colors.white, (b) => b.surface),
        position: PopupMenuPosition.under,
        offset: Offset(0, 8),
        onSelected: (int val) {
          onPageSizeChanged(val);
        },
        itemBuilder: (BuildContext context) {
          final List<PopupMenuEntry<int>> items = [];
          for (int i = 0; i < effectiveOptions.length; i++) {
            final opt = effectiveOptions[i];
            final isSelected = opt == pageSize;

            items.add(
              PopupMenuItem<int>(
                value: opt,
                height: 42,
                padding: EdgeInsets.zero,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  margin: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? kBrandColor.withOpacity(0.10)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "$opt records",
                        style: appTextStyle(
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: isSelected
                              ? kBrandColor
                              : _tone(
                                  context,
                                  Color(0xFF0F172A),
                                  (b) => b.text,
                                ),
                        ),
                      ),
                      SizedBox(width: 12),
                      if (isSelected)
                        Icon(Icons.check_rounded, size: 18, color: kBrandColor)
                      else
                        SizedBox(width: 18),
                    ],
                  ),
                ),
              ),
            );

            if (i < effectiveOptions.length - 1) {
              items.add(PopupMenuDivider(height: 1));
            }
          }
          return items;
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: _tone(context, Colors.white, (b) => b.surface),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kBrandColor.withOpacity(0.35), width: 1),
            boxShadow: [
              BoxShadow(
                color: kBrandColor.withOpacity(0.08),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.format_list_bulleted_rounded,
                size: 15,
                color: kBrandColor,
              ),
              SizedBox(width: 6),
              Text(
                "$pageSize records",
                style: appTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _tone(context, Color(0xFF0F172A), (b) => b.text),
                ),
              ),
              SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: kBrandColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
