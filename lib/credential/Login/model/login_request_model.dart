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
