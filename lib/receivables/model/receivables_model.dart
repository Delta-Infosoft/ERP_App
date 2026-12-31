// receivables_model.dart — ported from the Denim app (used by Receivables and Payables).

class ReceivablesModel {
  String? status;
  String? message;
  List<ReceivableResult>? result;

  ReceivablesModel({this.status, this.message, this.result});

  ReceivablesModel.fromJson(Map<String, dynamic> json) {
    status = json['status']?.toString();
    message = json['message']?.toString();
    if (json['result'] != null && json['result'] is List) {
      result = <ReceivableResult>[];
      for (var v in (json['result'] as List)) {
        result!.add(ReceivableResult.fromJson(v));
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (result != null) {
      data['result'] = result!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  double get totalOutstanding {
    if (result == null) return 0.0;
    final Map<String, ReceivableResult> uniqueParties = {};
    for (var item in result!) {
      final name = item.partyName ?? "Unknown Party";
      if (uniqueParties.containsKey(name)) {
        var existing = uniqueParties[name]!;
        existing.pendingAmt =
            (existing.pendingAmt ?? 0.0) + (item.pendingAmt ?? 0.0);
      } else {
        uniqueParties[name] = ReceivableResult(
          partyName: item.partyName,
          pendingAmt: item.pendingAmt,
          unAppliedAmt: item.unAppliedAmt,
        );
      }
    }
    double total = 0.0;
    for (var item in uniqueParties.values) {
      total += item.outstandingAmt;
    }
    return total;
  }
}

class ReceivableResult {
  /// The server's id of the party, to fetch its open bills.
  String? partyId;
  String? partyName;
  String? type;
  String? invoiceNo;
  String? invoiceDate;
  double? billAmount;
  double? pendingAmt;
  String? dueOn;
  String? dueDays;

  /// Days since the bill date, which the age tabs go by (as on the web).
  String? ageDays;

  /// The part of the amount that falls due today, for the "Due Today" tab.
  double dueTodayAmt = 0;

  /// This entry as the "Due Today" tab counts it: only what is due today.
  ReceivableResult asDueToday() => ReceivableResult(
    partyId: partyId,
    partyName: partyName,
    type: type,
    invoiceNo: invoiceNo,
    invoiceDate: invoiceDate,
    billAmount: dueTodayAmt,
    pendingAmt: dueTodayAmt,
    dueOn: dueOn,
    dueDays: '0',
  )..dueTodayAmt = dueTodayAmt;
  String? dueDaysOnBill;
  double? recAmt;
  String? otherAdjustment;
  double? unAppliedAmt;

  /// The document behind the bill, when the server names one.
  String documentType = '';
  String documentId = '';

  ReceivableResult({
    this.partyId,
    this.partyName,
    this.type,
    this.invoiceNo,
    this.invoiceDate,
    this.billAmount,
    this.pendingAmt,
    this.dueOn,
    this.dueDays,
    this.ageDays,
    this.dueDaysOnBill,
    this.recAmt,
    this.otherAdjustment,
    this.unAppliedAmt,
    this.documentType = '',
    this.documentId = '',
  });

  ReceivableResult.fromJson(Map<String, dynamic> json) {
    final rawName = json['Name']?.toString() ?? "";
    partyName = rawName
        .replaceAll('u0026', '&')
        .replaceAll(r'\u0026', '&')
        .replaceAll(r'\\u0026', '&');
    type = json['Type']?.toString();
    invoiceNo = json['InvoiceNo']?.toString();
    invoiceDate = json['InvoiceDate']?.toString();
    billAmount = double.tryParse(json['BillAmount']?.toString() ?? "0") ?? 0.0;
    if (billAmount! < 0) billAmount = 0.0; // Remove minus amount from response
    pendingAmt = double.tryParse(json['PendingAmt']?.toString() ?? "0") ?? 0.0;
    if (pendingAmt! < 0) pendingAmt = 0.0; // Remove minus amount from response
    dueOn = json['DueOn']?.toString();
    dueDays = json['DueDays']?.toString();
    dueDaysOnBill = json['DueDaysOnBill']?.toString();
    recAmt = double.tryParse(json['RecAmt']?.toString() ?? "0") ?? 0.0;
    otherAdjustment = json['OtherAdjustment']?.toString();
    unAppliedAmt =
        double.tryParse(
          json['UnAppLiedAmt']?.toString() ??
              json['UnAppliedAmt']?.toString() ??
              "0",
        ) ??
        0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Name'] = partyName;
    data['Type'] = type;
    data['InvoiceNo'] = invoiceNo;
    data['InvoiceDate'] = invoiceDate;
    data['BillAmount'] = billAmount;
    data['PendingAmt'] = pendingAmt;
    data['DueOn'] = dueOn;
    data['DueDays'] = dueDays;
    data['DueDaysOnBill'] = dueDaysOnBill;
    data['RecAmt'] = recAmt;
    data['OtherAdjustment'] = otherAdjustment;
    data['UnAppliedAmt'] = unAppliedAmt;
    return data;
  }

  // Outstanding amount formula = pendingAmt - unAppliedAmt (absolute value)
  double get outstandingAmt {
    final pending = pendingAmt ?? 0.0;
    final unApplied = (unAppliedAmt ?? 0.0).abs();
    return pending - unApplied;
  }
}
