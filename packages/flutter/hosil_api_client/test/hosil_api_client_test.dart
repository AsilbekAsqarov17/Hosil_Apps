import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import 'package:hosil_api_client/hosil_api_client.dart';

void main() {
  group('HosilApiClient', () {
    test('successful GET returning JSON Map', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/market/catalog/products/prod-123'));
        return http.Response(
          jsonEncode({
            'id': 'prod-123',
            'nameUz': 'Ammiakli selitra',
            'brandName': 'MAXAM-CHIRCHIQ',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = HosilApiClient(
        baseUrl: 'http://test-server/api/v1',
        httpClient: mockClient,
      );

      final result = await client.getJsonMap('/market/catalog/products/prod-123');
      expect(result['id'], equals('prod-123'));
      expect(result['nameUz'], equals('Ammiakli selitra'));
    });

    test('successful GET returning JSON List', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/market/catalog/categories'));
        return http.Response(
          jsonEncode([
            {'id': 'cat-1', 'code': 'FERTILIZER', 'uzName': 'Oʻgʻitlar'},
            {'id': 'cat-2', 'code': 'MACHINERY', 'uzName': 'Texnika'},
          ]),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = HosilApiClient(
        baseUrl: 'http://test-server/api/v1',
        httpClient: mockClient,
      );

      final result = await client.getJsonList('/market/catalog/categories');
      expect(result.length, equals(2));
      expect(result[0]['code'], equals('FERTILIZER'));
    });

    test('HTTP 204 No Content returns empty Map without throwing', () async {
      final mockClient = MockClient((request) async {
        return http.Response('', 204);
      });

      final client = HosilApiClient(httpClient: mockClient);
      final result = await client.get('/some-empty-endpoint');
      expect(result, isA<Map<String, dynamic>>());
      expect((result as Map).isEmpty, isTrue);
    });

    test('Authorization header added only when valid token exists', () async {
      bool hasAuthHeader = false;
      final mockClient = MockClient((request) async {
        hasAuthHeader = request.headers.containsKey('Authorization') &&
            request.headers['Authorization'] == 'Bearer sample-jwt-token';
        return http.Response('{}', 200, headers: {'content-type': 'application/json'});
      });

      final client = HosilApiClient(httpClient: mockClient);

      // Without token
      await client.get('/health');
      expect(hasAuthHeader, isFalse);

      // With token
      client.setAuthToken('sample-jwt-token');
      await client.get('/health');
      expect(hasAuthHeader, isTrue);

      // With empty token (cleared)
      client.setAuthToken('   ');
      await client.get('/health');
      expect(hasAuthHeader, isFalse);
    });

    test('Idempotency-Key header is transmitted on POST', () async {
      String? receivedKey;
      final mockClient = MockClient((request) async {
        receivedKey = request.headers['Idempotency-Key'];
        return http.Response('{"status": "OK"}', 200, headers: {'content-type': 'application/json'});
      });

      final client = HosilApiClient(httpClient: mockClient);
      await client.post('/submit', body: {'data': 1}, idempotencyKey: 'idem-uuid-999');
      expect(receivedKey, equals('idem-uuid-999'));
    });

    test('Canonical nested error envelope (\$.error.*) parsed correctly', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'code': 'VALIDATION_ERROR',
            'message': 'Maydonlar notoʻgʻri toʻldirilgan',
            'path': '/api/v1/test',
            'details': ['nameUz boʻsh boʻlmasligi kerak'],
            'timestamp': '2026-10-17T15:00:00Z',
            'error': {
              'code': 'VALIDATION_ERROR',
              'message': 'Maydonlar notoʻgʻri toʻldirilgan',
              'path': '/api/v1/test',
              'details': ['nameUz boʻsh boʻlmasligi kerak'],
              'timestamp': '2026-10-17T15:00:00Z',
            },
          }),
          400,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = HosilApiClient(httpClient: mockClient);

      try {
        await client.get('/test');
        fail('Should throw HosilApiException');
      } on HosilApiException catch (e) {
        expect(e.statusCode, equals(400));
        expect(e.error.code, equals('VALIDATION_ERROR'));
        expect(e.error.details, contains('nameUz boʻsh boʻlmasligi kerak'));
      }
    });

    test('Legacy flat error envelope (\$.code) parsed correctly', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'code': 'RESOURCE_NOT_FOUND',
            'message': 'Mahsulot topilmadi',
            'path': '/api/v1/catalog/999',
            'details': null,
          }),
          404,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = HosilApiClient(httpClient: mockClient);

      try {
        await client.get('/catalog/999');
        fail('Should throw HosilApiException');
      } on HosilApiException catch (e) {
        expect(e.statusCode, equals(404));
        expect(e.error.code, equals('RESOURCE_NOT_FOUND'));
        expect(e.error.message, equals('Mahsulot topilmadi'));
      }
    });

    test('HTTP 401 Unauthorized throws HosilAuthException', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'code': 'AUTHENTICATION_REQUIRED',
            'message': 'Avtorizatsiyadan oʻtish talab etiladi',
          }),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = HosilApiClient(httpClient: mockClient);

      expect(
        () async => await client.get('/protected'),
        throwsA(isA<HosilAuthException>().having((e) => e.isForbidden, 'isForbidden', isFalse)),
      );
    });

    test('HTTP 403 Forbidden throws HosilAuthException with isForbidden=true', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'code': 'INSUFFICIENT_PERMISSIONS',
            'message': 'Kirish huquqi yetarli emas',
          }),
          403,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = HosilApiClient(httpClient: mockClient);

      expect(
        () async => await client.get('/admin'),
        throwsA(isA<HosilAuthException>().having((e) => e.isForbidden, 'isForbidden', isTrue)),
      );
    });

    test('Malformed HTML error body handled gracefully with fallback envelope', () async {
      final mockClient = MockClient((request) async {
        return http.Response('<html><body>502 Bad Gateway</body></html>', 502);
      });

      final client = HosilApiClient(httpClient: mockClient);

      try {
        await client.get('/bad-gateway');
        fail('Should throw HosilApiException');
      } on HosilApiException catch (e) {
        expect(e.statusCode, equals(502));
        expect(e.error.code, equals('HTTP_ERROR_502'));
        expect(e.error.details.first, contains('502 Bad Gateway'));
      }
    });

    test('Request timeout throws typed HosilNetworkException', () async {
      final mockClient = MockClient((request) async {
        await Future.delayed(const Duration(milliseconds: 50));
        return http.Response('{}', 200);
      });

      final client = HosilApiClient(
        timeout: const Duration(milliseconds: 10),
        httpClient: mockClient,
      );

      expect(
        () async => await client.get('/timeout'),
        throwsA(isA<HosilNetworkException>().having((e) => e.isTimeout, 'isTimeout', isTrue)),
      );
    });

    test('requestOtp success returns challenge', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/auth/otp/request'));
        return http.Response(
          jsonEncode({
            'challengeId': 'ch-12345',
            'expiresInSeconds': 180,
            'resendAfterSeconds': 60,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = HosilApiClient(httpClient: mockClient);
      final challenge = await client.requestOtp('+998901234567');
      expect(challenge.challengeId, equals('ch-12345'));
      expect(challenge.expiresInSeconds, equals(180));
    });

    test('requestOtp with unlinked phone throws TELEGRAM_LINK_REQUIRED exception', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'code': 'TELEGRAM_LINK_REQUIRED',
            'message': 'Telegram linking required',
          }),
          428,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = HosilApiClient(httpClient: mockClient);
      try {
        await client.requestOtp('+998901112233');
        fail('Should throw exception');
      } on HosilApiException catch (e) {
        expect(e.statusCode, equals(428));
        expect(e.error.code, equals('TELEGRAM_LINK_REQUIRED'));
      }
    });

    test('createTelegramLinkSession returns session deep link', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/auth/telegram/link-session'));
        return http.Response(
          jsonEncode({
            'token': 'opaque-token-123',
            'deepLink': 'https://t.me/hosil_bot?start=opaque-token-123',
            'botUsername': 'hosil_bot',
            'expiresInSeconds': 600,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = HosilApiClient(httpClient: mockClient);
      final session = await client.createTelegramLinkSession('+998901112233');
      expect(session.token, equals('opaque-token-123'));
      expect(session.deepLink, contains('https://t.me/hosil_bot?start='));
      expect(session.expiresInSeconds, equals(600));
    });

    test('checkTelegramLinkStatus returns boolean via POST sessionToken', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/v1/auth/telegram/status'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['sessionToken'], equals('test_session_token_xyz'));
        return http.Response(
          jsonEncode({'isLinked': true}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = HosilApiClient(httpClient: mockClient);
      final isLinked = await client.checkTelegramLinkStatus('test_session_token_xyz');
      expect(isLinked, isTrue);
    });

    test('verifyOtp establishes session and updates client state', () async {
      final sessionManager = InMemorySessionManager();
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/auth/otp/verify'));
        return http.Response(
          jsonEncode({
            'accessToken': 'jwt-access-token-xyz',
            'refreshToken': 'jwt-refresh-token-abc',
            'expiresIn': 900,
            'user': {
              'id': 'usr-001',
              'phoneNumber': '+998901234567',
              'roles': ['FARMER', 'REGISTERED_USER'],
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = HosilApiClient(
        httpClient: mockClient,
        sessionManager: sessionManager,
      );

      expect(client.isAuthenticated, isFalse);

      final session = await client.verifyOtp(
        challengeId: 'ch-12345',
        otpCode: '123456',
      );

      expect(session.phoneNumber, equals('+998901234567'));
      expect(session.roles, contains('FARMER'));
      expect(client.isAuthenticated, isTrue);

      final storedSession = await sessionManager.getSession();
      expect(storedSession?.accessToken, equals('jwt-access-token-xyz'));
    });

    test('logout clears session and resets authentication', () async {
      final sessionManager = InMemorySessionManager();
      await sessionManager.saveSession(UserSession(
        userId: 'u1',
        phoneNumber: '+998901234567',
        accessToken: 'tok',
        refreshToken: 'ref-tok',
        expiresAt: DateTime.now().add(const Duration(minutes: 15)),
      ));

      bool logoutCalledOnServer = false;
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/v1/auth/logout') {
          logoutCalledOnServer = true;
          return http.Response('', 204);
        }
        return http.Response('{}', 200);
      });

      final client = HosilApiClient(
        httpClient: mockClient,
        sessionManager: sessionManager,
      );
      client.setAuthToken('tok');

      expect(client.isAuthenticated, isTrue);
      await client.logout();

      expect(logoutCalledOnServer, isTrue);
      expect(client.isAuthenticated, isFalse);
      expect(await sessionManager.getSession(), isNull);
    });

    test('restoreSession restores active unexpired session without network call', () async {
      final sessionManager = InMemorySessionManager();
      final validSession = UserSession(
        userId: 'user-persist-1',
        phoneNumber: '+998901234567',
        accessToken: 'active-jwt-token',
        refreshToken: 'refresh-token-1',
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
        roles: const ['FARMER'],
      );
      await sessionManager.saveSession(validSession);

      final mockClient = MockClient((request) async {
        throw StateError('No network calls should occur for unexpired restored session');
      });

      final client = HosilApiClient(httpClient: mockClient, sessionManager: sessionManager);
      expect(client.isAuthenticated, isFalse);

      final restored = await client.restoreSession();
      expect(restored, isNotNull);
      expect(restored?.userId, equals('user-persist-1'));
      expect(client.isAuthenticated, isTrue);
    });

    test('restoreSession with expired session rotates token via refresh endpoint', () async {
      final sessionManager = InMemorySessionManager();
      final expiredSession = UserSession(
        userId: 'user-persist-2',
        phoneNumber: '+998909876543',
        accessToken: 'expired-jwt-token',
        refreshToken: 'old-refresh-token',
        expiresAt: DateTime.now().subtract(const Duration(minutes: 5)),
        roles: const ['BUYER'],
      );
      await sessionManager.saveSession(expiredSession);

      bool refreshCalled = false;
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/v1/auth/token/refresh') {
          refreshCalled = true;
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['refreshToken'], equals('old-refresh-token'));
          return http.Response(
            jsonEncode({
              'accessToken': 'new-rotated-jwt-token',
              'refreshToken': 'new-rotated-refresh-token',
              'tokenType': 'Bearer',
              'expiresInSeconds': 900,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      });

      final client = HosilApiClient(httpClient: mockClient, sessionManager: sessionManager);
      final restored = await client.restoreSession();

      expect(refreshCalled, isTrue);
      expect(restored, isNotNull);
      expect(restored?.accessToken, equals('new-rotated-jwt-token'));
      expect(restored?.refreshToken, equals('new-rotated-refresh-token'));
      expect(restored?.userId, equals('user-persist-2'));
      expect(restored?.phoneNumber, equals('+998909876543'));
      expect(client.isAuthenticated, isTrue);

      final inStorage = await sessionManager.getSession();
      expect(inStorage?.accessToken, equals('new-rotated-jwt-token'));
      expect(inStorage?.refreshToken, equals('new-rotated-refresh-token'));
    });

    test('restoreSession with revoked refresh token cleans up local session and unsets auth', () async {
      final sessionManager = InMemorySessionManager();
      final expiredSession = UserSession(
        userId: 'user-persist-3',
        phoneNumber: '+998909876543',
        accessToken: 'expired-jwt-token',
        refreshToken: 'revoked-refresh-token',
        expiresAt: DateTime.now().subtract(const Duration(minutes: 5)),
      );
      await sessionManager.saveSession(expiredSession);

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'code': 'INVALID_REFRESH_TOKEN',
            'message': 'Refresh token expired or revoked',
          }),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = HosilApiClient(httpClient: mockClient, sessionManager: sessionManager);
      final restored = await client.restoreSession();

      expect(restored, isNull);
      expect(client.isAuthenticated, isFalse);
      expect(await sessionManager.getSession(), isNull);
    });
  });
}
