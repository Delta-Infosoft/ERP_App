// approval_timeline.dart
// Vertical approval trail on the detail screen: "Created by …", then "Pending with you" or
// "Approved / Rejected by …" with the remark.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:flutter/material.dart';

class TimelineStep {
  final String title;
  final String sub;
  final Color color;

  const TimelineStep({
    required this.title,
    required this.sub,
    required this.color,
  });
}

class ApprovalTimeline extends StatelessWidget {
  final List<TimelineStep> steps;

  const ApprovalTimeline({super.key, required this.steps});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < steps.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          color: steps[i].color,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            color: b.border,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i < steps.length - 1 ? 14 : 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            steps[i].title,
                            style: b.font(size: 14, weight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            steps[i].sub,
                            style: b.font(size: 12, color: b.textMuted),
                          ),
                        ],
                      ),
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
