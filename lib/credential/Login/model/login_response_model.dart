// login_response_model.dart

/// Answer of "Client URL": the client's server.
class ClientUrlResponseModel {
  final String url;

  ClientUrlResponseModel({required this.url});

  factory ClientUrlResponseModel.fromJson(Map<String, dynamic> json) =>
      ClientUrlResponseModel(url: json['url']?.toString().trim() ?? '');
}

class UserModel {
  final String id;
  final String name;
  final String userName;
  final String role;
  final String mobileNo;

  UserModel({
    required this.id,
    required this.name,
    required this.userName,
    required this.role,
    required this.mobileNo,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['userId']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    userName: json['userName']?.toString() ?? '',
    role: json['role']?.toString() ?? '',
    mobileNo: json['phone']?.toString() ?? '',
  );
}

class CompanyModel {
  final String id;
  final String name;

  CompanyModel({required this.id, required this.name});

  factory CompanyModel.fromJson(Map<String, dynamic> json) => CompanyModel(
    id: json['companyId']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
  );
}

/// Answer of "Sign in": a session, or [mfaStep] when the server asks for a second step.
class LoginResponseModel {
  final String token;
  final String expiresAt;
  final String mfaStep;
  final UserModel user;
  final List<CompanyModel> companies;

  // Second step
  final String pendingToken;
  final List<String> methods;
  final String whatsappTo;
  final bool whatsappAvailable;
  final bool recoveryAvailable;
  final String message;

  /// Sent once, after the second step is set up.
  final List<String> recoveryCodes;

  LoginResponseModel({
    required this.token,
    required this.expiresAt,
    required this.mfaStep,
    required this.user,
    required this.companies,
    this.pendingToken = '',
    this.methods = const [],
    this.whatsappTo = '',
    this.whatsappAvailable = false,
    this.recoveryAvailable = false,
    this.message = '',
    this.recoveryCodes = const [],
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      LoginResponseModel(
        token: json['token']?.toString() ?? '',
        expiresAt: json['expiresAt']?.toString() ?? '',
        mfaStep: json['mfaStep']?.toString() ?? '',
        user: UserModel.fromJson(
          Map<String, dynamic>.from(json['user'] as Map? ?? const {}),
        ),
        companies: [
          for (final c in json['companies'] as List? ?? const [])
            CompanyModel.fromJson(Map<String, dynamic>.from(c as Map)),
        ],
        pendingToken: json['pendingToken']?.toString() ?? '',
        methods: [for (final m in json['methods'] as List? ?? const []) '$m'],
        whatsappTo: json['whatsappTo']?.toString() ?? '',
        whatsappAvailable: json['whatsappAvailable'] == true,
        recoveryAvailable: json['recoveryAvailable'] == true,
        message: json['message']?.toString() ?? '',
        recoveryCodes: [
          for (final c in json['recoveryCodes'] as List? ?? const []) '$c',
        ],
      );
}

/// Answer of "Renew the token".
class RefreshResponseModel {
  final String token;
  final String expiresAt;

  RefreshResponseModel({required this.token, required this.expiresAt});

  factory RefreshResponseModel.fromJson(Map<String, dynamic> json) =>
      RefreshResponseModel(
        token: json['token']?.toString() ?? '',
        expiresAt: json['expiresAt']?.toString() ?? '',
      );
}

/// Answer of the two password calls: words to show.
class MessageResponseModel {
  final String message;

  MessageResponseModel({required this.message});

  factory MessageResponseModel.fromJson(Map<String, dynamic> json) =>
      MessageResponseModel(message: json['message']?.toString() ?? '');
}

/// A WhatsApp code was sent.
class CodeSentModel {
  final String codeId;
  final String sentTo;

  CodeSentModel({required this.codeId, required this.sentTo});

  factory CodeSentModel.fromJson(Map<String, dynamic> json) => CodeSentModel(
    codeId: json['codeId']?.toString() ?? '',
    sentTo: json['sentTo']?.toString() ?? '',
  );
}

/// What an authenticator app needs.
class TotpSetupModel {
  final String qr;
  final String manualKey;
  final String account;

  TotpSetupModel({
    required this.qr,
    required this.manualKey,
    required this.account,
  });

  factory TotpSetupModel.fromJson(Map<String, dynamic> json) => TotpSetupModel(
    qr: json['qr']?.toString() ?? '',
    manualKey: json['manualKey']?.toString() ?? '',
    account: json['account']?.toString() ?? '',
  );
}
