// customer_model.dart — ported from the Denim app (party list for the dropdown).

class CustomerModel {
  String? status;
  String? message;
  List<CustomerResult>? result;

  CustomerModel({this.status, this.message, this.result});

  CustomerModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['result'] != null) {
      result = <CustomerResult>[];
      json['result'].forEach((v) {
        result!.add(CustomerResult.fromJson(v));
      });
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
}

class CustomerResult {
  String? lgrId;
  String? name;
  String? alias;
  String? grpName;
  String? parentGrp;
  String? closingBalance;
  String? drCr;

  CustomerResult({
    this.lgrId,
    this.name,
    this.alias,
    this.grpName,
    this.parentGrp,
    this.closingBalance,
    this.drCr,
  });

  CustomerResult.fromJson(Map<String, dynamic> json) {
    lgrId = json['LgrId'];
    final rawName = json['Name']?.toString() ?? '';
    name = rawName
        .replaceAll('u0026', '&')
        .replaceAll(r'\u0026', '&')
        .replaceAll(r'\\u0026', '&');
    alias = json['Alias'];
    grpName = json['GrpName'];
    parentGrp = json['ParentGrp'];
    closingBalance = json['ClosingBalance']?.toString();
    drCr = json['DrCr'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['LgrId'] = lgrId;
    data['Name'] = name;
    data['Alias'] = alias;
    data['GrpName'] = grpName;
    data['ParentGrp'] = parentGrp;
    data['ClosingBalance'] = closingBalance;
    data['DrCr'] = drCr;
    return data;
  }
}
