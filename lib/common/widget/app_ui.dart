// app_ui.dart
// Small building blocks shared by the tab screens, as the prototype draws them:
// tab header, square icon button, segmented tabs, KPI card, status badge, card, icon tile.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/responsive_center.dart';
import 'package:flutter/material.dart';

/// Widest a tab's content grows (wider screens centre it).
const double kContentMaxWidth = 640;

/// White header of a tab: title, subtitle, optional action button, optional bottom widget.
class TabHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? action;
  final Widget? bottom;

  const TabHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.action,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        MediaQuery.paddingOf(context).top + 10,
        12,
        10,
      ),
      decoration: BoxDecoration(
        color: b.surface,
        border: Border(bottom: BorderSide(color: b.border)),
      ),
      child: ResponsiveCenter(
        maxWidth: kContentMaxWidth - 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: b.font(
                          size: 18,
                          weight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: b.font(size: 13, color: b.textMuted),
                      ),
                    ],
                  ),
                ),
                if (action != null) ...[const SizedBox(width: 12), action!],
              ],
            ),
            if (bottom != null) ...[const SizedBox(height: 8), bottom!],
          ],
        ),
      ),
    );
  }
}

/// Scrollable tab body: 12 px padding, centred on wide screens.
class TabBody extends StatelessWidget {
  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  const TabBody({super.key, required this.children, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final list = LayoutBuilder(
      builder: (context, box) {
        final side =
            ((box.maxWidth - kContentMaxWidth) / 2).clamp(
              0.0,
              double.infinity,
            ) +
            12;
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(side, 12, side, 20),
          children: children,
        );
      },
    );
    if (onRefresh == null) return list;
    return RefreshIndicator(
      color: AppBrand.of(context).brand,
      onRefresh: onRefresh!,
      child: list,
    );
  }
}

/// 40×40 white button with brand icon and soft brand border.
class SquareIconButton extends StatelessWidget {
  final String icon;
  final VoidCallback onTap;
  final String tooltip;

  const SquareIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: b.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: b.tint(0.2)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(child: AppIcon(icon, color: b.brand)),
          ),
        ),
      ),
    );
  }
}

/// Grey segmented control; the selected segment is white with brand text.
class SegmentedTabs extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  /// Gives a longer label a wider segment, for labels of uneven length.
  final bool sizeByText;

  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.sizeByText = false,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: b.segmentBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              flex: sizeByText ? labels[i].length : 1,
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 36,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: i == selected ? b.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: i == selected
                        ? const [
                            BoxShadow(
                              color: Color(0x24101828),
                              blurRadius: 2,
                              offset: Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  // A label too long for its segment shrinks instead of being cut.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      style: b.font(
                        size: 13,
                        weight: FontWeight.w600,
                        color: i == selected ? b.brand : b.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// White card, 14 px radius, grey border.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.onTap,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: borderColor ?? b.border),
    );
    return Material(
      color: color ?? b.surface,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Rounded square with an icon on a soft colour.
class IconTile extends StatelessWidget {
  final String icon;
  final Color bg;
  final Color fg;
  final double size;
  final double radius;
  final double iconSize;

  const IconTile({
    super.key,
    required this.icon,
    required this.bg,
    required this.fg,
    this.size = 32,
    this.radius = 9,
    this.iconSize = 18,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(radius),
    ),
    alignment: Alignment.center,
    child: AppIcon(icon, size: iconSize, color: fg),
  );
}

enum BadgeKind { ok, no, wait, mute, info }

/// Small pill label: "Can approve", "View only", "+12.4%", "No access".
class StatusBadge extends StatelessWidget {
  final String text;
  final BadgeKind kind;
  final String? icon;

  const StatusBadge(
    this.text, {
    super.key,
    this.kind = BadgeKind.mute,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final (Color bg, Color fg, Color? border) = switch (kind) {
      BadgeKind.ok => (b.badgeOkBg, b.badgeOkText, b.badgeOkBorder),
      BadgeKind.no => (b.badgeNoBg, b.badgeNoText, b.badgeNoBorder),
      BadgeKind.wait => (b.badgeWaitBg, b.badgeWaitText, b.badgeWaitBorder),
      BadgeKind.mute => (b.badgeMuteBg, b.badgeMuteText, null),
      BadgeKind.info => (
        b.tint(0.10),
        Color.lerp(b.brand, Colors.black, 0.3)!,
        null,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppIcon(icon!, size: 11, color: fg, strokeWidth: 2.2),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: b.font(size: 11, weight: FontWeight.w700, color: fg),
          ),
        ],
      ),
    );
  }
}

/// KPI card with a coloured left edge.
class KpiCard extends StatelessWidget {
  final Color accent;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const KpiCard({
    super.key,
    required this.accent,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(12, 9, 10, 8),
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Container(
      decoration: BoxDecoration(
        color: b.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: b.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: accent),
            Expanded(
              child: Padding(padding: padding, child: child),
            ),
          ],
        ),
      ),
    );
  }
}

/// KPI label: 10.5 px, bold, upper case.
class KpiLabel extends StatelessWidget {
  final String text;
  final int maxLines;

  const KpiLabel(this.text, {super.key, this.maxLines = 1});

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    style: AppBrand.of(context).font(
      size: 10.5,
      weight: FontWeight.w700,
      color: AppBrand.of(context).labelText,
      letterSpacing: 0.5,
    ),
  );
}

/// Two equal columns that wrap their rows (KPI grids).
class TwoColumnGrid extends StatelessWidget {
  final List<Widget> children;
  final double gap;
  final int columns;

  const TwoColumnGrid({
    super.key,
    required this.children,
    this.gap = 8,
    this.columns = 2,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      if (i > 0) rows.add(SizedBox(height: gap));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) SizedBox(width: gap),
                Expanded(
                  child: i + c < children.length
                      ? children[i + c]
                      : const SizedBox(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

/// Section title row: "Overview", "Approvals · 9 pending", with an optional link on the right.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: b.font(size: 16, weight: FontWeight.w700)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: b.font(size: 12, color: b.textMuted)),
                ],
              ],
            ),
          ),
          if (action != null)
            InkWell(
              onTap: onAction,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                constraints: const BoxConstraints(minHeight: 28),
                alignment: Alignment.center,
                child: Text(
                  action!,
                  style: b.font(
                    size: 13,
                    weight: FontWeight.w600,
                    color: b.brand,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Small centred tile: icon, label and optional value (Overview, New entry, Quick access).
/// Sizes to its content, so it never overflows whatever the phone's font size.
class SmallTile extends StatelessWidget {
  final String icon;
  final Color bg;
  final Color fg;
  final String label;
  final String? value;
  final Color? valueColor;
  final bool locked;
  final VoidCallback onTap;

  const SmallTile({
    super.key,
    required this.icon,
    required this.bg,
    required this.fg,
    required this.label,
    required this.onTap,
    this.value,
    this.valueColor,
    this.locked = false,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Semantics(
            button: true,
            label: value == null ? label : '$label $value',
            child: AppCard(
              onTap: onTap,
              padding: EdgeInsets.zero,
              child: const SizedBox.expand(),
            ),
          ),
        ),
        IgnorePointer(
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconTile(icon: icon, bg: bg, fg: fg),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: value == null
                        ? b.font(
                            size: 11,
                            weight: FontWeight.w600,
                            color: b.chipText,
                          )
                        : b.font(
                            size: 11,
                            weight: FontWeight.w500,
                            color: b.textMuted,
                          ),
                  ),
                  if (value != null) ...[
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        value!,
                        maxLines: 1,
                        style: b.font(
                          size: 12,
                          weight: FontWeight.w700,
                          color: valueColor ?? fg,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (locked)
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: b.badgeMuteBg,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Semantics(
                label: 'Locked',
                child: AppIcon(
                  AppIcons.lock,
                  size: 11,
                  color: b.badgeMuteText,
                  strokeWidth: 2.2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// White header of a pushed screen: back button, title, optional subtitle and bottom widget.
class DetailHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? bottom;
  final Widget? action;

  const DetailHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        MediaQuery.paddingOf(context).top + 10,
        12,
        10,
      ),
      decoration: BoxDecoration(
        color: b.surface,
        border: Border(bottom: BorderSide(color: b.border)),
      ),
      child: ResponsiveCenter(
        maxWidth: kContentMaxWidth - 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SquareIconButton(
                  icon: AppIcons.back,
                  onTap: () => Navigator.of(context).maybePop(),
                  tooltip: 'Back',
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: b.font(
                          size: 18,
                          weight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: b.font(size: 13, color: b.textMuted),
                        ),
                    ],
                  ),
                ),
                if (action != null) ...[const SizedBox(width: 12), action!],
              ],
            ),
            if (bottom != null) ...[const SizedBox(height: 8), bottom!],
          ],
        ),
      ),
    );
  }
}

/// List row: icon tile, title, trailing widget (chevron, value…).
class ListRow extends StatelessWidget {
  final String icon;
  final Color bg;
  final Color fg;
  final String title;
  final Color? titleColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  const ListRow({
    super.key,
    required this.icon,
    required this.bg,
    required this.fg,
    required this.title,
    this.titleColor,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          IconTile(icon: icon, bg: bg, fg: fg, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: b.font(
                size: 14,
                weight: FontWeight.w600,
                color: titleColor ?? b.text,
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}

enum ActionKind { ok, no, soft }

/// Prototype buttons: ok = brand fill (Approve), no = white with red border (Reject),
/// soft = brand tint (Details, Cancel). [large] = 48 px full-width footer size, else 36 px.
class ActionButton extends StatelessWidget {
  final String label;
  final ActionKind kind;
  final VoidCallback? onTap;
  final String? icon;
  final bool large;

  const ActionButton({
    super.key,
    required this.label,
    required this.kind,
    required this.onTap,
    this.icon,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final (Color bg, Color fg, Color? border) = switch (kind) {
      ActionKind.ok => (b.brand, b.onBrand, null),
      ActionKind.no => (b.surface, b.amountDr, const Color(0xFFEBA3A3)),
      ActionKind.soft => (b.tint(0.10), b.brand, null),
    };
    final radius = BorderRadius.circular(large ? 14 : 10);
    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: border == null ? BorderSide.none : BorderSide(color: border),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: large ? 48 : 36),
            padding: EdgeInsets.symmetric(horizontal: large ? 16 : 14),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  AppIcon(icon!, size: 14, color: fg, strokeWidth: 2.2),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: b.font(
                      size: large ? 15 : 13,
                      weight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// White bar pinned at the bottom of a screen, for the screen's main actions.
class BottomActionBar extends StatelessWidget {
  final List<Widget> children;

  const BottomActionBar({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Container(
      decoration: BoxDecoration(
        color: b.surface,
        border: Border(top: BorderSide(color: b.border)),
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: ResponsiveCenter(
        maxWidth: kContentMaxWidth - 32,
        child: Row(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// 28 px tick box for selecting rows.
class SelectBox extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;

  const SelectBox({super.key, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Semantics(
      checked: selected,
      label: 'Select',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: selected ? b.brand : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? b.brand : b.border,
              width: 1.5,
            ),
          ),
          alignment: Alignment.center,
          child: selected
              ? AppIcon(
                  AppIcons.check,
                  size: 14,
                  color: b.onBrand,
                  strokeWidth: 2.2,
                )
              : null,
        ),
      ),
    );
  }
}

/// Amber note card ("View only…"): icon + rich text.
class NoteCard extends StatelessWidget {
  final String icon;
  final InlineSpan text;

  const NoteCard({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return AppCard(
      color: b.noteBg,
      borderColor: b.noteBorder,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIcon(icon, size: 18, color: b.badgeWaitText),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: b.font(size: 13, color: b.noteText),
                children: [text],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Date bar: ‹ · calendar + period text · › (Home, report view).
class PeriodBar extends StatelessWidget {
  final String text;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPick;

  const PeriodBar({
    super.key,
    required this.text,
    required this.onPrevious,
    required this.onNext,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    Widget arrow(String icon, String label, VoidCallback onTap) => Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 44,
          height: 38,
          child: Center(child: AppIcon(icon, size: 18, color: b.brand)),
        ),
      ),
    );
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: b.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: b.tint(0.2)),
      ),
      child: Row(
        children: [
          arrow(AppIcons.chevronLeft, 'Previous period', onPrevious),
          Expanded(
            child: InkWell(
              onTap: onPick,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(AppIcons.calendar, size: 18, color: b.brand),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        text,
                        maxLines: 1,
                        style: b.font(size: 14, weight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          arrow(AppIcons.chevronRight, 'Next period', onNext),
        ],
      ),
    );
  }
}
