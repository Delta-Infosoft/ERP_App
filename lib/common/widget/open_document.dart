// open_document.dart — a bill or voucher card opens the document behind it.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/bill_detail/view/bill_detail_screen.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/common/widget/light_scope.dart';

/// [documentType] and [documentId] are the server's `open` link; [date] and
/// [amount] are already formatted for the header.
void openDocument({
  required String documentType,
  required String documentId,
  String number = '',
  String party = '',
  String date = '',
  String type = '',
  String amount = '',
}) {
  // Opening balances and the like have no document to show.
  if (documentId.isEmpty || documentType.isEmpty) {
    AppToast.show('This entry has no bill to open');
    return;
  }
  toLight(
    () => BillDetailScreen(
      billNo: number,
      partyName: party,
      date: date,
      voucherType: type,
      netAmount: amount,
      themeColor: kBrandColor,
      transactionId: documentId,
      regType: documentType,
    ),
  );
}
