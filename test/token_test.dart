import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _signIn() => PrefConfig.saveLoginSession(
  token: 'abc',
  expiresAt: '2026-12-24T10:00:00Z',
  userId: '1',
  userName: 'asha',
  displayName: 'Asha',
  role: 'Store',
  mobileNo: '',
  companyName: 'Acme Ltd',
  finYearName: '',
);

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await PrefConfig.init();
  });

  test('the token is kept in secure storage only', () async {
    await _signIn();
    expect(PrefConfig.prefs.getString('token'), isNull);
    expect(await const FlutterSecureStorage().read(key: 'token'), 'abc');

    // Next app start.
    await PrefConfig.init();
    expect(PrefConfig.token, 'abc');
    expect(PrefConfig.isLoggedIn, isTrue);
    expect(PrefConfig.tokenExpiresAt, DateTime.utc(2026, 12, 24, 10));
  });

  test('sign-out removes the token', () async {
    await _signIn();
    await PrefConfig.clearSession();
    expect(PrefConfig.token, '');
    expect(PrefConfig.isLoggedIn, isFalse);
    expect(await const FlutterSecureStorage().read(key: 'token'), isNull);
  });

  test('an old unprotected token is removed and not used', () async {
    SharedPreferences.setMockInitialValues({
      'isLoggedIn': true,
      'token': 'old',
    });
    await PrefConfig.init();
    expect(PrefConfig.prefs.getString('token'), isNull);
    expect(PrefConfig.isLoggedIn, isFalse);
  });

  test('the token is sent only when asked for', () async {
    await _signIn();
    final headers = <String?>[];
    final api = ApiClient(
      client: MockClient((r) async {
        headers.add(r.headers['Authorization']);
        return http.Response('{}', 200);
      }),
    );
    await api.post('https://erp.example.test/a', {}, auth: true);
    await api.post('https://erp.example.test/b', {});
    expect(headers, ['Bearer abc', null]);
  });
}
