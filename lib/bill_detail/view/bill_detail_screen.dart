// ignore_for_file: dead_code, dead_null_aware_expression
// bill_detail_screen.dart — the Denim app's Bill detail screen (colours follow the theme, static data).

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_features.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/approvals/model/approval_hub_model.dart';
import 'package:erp_app/approvals/repository/share_document_pdf.dart';
import 'package:erp_app/approvals/viewmodel/approval_list_viewmodel.dart';
import 'package:erp_app/bill_detail/repository/bill_detail_repository.dart';
import 'package:erp_app/scope/repository/scope_repository.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:flutter/services.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:erp_app/bill_detail/model/bill_detail_item_model.dart';
import 'package:erp_app/common/utils/number_extension.dart';

// ─────────────────────────────────────────────────────────────────────────────
// BillDetailScreen – fetches real line-item details from monthWiseRegisterRptURL
// using type=Details, RegType (SalesOrder / PurchaseOrder) and TransactionId.
// ─────────────────────────────────────────────────────────────────────────────

class BillDetailScreen extends StatefulWidget {
  final String billNo;
  final String partyName;
  final String date;
  final String voucherType;
  final String netAmount;
  final Color themeColor;

  /// Parameters needed to call the Details API
  final String transactionId;
  final String fromDate;
  final String toDate;
  final String userId;
  final String regType; // "SalesOrder" or "PurchaseOrder"
  final String rptPath; // PDF report path fallback from bill list
  final BillDetailRepository? repository;

  const BillDetailScreen({
    super.key,
    required this.billNo,
    required this.partyName,
    required this.date,
    required this.voucherType,
    required this.netAmount,
    required this.themeColor,
    this.transactionId = '',
    this.fromDate = '',
    this.toDate = '',
    this.userId = '',
    this.regType = 'SalesOrder',
    this.rptPath = '',
    this.repository,
  });

  @override
  State<BillDetailScreen> createState() => _BillDetailScreenState();
}

class _BillDetailScreenState extends State<BillDetailScreen> {
  List<BillDetailItemModel> _items = [];
  bool _isLoading = true;
  String? _error;

  static Color get _gradientStart => kBrandColor;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    if (widget.transactionId.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final data = await (widget.repository ?? BillDetailRepository())
          .getDetails(
            regType: widget.regType,
            transactionId: widget.transactionId,
            fromDate: widget.fromDate,
            toDate: widget.toDate,
            userId: widget.userId,
          );
      {
        if (data['status'] == '200' && data['result'] != null) {
          if (data['result'].isNotEmpty) {
            debugPrint(
              'BillDetailScreen First Parsed Item: ${data['result'][0]}',
            );
          }
          final items = List<BillDetailItemModel>.from(
            data['result'].map((item) => BillDetailItemModel.fromJson(item)),
          );
          setState(() {
            _items = items;
            _documentTotal = double.tryParse('${data['total']}');
            _amountLabel = data['amountLabel']?.toString() ?? 'Taxable';
            _readLinks(data);
            _serverTotals = [
              for (final t in data['totals'] as List? ?? const [])
                if (t is Map && double.tryParse('${t['value']}') != null)
                  (
                    label: '${t['label']}',
                    value: double.parse('${t['value']}'),
                    strong: t['strong'] == true,
                  ),
            ];
            _isLoading = false;
          });
          return;
        }
      }
      setState(() {
        _isLoading = false;
        _error = 'No details found for this bill.';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to load details: $e';
      });
    }
  }

  Future<void> _openBillPdf() async {
    await shareAnyDocumentPdf(
      regType: widget.regType,
      documentId: widget.transactionId,
      number: widget.billNo,
      approvalRequestId: _approvalId,
      repository: widget.repository,
    );
    // The button goes if the server turned out not to print this document.
    if (mounted) setState(() {});
  }

  /// Any document that opened; on an older server only one with an approval.
  bool get _canPrint =>
      _approvalId.isNotEmpty ||
      (!ScopeRepository.documentPrintMissing &&
          widget.transactionId.isNotEmpty &&
          !_isLoading &&
          _error == null);

  void _openItemPdf(BillDetailItemModel item) {
    var url = item.rptPathDecoded.trim();
    if (url.isEmpty) {
      Get.snackbar(
        'No Report',
        'Report not available for this item.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black87,
        colorText: Colors.white,
      );
      return;
    }
    if ((url.toLowerCase().contains('crviewer.aspx') ||
            url.toLowerCase().contains('prnt') ||
            url.toLowerCase().contains('print')) &&
        !url.toLowerCase().contains('reportprinttype')) {
      url += '&ReportPrintType=PDF';
    }
    AppToast.show('Item PDF opens here');
  }

  // ── Totals ────────────────────────────────────────────────────────────────
  /// As the server states it; null when only the lines can say.
  double? _documentTotal;
  String _amountLabel = 'Taxable';
  List<({String label, double value, bool strong})> _serverTotals = [];

  Iterable<BillDetailItemModel> get _counted =>
      _items.where((i) => !i.creditSide);
  double get _grossTotal =>
      _documentTotal ??
      _counted.fold(0, (s, i) => s + (double.tryParse(i.netAmt) ?? 0));
  double get _netTotal =>
      _counted.fold(0, (s, i) => s + (double.tryParse(i.taxableValue) ?? 0));
  double get _sgstTotal =>
      _counted.fold(0, (s, i) => s + (double.tryParse(i.sgstAmt) ?? 0));
  double get _cgstTotal =>
      _counted.fold(0, (s, i) => s + (double.tryParse(i.cgstAmt) ?? 0));
  double get _igstTotal =>
      _counted.fold(0, (s, i) => s + (double.tryParse(i.igstAmt) ?? 0));

  static String _format(double amt) {
    return amt.toFormattedCurrency();
  }

  @override
  Widget build(BuildContext context) {
    return denimTextTheme(
      context,
      Scaffold(
        backgroundColor: Color(0xFFF9FAFE),
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(),
        body: Column(
          children: [
            SizedBox(
              height: MediaQuery.of(context).padding.top + kToolbarHeight + 32,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                bottom: true,
                child: _isLoading
                    ? _buildLoader()
                    : (_error != null && _items.isEmpty)
                    ? _buildErrorState()
                    : _buildContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── AppBar — only PDF icon ────────────────────────────────────────────────
  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: kToolbarHeight + 16,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      flexibleSpace: Container(
        decoration: BoxDecoration(
          color: kBrandColor.withOpacity(0.10),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(28),
            bottomRight: Radius.circular(28),
          ),
        ),
      ),
      leading: Center(
        child: GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(Icons.arrow_back_rounded, color: kBrandColor, size: 20),
          ),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.only(right: 32.0),
            child: TextScroll(
              "${widget.partyName}    ",
              style: appTextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: 0.2,
              ),
              mode: TextScrollMode.endless,
              velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
              delayBefore: Duration(milliseconds: 500),
              pauseBetween: Duration(milliseconds: 1000),
            ),
          ),
          Text(
            widget.date,
            style: appTextStyle(
              color: Color(0xFF64748B),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      actions: [
        if (_canPrint) _appBarPdfButton(),
        SizedBox(width: 8),
      ],
    );
  }

  Widget _appBarPdfButton() {
    return GestureDetector(
      onTap: _openBillPdf,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(Icons.picture_as_pdf_rounded, color: kBrandColor, size: 20),
      ),
    );
  }

  // ── Loading / Error ───────────────────────────────────────────────────────
  Widget _buildLoader() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: widget.themeColor),
          SizedBox(height: 16),
          Text(
            'Loading bill details…',
            style: appTextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: Colors.grey[300],
            ),
            SizedBox(height: 16),
            Text(
              _error ?? 'No details found.',
              textAlign: TextAlign.center,
              style: appTextStyle(color: Colors.grey[500], fontSize: 15),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _fetchDetails,
              icon: Icon(Icons.refresh),
              label: Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _gradientStart,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Main content ──────────────────────────────────────────────────────────
  Widget _buildContent() {
    return SingleChildScrollView(
      physics: ClampingScrollPhysics(),
      padding: EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Details'),
          _detailsCard(),
          _sectionHeader('Items'),
          if (_items.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'No items found.',
                style: appTextStyle(color: Colors.grey[500]),
              ),
            )
          else
            ..._items.map(_itemCard),
          _sectionHeader('Totals'),
          _totalsCard(),
          if (_settled.isNotEmpty) ...[
            _sectionHeader('Bill-wise allocation'),
            _allocationCard(),
          ],
          if (_attachments.isNotEmpty) ...[
            _sectionHeader('Attachments'),
            _attachmentsCard(),
          ],
          if (_approvalId.isNotEmpty) _openApprovalCard(),
        ],
      ),
    );
  }

  // ── Allocation, attachments, approval ─────────────────────────────────────
  List<Map<String, dynamic>> _settled = [];
  String _settledTotal = '';
  List<Map<String, dynamic>> _attachments = [];
  String _approvalId = '';

  /// The attachment being downloaded; empty when none is.
  String _opening = '';

  void _readLinks(Map<String, dynamic> data) {
    final settlements = data['settlements'];
    final rows = settlements is Map ? settlements['rows'] as List? : null;
    _settled = [
      for (final r in rows ?? const [])
        if (r is Map) Map<String, dynamic>.from(r),
    ];
    _settledTotal = settlements is Map ? '${settlements['total'] ?? ''}' : '';
    _attachments = [
      for (final a in data['attachments'] as List? ?? const [])
        if (a is Map) Map<String, dynamic>.from(a),
    ];
    final approval = data['approval'];
    _approvalId = approval is Map
        ? approval['approvalRequestId']?.toString() ?? ''
        : '';
  }

  static String _money(Object? value) {
    final amount = double.tryParse('$value');
    return amount == null ? '-' : '₹ ${_format(amount)}';
  }

  static String _day(Object? value) {
    final date = DateTime.tryParse('${value ?? ''}');
    return date == null ? '' : DateFormat('dd-MMM-yyyy').format(date);
  }

  static String _size(Object? value) {
    final bytes = int.tryParse('${value ?? ''}');
    if (bytes == null) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// A name, a line under it and something on the right.
  Widget _linkRow(String title, String subtitle, Widget end) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: appTextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: appTextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                  ),
              ],
            ),
          ),
          SizedBox(width: 12),
          end,
        ],
      ),
    );
  }

  Widget _amountText(Object? value) => Text(
    _money(value),
    style: appTextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: Color(0xFF111827),
    ),
  );

  Widget _allocationCard() {
    return _card(
      child: Column(
        children: [
          for (final r in _settled)
            _linkRow(
              '${r['number'] ?? r['documentType'] ?? ''}',
              [
                '${r['documentType'] ?? ''}',
                _day(r['date']),
              ].where((s) => s.isNotEmpty).join(' · '),
              _amountText(r['amount']),
            ),
          Divider(height: 16, thickness: 0.6, color: Color(0xFFE5E7EB)),
          _linkRow('Total', '', _amountText(_settledTotal)),
        ],
      ),
    );
  }

  Widget _attachmentsCard() {
    return _card(
      child: Column(
        children: [
          for (final a in _attachments)
            InkWell(
              onTap: () => _openAttachment('${a['attachmentId'] ?? ''}'),
              child: _linkRow(
                '${a['name'] ?? 'File'}',
                [
                  _size(a['size']),
                  '${a['uploadedBy'] ?? ''}',
                ].where((s) => s.isNotEmpty).join(' · '),
                _opening == '${a['attachmentId']}'
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.attach_file_rounded, color: kBrandColor),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openAttachment(String attachmentId) async {
    if (attachmentId.isEmpty || _opening.isNotEmpty) return;
    setState(() => _opening = attachmentId);
    try {
      final path = await (widget.repository ?? BillDetailRepository())
          .downloadAttachment(
            documentType: widget.regType,
            documentId: widget.transactionId,
            attachmentId: attachmentId,
          );
      final opened = await OpenFilex.open(path);
      if (opened.type != ResultType.done) {
        AppToast.show(
          'No app on this phone can open this file',
          kind: ToastKind.bad,
        );
      }
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Attachment failed: $e');
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not open the file.',
        kind: ToastKind.bad,
      );
    } finally {
      if (mounted) setState(() => _opening = '');
    }
  }

  Widget _openApprovalCard() {
    return Padding(
      padding: EdgeInsets.only(top: 20),
      child: InkWell(
        onTap: _openApproval,
        child: _card(
          child: _linkRow(
            'Open approval',
            '',
            Icon(Icons.chevron_right_rounded, color: kBrandColor),
          ),
        ),
      ),
    );
  }

  Future<void> _openApproval() async {
    final type = BillDetailRepository.documentType(widget.regType);
    final code = ApprovalTypeModel.codeForEntity(type);
    // The approval screen works through its type's view model; make one for
    // this request if none is open. What may be done comes from its details.
    final made = !Get.isRegistered<ApprovalListViewModel>(tag: code);
    if (made) {
      Get.put(
        ApprovalListViewModel(
          code: code,
          entityType: type,
          canApprove: false,
          loadList: false,
        ),
        tag: code,
      );
    }
    await Get.toNamed(
      AppRoutes.approvalDetail,
      arguments: {'code': code, 'id': _approvalId},
    );
    // It knows no list and no rights: the Approvals tab must not reuse it.
    if (made) await Get.delete<ApprovalListViewModel>(tag: code);
  }

  // ── Section header ────────────────────────────────────────────────────────
  Widget _sectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        title,
        style: appTextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Color(0xFF6B7280),
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  // ── Details card ──────────────────────────────────────────────────────────
  Widget _detailsCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  widget.partyName,
                  style: appTextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: kBrandColor,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(0xFFF0F0FA),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Color(0xFFD0D6FF)),
                ),
                child: Text(
                  widget.voucherType,
                  style: appTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: kBrandColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 16,
                color: Color(0xFF9CA3AF),
              ),
              SizedBox(width: 6),
              Text(
                widget.date,
                style: appTextStyle(
                  fontSize: 15,
                  color: Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 16),
              Icon(
                Icons.receipt_long_rounded,
                size: 16,
                color: Color(0xFF9CA3AF),
              ),
              SizedBox(width: 6),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: 32.0),
                  child: TextScroll(
                    'Bill # ${widget.billNo}'
                    "    ",
                    style: appTextStyle(
                      fontSize: 15,
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                    mode: TextScrollMode.endless,
                    velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                    delayBefore: Duration(milliseconds: 500),
                    pauseBetween: Duration(milliseconds: 1000),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Single line-item card with PDF icon ───────────────────────────────────
  Widget _itemCard(BillDetailItemModel item) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Item name row + amount and PDF button below it
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Item name
              Expanded(
                child: SizedBox(
                  height: 24,
                  child: TextScroll(
                    "${item.itemName ?? ''}    ",
                    mode: TextScrollMode.endless,
                    velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                    delayBefore: Duration(milliseconds: 1000),
                    pauseBetween: Duration(milliseconds: 2000),
                    style: appTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: kBrandColor,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 14),
              // Net amount and PDF button below it
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹ ${item.formattedNetAmt}',
                    style: appTextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                    ),
                  ),
                  SizedBox(height: 8),
                  if (kPdfReady)
                    GestureDetector(
                      onTap: () => _openItemPdf(item),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: item.hasRptPath
                              ? Color(0xFFEEF2FF)
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.picture_as_pdf_rounded,
                          size: 20,
                          color: item.hasRptPath
                              ? kBrandColor
                              : Colors.grey[400],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10),
          Divider(height: 1, thickness: 0.6, color: Color(0xFFE5E7EB)),
          SizedBox(height: 10),
          // Info rows (takes full width since PDF button is moved to top)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.side.isEmpty) ...[
                _infoRow('Qty', item.formattedQty),
                _infoRow(
                  'Rate',
                  _perUnit(item.formattedRate, item.umSymbolPri),
                ),
                _infoRow('Discount(%)', item.formattedDiscount),
                _infoRow(
                  'Gr. Rate',
                  _perUnit(item.formattedGRate, item.umSymbolPri),
                ),
              ],
              _infoRow(
                item.side.isEmpty ? _amountLabel : item.side,
                '₹ ${item.formattedTaxableValue}',
              ),
              if ((double.tryParse(item.cgstAmt) ?? 0) != 0)
                _infoRow('CGST', '₹ ${item.formattedCgst}'),
              if ((double.tryParse(item.sgstAmt) ?? 0) != 0)
                _infoRow('SGST', '₹ ${item.formattedSgst}'),
              if ((double.tryParse(item.igstAmt) ?? 0) != 0)
                _infoRow('IGST', '₹ ${item.formattedIgst}'),
            ],
          ),
          if (item.description.isNotEmpty) ...[
            SizedBox(height: 8),
            Divider(height: 1, thickness: 0.6, color: Color(0xFFE5E7EB)),
            SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Description: ',
                  style: appTextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: 32.0),
                    child: TextScroll(
                      "${item.description}    ",
                      style: appTextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF6B7280),
                      ),
                      mode: TextScrollMode.endless,
                      velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                      delayBefore: Duration(milliseconds: 500),
                      pauseBetween: Duration(milliseconds: 1000),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// A line without a unit shows the rate alone.
  String _perUnit(String rate, String unit) =>
      unit.isEmpty ? '₹ $rate' : '₹ $rate/$unit';

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: appTextStyle(
                fontSize: 15,
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            ': ',
            style: appTextStyle(fontSize: 15, color: Color(0xFF9CA3AF)),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: 32.0),
              child: TextScroll(
                "$value    ",
                style: appTextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
                mode: TextScrollMode.endless,
                velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                delayBefore: Duration(milliseconds: 500),
                pauseBetween: Duration(milliseconds: 1000),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Totals card ───────────────────────────────────────────────────────────
  Widget _totalsCard() {
    // A foot without a grand total (a voucher's TDS) is not the whole answer.
    if (_serverTotals.any((t) => t.strong)) {
      return _card(
        child: Column(
          children: [
            for (final (i, t) in _serverTotals.indexed) ...[
              if (i > 0) const Divider(height: 20),
              _totalRow(
                t.label,
                '${t.value < 0 ? '- ' : ''}${_format(t.value)}',
                isBold: t.strong,
              ),
            ],
          ],
        ),
      );
    }

    final bool hasItems = _items.isNotEmpty;

    final grossTotal = hasItems
        ? _grossTotal
        : (() {
            try {
              return double.tryParse(
                    widget.netAmount
                        .replaceAll(',', '')
                        .replaceAll('₹', '')
                        .trim(),
                  ) ??
                  0.0;
            } catch (_) {
              return 0.0;
            }
          })();
    final netTotal = hasItems ? _netTotal : grossTotal / 1.18;
    final sgst = hasItems ? _sgstTotal : netTotal * 0.09;
    final cgst = hasItems ? _cgstTotal : netTotal * 0.09;
    final igst = hasItems ? _igstTotal : 0.0;

    return _card(
      child: Column(
        children: [
          _totalRow('Net Amount', _format(netTotal), isBold: true),
          if (sgst > 0) ...[
            Divider(height: 16, thickness: 0.6, color: Color(0xFFE5E7EB)),
            _totalRow('SGST', _format(sgst), isBold: false),
          ],
          if (cgst > 0) ...[
            Divider(height: 16, thickness: 0.6, color: Color(0xFFE5E7EB)),
            _totalRow('CGST', _format(cgst), isBold: false),
          ],
          if (igst > 0) ...[
            Divider(height: 16, thickness: 0.6, color: Color(0xFFE5E7EB)),
            _totalRow('IGST', _format(igst), isBold: false),
          ],
          Divider(height: 16, thickness: 0.6, color: Color(0xFFE5E7EB)),
          _totalRow('Gross Total', _format(grossTotal), isBold: true),
        ],
      ),
    );
  }

  Widget _totalRow(String label, String value, {required bool isBold}) {
    final textColor = isBold ? Color(0xFF000000) : Color(0xFF8E8E93);
    final textWeight = isBold ? FontWeight.bold : FontWeight.w500;
    final fontSize = isBold ? 18.0 : 16.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: appTextStyle(
            fontSize: fontSize,
            fontWeight: textWeight,
            color: textColor,
          ),
        ),
        Text(
          '₹ $value',
          style: appTextStyle(
            fontSize: fontSize,
            fontWeight: textWeight,
            color: textColor,
          ),
        ),
      ],
    );
  }

  // ── Generic white card wrapper ────────────────────────────────────────────
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
