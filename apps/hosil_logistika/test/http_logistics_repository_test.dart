import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_logistika/data/repositories/logistics_repository.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('HttpLogisticsRepository API Integration Tests', () {
    const baseUrl = 'http://localhost:8080/api/v1';

    test('getEquipmentListings correctly queries /api/v1/logistics/equipment and maps results', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/v1/logistics/equipment'));
        expect(request.url.queryParameters['category'], equals('TRACTOR'));
        expect(request.url.queryParameters['region'], equals('Toshkent viloyati'));

        return http.Response(
          jsonEncode({
            'content': [
              {
                'id': 'eq-101',
                'title': 'Belarus 82.1 Traktori',
                'category': 'TRACTOR',
                'manufacturer': 'MTZ',
                'modelName': 'Belarus 82.1',
                'yearOfManufacture': 2024,
                'condition': 'NEW',
                'description': 'Universal gʻildirakli traktor',
                'marketValue': 240000000.0,
                'monthlyRate': 12000000.0,
                'currency': 'UZS',
                'minDownPaymentPercent': 20.0,
                'minTermMonths': 12,
                'maxTermMonths': 48,
                'ownerUserId': 'u-supp-01',
                'region': 'Toshkent viloyati',
                'availabilityStatus': 'AVAILABLE',
                'publicationStatus': 'PUBLISHED',
              }
            ],
            'pageNumber': 0,
            'pageSize': 20,
            'totalElements': 1,
            'totalPages': 1,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = HosilApiClient(baseUrl: baseUrl, httpClient: mockClient);
      final repo = HttpLogisticsRepository(apiClient: apiClient);

      final list = await repo.getEquipmentListings(category: 'TRACTOR', region: 'Toshkent viloyati');
      expect(list.length, equals(1));
      expect(list[0].id, equals('eq-101'));
      expect(list[0].modelName, equals('Belarus 82.1'));
      expect(list[0].marketValue, equals(240000000.0));
    });

    test('getEquipmentListings throws on server error and does not mask with fake data', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': {
              'code': 'INTERNAL_ERROR',
              'message': 'Database connection pool exhausted',
              'path': request.url.path,
              'timestamp': DateTime.now().toIso8601String(),
            }
          }),
          500,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = HosilApiClient(baseUrl: baseUrl, httpClient: mockClient);
      final repo = HttpLogisticsRepository(apiClient: apiClient);

      expect(
        () async => await repo.getEquipmentListings(),
        throwsA(isA<HosilApiException>().having((e) => e.statusCode, 'statusCode', 500)),
      );
    });

    test('getEquipmentListing returns null on 404 and parsed model on 200', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/eq-found')) {
          return http.Response(
            jsonEncode({
              'id': 'eq-found',
              'title': 'Lovol 904',
              'category': 'TRACTOR',
              'manufacturer': 'Lovol',
              'modelName': 'Lovol 904',
              'yearOfManufacture': 2023,
              'condition': 'NEW',
              'marketValue': 290000000.0,
              'monthlyRate': 14000000.0,
              'currency': 'UZS',
              'minDownPaymentPercent': 20.0,
              'minTermMonths': 12,
              'maxTermMonths': 36,
              'ownerUserId': 'u-supp-01',
              'region': 'Samarqand viloyati',
              'availabilityStatus': 'AVAILABLE',
              'publicationStatus': 'PUBLISHED',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        } else {
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'RESOURCE_NOT_FOUND',
                'message': 'Texnika topilmadi',
                'path': request.url.path,
                'timestamp': DateTime.now().toIso8601String(),
              }
            }),
            404,
            headers: {'content-type': 'application/json'},
          );
        }
      });

      final apiClient = HosilApiClient(baseUrl: baseUrl, httpClient: mockClient);
      final repo = HttpLogisticsRepository(apiClient: apiClient);

      final found = await repo.getEquipmentListing('eq-found');
      expect(found, isNotNull);
      expect(found!.modelName, equals('Lovol 904'));

      final missing = await repo.getEquipmentListing('eq-missing');
      expect(missing, isNull);
    });

    test('getMyLeasingApplications returns empty list when unauthenticated', () async {
      final mockClient = MockClient((request) async {
        fail('Should not make network call when unauthenticated');
      });

      final apiClient = HosilApiClient(baseUrl: baseUrl, httpClient: mockClient);
      final repo = HttpLogisticsRepository(apiClient: apiClient);

      final apps = await repo.getMyLeasingApplications();
      expect(apps, isEmpty);
    });

    test('submitLeasingApplication transmits Idempotency-Key and Authorization headers', () async {
      bool receivedIdemp = false;
      bool receivedAuth = false;

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/v1/logistics/leasing/applications'));

        if (request.headers['Idempotency-Key'] == 'idemp-test-999') {
          receivedIdemp = true;
        }
        if (request.headers['Authorization'] == 'Bearer jwt-test-token-123') {
          receivedAuth = true;
        }

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['equipmentId'], equals('eq-101'));
        expect(body['applicantName'], equals('Alisher Fermer'));
        expect(body['desiredTermMonths'], equals(24));
        expect(body['proposedDownPayment'], equals(60000000.0));
        expect(body['applicantBusinessType'], equals('FERMER'));

        return http.Response(
          jsonEncode({
            'id': 'app-2026-001',
            'applicationNumber': 'LAP-2026-9001',
            'applicantUserId': 'u-user-01',
            'equipmentId': 'eq-101',
            'applicantBusinessType': 'FERMER',
            'applicantName': 'Alisher Fermer',
            'applicantPhone': '+998901234567',
            'desiredTermMonths': 24,
            'proposedDownPayment': 60000000.0,
            'estimatedEquipmentCost': 240000000.0,
            'currency': 'UZS',
            'status': 'APPROVED',
            'partnerBankCode': 'MOCK_AGROBANK_SANDBOX',
            'approvedPrincipal': 180000000.0,
            'approvedDownPayment': 60000000.0,
            'approvedTermMonths': 24,
            'approvedMonthlyInstallment': 10200000.0,
            'isSimulated': true,
            'disclaimer': 'DEC-013 sinov simulyatsiyasi',
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = HosilApiClient(baseUrl: baseUrl, httpClient: mockClient);
      apiClient.setAuthToken('jwt-test-token-123');
      final repo = HttpLogisticsRepository(apiClient: apiClient);

      final app = await repo.submitLeasingApplication(const LeasingApplicationModel(
        id: '',
        applicationNumber: '',
        applicantUserId: 'u-user-01',
        equipmentId: 'eq-101',
        applicantBusinessType: 'FERMER',
        applicantName: 'Alisher Fermer',
        applicantPhone: '+998901234567',
        desiredTermMonths: 24,
        proposedDownPayment: 60000000.0,
        estimatedEquipmentCost: 240000000.0,
        status: 'SUBMITTED',
        idempotencyKey: 'idemp-test-999',
      ));

      expect(receivedIdemp, isTrue);
      expect(receivedAuth, isTrue);
      expect(app.id, equals('app-2026-001'));
      expect(app.applicationNumber, equals('LAP-2026-9001'));
      expect(app.isApproved, isTrue);
      expect(app.isSimulated, isTrue);
    });

    test('submitLeasingApplication handles 409 conflict and propagates exception to UI', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': {
              'code': 'BUSINESS_CONFLICT',
              'message': 'Ushbu texnika uchun faol arizangiz allaqachon mavjud',
              'path': request.url.path,
              'timestamp': DateTime.now().toIso8601String(),
            }
          }),
          409,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = HosilApiClient(baseUrl: baseUrl, httpClient: mockClient);
      apiClient.setAuthToken('jwt-test-token-123');
      final repo = HttpLogisticsRepository(apiClient: apiClient);

      expect(
        () async => await repo.submitLeasingApplication(const LeasingApplicationModel(
          id: '',
          applicationNumber: '',
          applicantUserId: 'u-user-01',
          equipmentId: 'eq-101',
          applicantBusinessType: 'FERMER',
          applicantName: 'Alisher Fermer',
          applicantPhone: '+998901234567',
          desiredTermMonths: 24,
          proposedDownPayment: 60000000.0,
          estimatedEquipmentCost: 240000000.0,
          status: 'SUBMITTED',
        )),
        throwsA(isA<HosilApiException>()
            .having((e) => e.statusCode, 'statusCode', 409)
            .having((e) => e.error.message, 'message', 'Ushbu texnika uchun faol arizangiz allaqachon mavjud')),
      );
    });

    test('getContractForApplication falls back to prepareLeasingContract when contract not yet prepared', () async {
      bool attemptedGet = false;
      bool attemptedPrepare = false;

      final mockClient = MockClient((request) async {
        if (request.method == 'GET' && request.url.path == '/api/v1/logistics/leasing/contracts/by-application/app-901') {
          attemptedGet = true;
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'RESOURCE_NOT_FOUND',
                'message': 'Shartnoma topilmadi',
                'path': request.url.path,
                'timestamp': DateTime.now().toIso8601String(),
              }
            }),
            404,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.method == 'POST' && request.url.path == '/api/v1/logistics/leasing/contracts/prepare/app-901') {
          attemptedPrepare = true;
          return http.Response(
            jsonEncode({
              'id': 'cnt-901',
              'contractNumber': 'LCT-2026-901',
              'applicationId': 'app-901',
              'equipmentId': 'eq-101',
              'lesseeUserId': 'u-user-01',
              'lessorUserId': 'u-supp-01',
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
              'status': 'PENDING_SIGNATURE',
              'isSimulated': true,
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('Not Found', 404);
      });

      final apiClient = HosilApiClient(baseUrl: baseUrl, httpClient: mockClient);
      apiClient.setAuthToken('jwt-test-token-123');
      final repo = HttpLogisticsRepository(apiClient: apiClient);

      final contract = await repo.getContractForApplication('app-901');
      expect(attemptedGet, isTrue);
      expect(attemptedPrepare, isTrue);
      expect(contract, isNotNull);
      expect(contract!.id, equals('cnt-901'));
      expect(contract.isPendingSignature, isTrue);
      expect(contract.monthlyInstallment, equals(10200000.0));
    });

    test('signContract updates status to ACTIVE and getRepaymentSchedule parses monthly installments', () async {
      final mockClient = MockClient((request) async {
        if (request.method == 'POST' && request.url.path == '/api/v1/logistics/leasing/contracts/cnt-901/sign') {
          return http.Response(
            jsonEncode({
              'id': 'cnt-901',
              'contractNumber': 'LCT-2026-901',
              'applicationId': 'app-901',
              'equipmentId': 'eq-101',
              'lesseeUserId': 'u-user-01',
              'lessorUserId': 'u-supp-01',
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
              'signedAt': DateTime.now().toIso8601String(),
              'isSimulated': true,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.method == 'GET' && request.url.path == '/api/v1/logistics/leasing/contracts/cnt-901/repayment-schedule') {
          return http.Response(
            jsonEncode([
              {
                'id': 'sch-1',
                'contractId': 'cnt-901',
                'installmentNumber': 1,
                'dueDate': '2026-11-22',
                'principalAmount': 7500000.0,
                'interestAmount': 2700000.0,
                'totalInstallment': 10200000.0,
                'currency': 'UZS',
                'status': 'PENDING',
              },
              {
                'id': 'sch-2',
                'contractId': 'cnt-901',
                'installmentNumber': 2,
                'dueDate': '2026-12-22',
                'principalAmount': 7500000.0,
                'interestAmount': 2700000.0,
                'totalInstallment': 10200000.0,
                'currency': 'UZS',
                'status': 'PENDING',
              },
            ]),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('Not Found', 404);
      });

      final apiClient = HosilApiClient(baseUrl: baseUrl, httpClient: mockClient);
      apiClient.setAuthToken('jwt-test-token-123');
      final repo = HttpLogisticsRepository(apiClient: apiClient);

      final signed = await repo.signContract('cnt-901');
      expect(signed.isActive, isTrue);
      expect(signed.status, equals('ACTIVE'));

      final schedules = await repo.getRepaymentSchedule('cnt-901');
      expect(schedules.length, equals(2));
      expect(schedules[0].installmentNumber, equals(1));
      expect(schedules[0].totalInstallment, equals(10200000.0));
      expect(schedules[1].installmentNumber, equals(2));
    });
  });
}
