// open_bill.dart — a party's bill card opens the document behind it.

import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:erp_app/common/widget/open_document.dart';
import 'package:erp_app/receivables/model/receivables_model.dart';
import 'package:intl/intl.dart';

void openBill(ReceivableResult bill) {
  final date = DateTime.tryParse(bill.invoiceDate ?? '');
  openDocument(
    documentType: bill.documentType,
    documentId: bill.documentId,
    number: bill.invoiceNo ?? '',
    party: bill.partyName ?? '',
    date: date == null ? '' : DateFormat(PrefConfig.dateFormat).format(date),
    type: bill.type ?? '',
    amount: (bill.billAmount ?? 0).toFormattedCurrency(),
  );
}
