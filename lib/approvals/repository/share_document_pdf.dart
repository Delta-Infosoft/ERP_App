// share_document_pdf.dart
// Gets the server's print of a document (`approvals/print`) and opens it in the
// phone's viewer, from where it can be printed or sent. The server can print only a document that has an approval.

import 'dart:io';

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/approvals/repository/approvals_repository.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

bool _printing = false;

/// Opens the PDF to be read; a phone with no PDF viewer gets the share sheet.
Future<void> shareDocumentPdf(
  String approvalRequestId,
  String number, {
  ApprovalsRepository? repository,
}) async {
  if (approvalRequestId.isEmpty || _printing) return;
  _printing = true;
  try {
    AppToast.show('Getting the PDF…');
    final res = await (repository ?? ApprovalsRepository()).printDocument(
      approvalRequestId,
    );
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
