// share_document_pdf.dart
// Gets the server's print of a document and opens it in the phone's viewer, from
// where it can be printed or sent. `documents/print` prints any document; a server
// without it prints only a document that has an approval (`approvals/print`).

import 'dart:io';
import 'dart:typed_data';

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/approvals/repository/approvals_repository.dart';
import 'package:erp_app/bill_detail/repository/bill_detail_repository.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_loader.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/scope/repository/scope_repository.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

bool _printing = false;

typedef _Print = ({Uint8List? pdf, String html});

/// Prints an approval's document.
Future<void> shareDocumentPdf(
  String approvalRequestId,
  String number, {
  ApprovalsRepository? repository,
}) async {
  if (approvalRequestId.isEmpty) return;
  await _open(
    number,
    () =>
        (repository ?? ApprovalsRepository()).printDocument(approvalRequestId),
  );
}

/// Prints any document. An older server has no such call: an approval's document
/// is then printed through the approval.
Future<void> shareAnyDocumentPdf({
  required String regType,
  required String documentId,
  required String number,
  String approvalRequestId = '',
  BillDetailRepository? repository,
}) async {
  if (ScopeRepository.documentPrintMissing) {
    return shareDocumentPdf(approvalRequestId, number);
  }
  await _open(number, () async {
    try {
      return await (repository ?? BillDetailRepository()).printDocument(
        regType: regType,
        documentId: documentId,
      );
    } on ApiException catch (e) {
      if (e.status != 404) rethrow;
      ScopeRepository.documentPrintMissing = true;
      if (approvalRequestId.isEmpty) {
        throw ApiException('Your server cannot print this document yet.');
      }
      return ApprovalsRepository().printDocument(approvalRequestId);
    }
  });
}

/// Opens the PDF to be read; a phone with no PDF viewer gets the share sheet.
Future<void> _open(String number, Future<_Print> Function() fetch) async {
  if (_printing) return;
  _printing = true;
  try {
    final res = await withLoader(fetch, text: 'Getting the PDF…');
    final name = number.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '-');
    final file = '${name.isEmpty ? 'document' : name}.pdf';
    final pdf = res.pdf;
    if (pdf != null) {
      final saved = File('${(await getTemporaryDirectory()).path}/$file');
      await saved.writeAsBytes(pdf);
      final opened = await OpenFilex.open(saved.path);
      if (opened.type != ResultType.done) {
        await Printing.sharePdf(bytes: pdf, filename: file);
      }
    } else {
      await Printing.layoutPdf(
        name: file,
        // The package's one way to print HTML.
        // ignore: deprecated_member_use
        onLayout: (format) =>
            Printing.convertHtml(format: format, html: res.html),
      );
    }
  } catch (e, s) {
    if (e is! ApiException) {
      AppErrorReporter.report(e, s, reason: 'Print failed: $e');
    }
    AppToast.show(
      e is ApiException ? e.message : 'Could not print document.',
      kind: ToastKind.bad,
    );
  } finally {
    _printing = false;
  }
}
