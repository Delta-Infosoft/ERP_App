// view_pdf_button.dart — ported from the Denim app (PDF opens later).

import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class ViewPdfButton extends StatelessWidget {
  final String rptPath;
  final String title;
  final String dateRange;
  final Color themeColor;

  const ViewPdfButton({
    super.key,
    required this.rptPath,
    required this.title,
    required this.dateRange,
    required this.themeColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (rptPath.isNotEmpty) {
          AppToast.show('Bill PDF opens here');
        } else {
          Get.snackbar(
            "Info",
            "PDF path not available",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.blue.withOpacity(0.8),
            colorText: Colors.white,
          );
        }
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "View PDF",
            style: GoogleFonts.inter(
              color: Color(0xffBB0808),
              fontWeight: FontWeight.w400,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          SizedBox(width: 4),
          Icon(
            Icons.picture_as_pdf_rounded,
            color: Color(0xffBB0808),
            size: 16,
          ),
        ],
      ),
    );
  }
}
