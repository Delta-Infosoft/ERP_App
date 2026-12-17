// login_request_model.dart

/// "Client URL": the directory finds the client's server by this name.
class ClientUrlRequestModel {
  final String clientName;

  ClientUrlRequestModel({required this.clientName});

  Map<String, dynamic> toJson() => {'clientName': clientName};
}

/// This phone, as the server's administrators see it.
class DeviceModel {
  final String id;
  final String name;
  final String platform;
  final String appVersion;

  DeviceModel({
    required this.id,
    required this.name,
    required this.platform,
    required this.appVersion,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'platform': platform,
    'appVersion': appVersion,
  };
}

class LoginRequestModel {
  final String userName;
  final String password;
  final DeviceModel device;

  LoginRequestModel({
    required this.userName,
    required this.password,
    required this.device,
  });

  Map<String, dynamic> toJson() => {
    'userName': userName,
    'password': password,
    'device': device.toJson(),
  };
}

/// "E-mail a reset code".
class ForgotPasswordRequestModel {
  final String userName;

  ForgotPasswordRequestModel({required this.userName});

  Map<String, dynamic> toJson() => {'userName': userName};
}

/// "Set a new password with the code".
class ResetPasswordRequestModel {
  final String userName;
  final String otp;
  final String password;

  ResetPasswordRequestModel({
    required this.userName,
    required this.otp,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
    'userName': userName,
    'otp': otp,
    'password': password,
  };
}

/// "Check the code": [method] is totp, whatsapp or recovery.
class MfaVerifyRequestModel {
  final String pendingToken;
  final String method;
  final String code;

  /// From "Send a WhatsApp code"; WhatsApp only.
  final String codeId;
  final DeviceModel device;

  MfaVerifyRequestModel({
    required this.pendingToken,
    required this.method,
    required this.code,
    required this.device,
    this.codeId = '',
  });

  Map<String, dynamic> toJson() => {
    'pendingToken': pendingToken,
    'method': method,
    'code': code,
    if (codeId.isNotEmpty) 'codeId': codeId,
    'device': device.toJson(),
  };
}

/// "Set up the second step": [action] is totp-start, totp-confirm,
/// whatsapp-start or whatsapp-confirm.
class MfaSetupRequestModel {
  final String pendingToken;
  final String action;
  final String code;
  final String codeId;
  final DeviceModel device;

  MfaSetupRequestModel({
    required this.pendingToken,
    required this.action,
    required this.device,
    this.code = '',
    this.codeId = '',
  });

  Map<String, dynamic> toJson() => {
    'pendingToken': pendingToken,
    'action': action,
    if (code.isNotEmpty) 'code': code,
    if (codeId.isNotEmpty) 'codeId': codeId,
    'device': device.toJson(),
  };
}
