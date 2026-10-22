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

    test('initiatePayment transmits payload and Idempotency-Key correctly', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/payments/initiate'));
        expect(request.headers['Idempotency-Key'], equals('pay-key-123'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['orderId'], equals('ord-999'));
        expect(body['providerName'], equals('MOCK_SANDBOX'));

        return http.Response(
          jsonEncode({
            'id': 'pay-uuid-1',
            'orderId': 'ord-999',
            'buyerUserId': 'buyer-1',
            'paymentIntentReference': 'PI-ABCD1234',
            'providerName': 'MOCK_SANDBOX',
            'amount': 250000.0,
            'currency': 'UZS',
            'status': 'PENDING_PROVIDER',
          }),
          201,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = HosilApiClient(httpClient: mockClient);
      final payment = await client.initiatePayment(
        orderId: 'ord-999',
        providerName: 'MOCK_SANDBOX',
        idempotencyKey: 'pay-key-123',
      );

      expect(payment.id, equals('pay-uuid-1'));
      expect(payment.orderId, equals('ord-999'));
      expect(payment.amount, equals(250000.0));
      expect(payment.status, equals(PaymentStatus.pendingProvider));
      expect(payment.isPending, isTrue);
    });

    test('getPayment and simulateSandboxCapture succeed', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/v1/payments/pay-uuid-1') {
          return http.Response(
            jsonEncode({
              'id': 'pay-uuid-1',
              'orderId': 'ord-999',
              'buyerUserId': 'buyer-1',
              'paymentIntentReference': 'PI-ABCD1234',
              'providerName': 'MOCK_SANDBOX',
              'amount': 250000.0,
              'currency': 'UZS',
              'status': 'CAPTURED',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        } else if (request.url.path == '/api/v1/payments/mock-sandbox/simulate-capture') {
          return http.Response(
            jsonEncode({
              'success': true,
              'paymentId': 'pay-uuid-1',
              'status': 'CAPTURED',
              'message': 'Payment confirmed successfully',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('Not found', 404);
      });

      final client = HosilApiClient(httpClient: mockClient);
      final payment = await client.getPayment('pay-uuid-1');
      expect(payment.status, equals(PaymentStatus.captured));
      expect(payment.isSuccessful, isTrue);

      final result = await client.simulateSandboxCapture(paymentId: 'pay-uuid-1', success: true);
      expect(result.success, isTrue);
      expect(result.status, equals('CAPTURED'));
    });

    test('submitCropDiagnosis, getCropDiagnosis, and listCropDiagnoses succeed', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/v1/farm/crop-health/diagnoses') {
          if (request.method == 'POST') {
            expect(request.url.queryParameters['cropType'], equals('TOMATO'));
            return http.Response(
              jsonEncode({
                'id': 'diag-test-1',
                'userId': 'user-1',
                'cropType': 'TOMATO',
                'status': 'COMPLETED',
                'conditionName': 'Pomidor fitoftorozi',
                'conditionCode': 'TOMATO_LATE_BLIGHT',
                'confidenceScore': 0.942,
                'isHealthy': false,
                'severity': 'HIGH',
                'isSimulated': true,
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          } else if (request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'content': [
                  {
                    'id': 'diag-test-1',
                    'userId': 'user-1',
                    'cropType': 'TOMATO',
                    'status': 'COMPLETED',
                    'conditionName': 'Pomidor fitoftorozi',
                    'conditionCode': 'TOMATO_LATE_BLIGHT',
                    'confidenceScore': 0.942,
                    'isHealthy': false,
                    'severity': 'HIGH',
                  }
                ],
                'pageNumber': 0,
                'pageSize': 20,
                'totalElements': 1,
                'totalPages': 1,
                'isLast': true,
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
        } else if (request.url.path == '/api/v1/farm/crop-health/diagnoses/diag-test-1') {
          return http.Response(
            jsonEncode({
              'id': 'diag-test-1',
              'userId': 'user-1',
              'cropType': 'TOMATO',
              'status': 'COMPLETED',
              'conditionName': 'Pomidor fitoftorozi',
              'conditionCode': 'TOMATO_LATE_BLIGHT',
              'confidenceScore': 0.942,
              'isHealthy': false,
              'severity': 'HIGH',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('Not found', 404);
      });

      final client = HosilApiClient(httpClient: mockClient);
      final diagnosis = await client.submitCropDiagnosis(
        imageBytes: [1, 2, 3, 4],
        filename: 'leaf.jpg',
        cropType: 'TOMATO',
      );
      expect(diagnosis.id, equals('diag-test-1'));
      expect(diagnosis.conditionCode, equals('TOMATO_LATE_BLIGHT'));
      expect(diagnosis.isCompleted, isTrue);

      final fetched = await client.getCropDiagnosis('diag-test-1');
      expect(fetched.id, equals('diag-test-1'));

      final list = await client.listCropDiagnoses();
      expect(list.length, equals(1));
      expect(list.first.cropType, equals('TOMATO'));
    });

    test('listEquipment, submitLeasingApplication, getLeasingContract, and getRepaymentSchedule succeed', () async {
      final mockClient = MockClient((request) async {
        if (request.method == 'GET' && request.url.path == '/api/v1/logistics/equipment') {
          return http.Response(
            jsonEncode({
              'content': [
                {
                  'id': 'eq-1',
                  'ownerUserId': 'u-supp-1',
                  'category': 'TRACTOR',
                  'title': 'Belarus 82.1',
                  'modelName': '82.1',
                  'manufacturer': 'MTZ',
                  'condition': 'NEW',
                  'region': 'Toshkent viloyati',
                  'district': 'Chirchiq',
                  'monthlyRate': 12000000.0,
                  'marketValue': 240000000.0,
                  'currency': 'UZS',
                  'availabilityStatus': 'AVAILABLE',
                  'publicationStatus': 'PUBLISHED',
                }
              ],
              'pageNumber': 0,
              'pageSize': 20,
              'totalElements': 1,
              'totalPages': 1,
              'isLast': true,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        } else if (request.method == 'POST' && request.url.path == '/api/v1/logistics/leasing/applications') {
          return http.Response(
            jsonEncode({
              'id': 'app-1',
              'applicationNumber': 'LAP-2026-101',
              'applicantUserId': 'usr-1',
              'equipmentId': 'eq-1',
              'applicantBusinessType': 'FERMER',
              'applicantName': 'Bahodir Dehqon',
              'applicantPhone': '+998911234567',
              'desiredTermMonths': 24,
              'proposedDownPayment': 60000000.0,
              'estimatedEquipmentCost': 240000000.0,
              'currency': 'UZS',
              'status': 'APPROVED',
              'approvedPrincipal': 180000000.0,
              'isSimulated': true,
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        } else if (request.method == 'GET' && request.url.path == '/api/v1/logistics/leasing/contracts/cnt-1') {
          return http.Response(
            jsonEncode({
              'id': 'cnt-1',
              'contractNumber': 'LCT-2026-501',
              'applicationId': 'app-1',
              'equipmentId': 'eq-1',
              'lesseeUserId': 'usr-1',
              'lessorUserId': 'u-supp-1',
              'partnerBankCode': 'MOCK_AGROBANK_SANDBOX',
              'approvedPrincipal': 180000000.0,
              'approvedDownPayment': 60000000.0,
              'annualInterestRate': 0.18,
              'termMonths': 24,
              'monthlyInstallment': 10200000.0,
              'totalRepayment': 244800000.0,
              'currency': 'UZS',
              'startDate': '2026-10-22',
              'endDate': '2028-10-22',
              'status': 'ACTIVE',
              'isSimulated': true,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        } else if (request.method == 'GET' && request.url.path == '/api/v1/logistics/leasing/contracts/cnt-1/repayment-schedule') {
          return http.Response(
            jsonEncode([
              {
                'id': 'sch-1',
                'contractId': 'cnt-1',
                'installmentNumber': 1,
                'dueDate': '2026-11-22',
                'principalAmount': 7500000.0,
                'interestAmount': 2700000.0,
                'totalInstallment': 10200000.0,
                'currency': 'UZS',
                'status': 'PENDING',
              }
            ]),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not found', 404);
      });

      final client = HosilApiClient(httpClient: mockClient);
      final equipmentList = await client.listEquipment();
      expect(equipmentList.length, equals(1));
      expect(equipmentList.first.title, equals('Belarus 82.1'));

      final application = await client.submitLeasingApplication(
        equipmentId: 'eq-1',
        applicantName: 'Bahodir Dehqon',
        applicantPhone: '+998911234567',
        desiredTermMonths: 24,
        proposedDownPayment: 60000000.0,
      );
      expect(application.id, equals('app-1'));
      expect(application.isApproved, isTrue);

      final contract = await client.getLeasingContract('cnt-1');
      expect(contract.contractNumber, equals('LCT-2026-501'));
      expect(contract.isActive, isTrue);

      final schedule = await client.getRepaymentSchedule('cnt-1');
      expect(schedule.length, equals(1));
      expect(schedule.first.installmentNumber, equals(1));
    });

    test('reputation lifecycle client methods serialize and deserialize correctly', () async {
      final mockClient = MockClient((request) async {
        if (request.method == 'POST' && request.url.path == '/api/v1/orders/ord-1/reviews') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['reviewType'], equals('BUYER_TO_SELLER'));
          expect(body['overallRating'], equals(5));
          return http.Response(
            jsonEncode({
              'id': 'rev-1',
              'orderId': 'ord-1',
              'authorId': 'u-buyer-1',
              'targetUserId': 'u-seller-1',
              'reviewType': 'BUYER_TO_SELLER',
              'overallRating': 5,
              'status': 'BLIND_PENDING',
              'counterpartyBlind': true,
              'createdAt': '2026-10-22T10:00:00Z',
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        } else if (request.method == 'GET' && request.url.path == '/api/v1/orders/ord-1/reviews') {
          return http.Response(
            jsonEncode({
              'orderId': 'ord-1',
              'hasBuyerSubmitted': true,
              'hasSellerSubmitted': false,
              'isPublished': false,
              'reviews': [
                {
                  'id': 'rev-1',
                  'orderId': 'ord-1',
                  'authorId': 'u-buyer-1',
                  'reviewType': 'BUYER_TO_SELLER',
                  'overallRating': 5,
                  'status': 'BLIND_PENDING',
                  'counterpartyBlind': true,
                  'createdAt': '2026-10-22T10:00:00Z',
                }
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        } else if (request.method == 'POST' && request.url.path == '/api/v1/reputation/reviews/rev-1/rebuttal') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['responseText'], contains('Xaridingiz uchun rahmat'));
          return http.Response(
            jsonEncode({
              'id': 'reb-1',
              'reviewId': 'rev-1',
              'authorId': 'u-seller-1',
              'responseText': body['responseText'],
              'createdAt': '2026-10-22T11:00:00Z',
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        } else if (request.method == 'POST' && request.url.path == '/api/v1/reputation/reviews/rev-1/reports') {
          return http.Response(
            jsonEncode({'reportId': 'rep-1', 'message': 'Report received'}),
            201,
            headers: {'content-type': 'application/json'},
          );
        } else if (request.method == 'GET' && request.url.path == '/api/v1/reputation/users/u-seller-1') {
          expect(request.url.queryParameters['role'], equals('SELLER'));
          return http.Response(
            jsonEncode({
              'userId': 'u-seller-1',
              'roleContext': 'SELLER',
              'averageRating': 4.8,
              'totalReviews': 34,
              'totalCompletedOrders': 142,
              'dimensionAverages': {'accuracy': 4.9},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        } else if (request.method == 'GET' && request.url.path == '/api/v1/reputation/users/u-seller-1/reviews') {
          return http.Response(
            jsonEncode([
              {
                'id': 'rev-1',
                'orderId': 'ord-1',
                'authorId': 'u-buyer-1',
                'targetUserId': 'u-seller-1',
                'reviewType': 'BUYER_TO_SELLER',
                'overallRating': 5,
                'status': 'PUBLISHED',
                'counterpartyBlind': false,
                'createdAt': '2026-10-22T10:00:00Z',
              }
            ]),
            200,
            headers: {'content-type': 'application/json'},
          );
        } else if (request.method == 'GET' && request.url.path == '/api/v1/reputation/listings/list-1') {
          return http.Response(
            jsonEncode({
              'targetListingId': 'list-1',
              'averageRating': 4.7,
              'totalReviews': 15,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        } else if (request.method == 'GET' && request.url.path == '/api/v1/reputation/listings/list-1/reviews') {
          return http.Response(
            jsonEncode([
              {
                'id': 'rev-prod-1',
                'orderId': 'ord-1',
                'authorId': 'u-buyer-1',
                'targetListingId': 'list-1',
                'reviewType': 'LISTING_PRODUCT',
                'overallRating': 5,
                'status': 'PUBLISHED',
                'counterpartyBlind': false,
                'createdAt': '2026-10-22T10:00:00Z',
              }
            ]),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not found', 404);
      });

      final client = HosilApiClient(httpClient: mockClient);

      // 1. Submit review
      final review = await client.submitOrderReview(
        'ord-1',
        reviewType: 'BUYER_TO_SELLER',
        overallRating: 5,
        commentary: 'Aʼlo sifat',
      );
      expect(review.id, equals('rev-1'));
      expect(review.status, equals('BLIND_PENDING'));

      // 2. Get order reviews summary
      final summary = await client.getOrderReviews('ord-1');
      expect(summary.hasBuyerSubmitted, isTrue);
      expect(summary.reviews.length, equals(1));

      // 3. Submit rebuttal
      final rebuttal = await client.submitReviewRebuttal(
        'rev-1',
        responseText: 'Xaridingiz uchun rahmat!',
      );
      expect(rebuttal.id, equals('reb-1'));

      // 4. Report review
      final reportRes = await client.reportReview('rev-1', reasonCode: 'FALSE_FACTS');
      expect(reportRes['reportId'], equals('rep-1'));

      // 5. User reputation
      final userRep = await client.getUserReputation('u-seller-1');
      expect(userRep.averageRating, equals(4.8));
      expect(userRep.displayBadge, equals('⭐ 4.8 (34 ta fikr) · 142 bitim'));

      // 6. User reviews
      final userReviews = await client.getUserReviews('u-seller-1');
      expect(userReviews.length, equals(1));

      // 7. Listing reputation
      final listRep = await client.getProductReputation('list-1');
      expect(listRep.averageRating, equals(4.7));

      // 8. Listing reviews
      final listReviews = await client.getProductReviews('list-1');
      expect(listReviews.length, equals(1));
    });
  });
}
