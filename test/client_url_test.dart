import 'dart:convert';

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/credential/Login/model/login_request_model.dart';
import 'package:erp_app/credential/Login/repository/login_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _request = ClientUrlRequestModel(clientName: 'Acme');

LoginRepository _repository(MockClientHandler handler) =>
    LoginRepository(api: ApiClient(client: MockClient(handler)));

LoginRepository _answering(int status, String body) =>
    _repository((_) async => http.Response(body, status));

Matcher _refusal(String text) => throwsA(
  isA<ApiException>().having((e) => e.message, 'message', contains(text)),
);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({
      'baseUrl': 'https://erp.example.test',
    });
    await PrefConfig.init();
  });

  test('sends the client name and returns the base URL', () async {
    late http.Request sent;
    final repository = _repository((r) async {
      sent = r;
      return http.Response('{"url":"https://erp.example.test/"}', 200);
    });
    expect(await repository.getClientUrl(_request), 'https://erp.example.test');
    expect(sent.method, 'POST');
    expect(sent.url.path, '/api/Auth/client-url');
    expect(jsonDecode(sent.body), {'clientName': 'Acme'});
  });

  test(
    'the same name is asked only once, even by two calls at a time',
    () async {
      var calls = 0;
      final repository = _repository((_) async {
        calls++;
        return http.Response('{"url":"https://erp.example.test"}', 200);
      });
      await Future.wait([
        repository.getClientUrl(_request),
        repository.getClientUrl(_request),
      ]);
      await repository.getClientUrl(ClientUrlRequestModel(clientName: 'ACME'));
      expect(calls, 1);
    },
  );

  test('a failed call is sent again the next time', () async {
    var calls = 0;
    final repository = _repository((_) async {
      calls++;
      return http.Response('{"error":"No"}', 404);
    });
    await expectLater(repository.getClientUrl(_request), _refusal('No'));
    await expectLater(repository.getClientUrl(_request), _refusal('No'));
    expect(calls, 2);
  });

  test('a large answer is read in the background', () async {
    final body = jsonEncode({
      'url': 'https://erp.example.test',
      'more': 'x' * 60000,
    });
    expect(
      await _answering(200, body).getClientUrl(_request),
      'https://erp.example.test',
    );
  });

  test('signs in with username, password and device', () async {
    late http.Request sent;
    final repository = _repository((r) async {
      sent = r;
      return http.Response(
        '{"token":"t","user":{"userId":"1","name":"Asha","userName":"asha",'
        '"role":"Store"},"companies":[{"companyId":"c","name":"Acme Ltd"}]}',
        200,
      );
    });
    final res = await repository.login(
      LoginRequestModel(
        userName: 'asha',
        password: 'secret',
        device: DeviceModel(
          id: 'd',
          name: 'Phone',
          platform: 'android',
          appVersion: '1.0.0',
        ),
      ),
    );
    expect(sent.url.path, '/api/mobile/v1/auth/login');
    expect((jsonDecode(sent.body) as Map)['userName'], 'asha');
    expect(res.token, 't');
    expect(res.user.name, 'Asha');
    expect(res.companies.single.name, 'Acme Ltd');
  });

  test('shows the server error as it is', () {
    expect(
      _answering(
        404,
        '{"error":"No client by that name"}',
      ).getClientUrl(_request),
      _refusal('No client by that name'),
    );
  });

  test('release builds refuse an address that is not https', () {
    final repository = LoginRepository(
      allowHttp: false,
      api: ApiClient(
        client: MockClient(
          (_) async => http.Response('{"url":"http://erp.example.test"}', 200),
        ),
      ),
    );
    expect(repository.getClientUrl(_request), _refusal('Could not reach'));
  });

  test('debug builds accept http, for testing', () async {
    expect(
      await _answering(
        200,
        '{"url":"http://erp.example.test"}',
      ).getClientUrl(_request),
      'http://erp.example.test',
    );
  });

  test('an answer that is not JSON', () {
    expect(
      _answering(502, '<html>').getClientUrl(_request),
      _refusal('Could not reach'),
    );
  });
}
