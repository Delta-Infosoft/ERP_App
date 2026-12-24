// skeleton_widget.dart — ported from the Denim app.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────
//  Core shimmer painter — sweeps a gradient left→right forever
// ─────────────────────────────────────────────────────────────
class _ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;
  const _ShimmerBox({
    required this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1200),
    )..repeat();
    _anim = Tween<double>(
      begin: -2,
      end: 2,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOutSine));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              begin: Alignment(_anim.value - 1, 0),
              end: Alignment(_anim.value + 1, 0),
              colors: [
                AppBrand.of(context).fieldFill,
                AppBrand.of(context).border,
                AppBrand.of(context).inputBorder,
                AppBrand.of(context).border,
                AppBrand.of(context).fieldFill,
              ],
              stops: [0.0, 0.25, 0.5, 0.75, 1.0],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Public helpers
// ─────────────────────────────────────────────────────────────

/// A single shimmer block — drop-in replacement for plain grey rectangles.
class SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;

  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  @override
  Widget build(BuildContext context) =>
      _ShimmerBox(width: width, height: height, borderRadius: borderRadius);
}

/// YouTube-style list-item skeleton row (icon + two text lines + amount pill).
class SkeletonListItem extends StatelessWidget {
  const SkeletonListItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppBrand.of(context).surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon placeholder
          _ShimmerBox(
            width: 48,
            height: 48,
            borderRadius: BorderRadius.circular(14),
          ),
          SizedBox(width: 14),
          // Text lines
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(
                  width: double.infinity,
                  height: 14,
                  borderRadius: BorderRadius.circular(6),
                ),
                SizedBox(height: 8),
                _ShimmerBox(
                  width: 120,
                  height: 11,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            ),
          ),
          SizedBox(width: 16),
          // Amount pill
          _ShimmerBox(
            width: 72,
            height: 18,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      ),
    );
  }
}

/// Skeleton for the Bill tab — includes two sub-lines (name + date/code).
class SkeletonBillItem extends StatelessWidget {
  const SkeletonBillItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppBrand.of(context).surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ShimmerBox(
            width: 48,
            height: 48,
            borderRadius: BorderRadius.circular(14),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(
                  width: double.infinity,
                  height: 14,
                  borderRadius: BorderRadius.circular(6),
                ),
                SizedBox(height: 6),
                _ShimmerBox(
                  width: 160,
                  height: 11,
                  borderRadius: BorderRadius.circular(6),
                ),
                SizedBox(height: 10),
                _ShimmerBox(
                  width: 80,
                  height: 20,
                  borderRadius: BorderRadius.circular(8),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _ShimmerBox(
                width: 80,
                height: 18,
                borderRadius: BorderRadius.circular(6),
              ),
              SizedBox(height: 6),
              _ShimmerBox(
                width: 24,
                height: 11,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A skeleton for the graph/chart area.
class SkeletonGraph extends StatelessWidget {
  final double height;
  const SkeletonGraph({super.key, this.height = 300});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(7, (i) {
          // Vary heights to mimic real chart bars
          final barHeights = [0.45, 0.8, 0.55, 1.0, 0.65, 0.4, 0.75];
          final barH = (height - 32) * barHeights[i % barHeights.length];
          return _ShimmerBox(
            width: 28,
            height: barH,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
          );
        }),
      ),
    );
  }
}

/// Skeleton for the Ledger tab — matches the ledger report layout.
class SkeletonLedgerItem extends StatelessWidget {
  const SkeletonLedgerItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppBrand.of(context).surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Ref Display
              _ShimmerBox(
                width: 100,
                height: 14,
                borderRadius: BorderRadius.circular(6),
              ),
              // Amount
              _ShimmerBox(
                width: 80,
                height: 17,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          ),
          SizedBox(height: 8),
          // Narration
          _ShimmerBox(
            width: double.infinity,
            height: 14,
            borderRadius: BorderRadius.circular(6),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              // Date
              _ShimmerBox(
                width: 70,
                height: 11,
                borderRadius: BorderRadius.circular(4),
              ),
              SizedBox(width: 8),
              // Type
              _ShimmerBox(
                width: 60,
                height: 11,
                borderRadius: BorderRadius.circular(4),
              ),
              Spacer(),
              // PDF Icon
              _ShimmerBox(
                width: 24,
                height: 24,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Full list skeleton — renders [count] skeleton items.
class SkeletonListView extends StatelessWidget {
  final int count;
  final Widget Function() itemBuilder;

  const SkeletonListView({
    super.key,
    this.count = 8,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.all(16),
      physics: NeverScrollableScrollPhysics(),
      itemCount: count,
      itemBuilder: (_, _) => itemBuilder(),
    );
  }
}

/// Skeleton for the Voucher list item — matches the layout of Voucher items in VoucherScreen.
class SkeletonVoucherItem extends StatelessWidget {
  const SkeletonVoucherItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppBrand.of(context).surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _ShimmerBox(
                    width: 70,
                    height: 17,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  SizedBox(width: 10),
                  _ShimmerBox(
                    width: 65,
                    height: 13,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
              _ShimmerBox(
                width: 80,
                height: 16,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ShimmerBox(
                  width: double.infinity,
                  height: 15,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              SizedBox(width: 12),
              _ShimmerBox(
                width: 30,
                height: 30,
                borderRadius: BorderRadius.circular(15),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
