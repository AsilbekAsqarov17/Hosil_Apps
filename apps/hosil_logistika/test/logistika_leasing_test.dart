import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_logistika/data/repositories/logistics_repository.dart';
import 'package:hosil_logistika/screens/logistika_leasing_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('Hosil Logistika Equipment Leasing Widget Tests', () {
    late InMemoryLogisticsRepository repository;

    setUp(() {
      repository = InMemoryLogisticsRepository();
    });

    Widget createTestApp(Widget home) {
      return MaterialApp(
        theme: HosilTheme.lightTheme,
        home: home,
      );
    }

    testWidgets('LogistikaLeasingScreen renders equipment catalogue, category chips, and DEC-013 banner', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestApp(
        LogistikaLeasingScreen(repository: repository),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Texnika va Avtotransport Lizingi'), findsOneWidget);
      expect(find.textContaining('DEC-013'), findsOneWidget);
      expect(find.text('Mavjud Qishloq Xoʻjaligi Texnikalari'), findsOneWidget);
      expect(find.text('Belarus 82.1 (MTZ)'), findsWidgets);
      expect(find.text('Lovol 904 Kuchaytirilgan Traktor'), findsWidgets);
      expect(find.text('Case IH Axial-Flow 4088 Gʻalla Kombayni'), findsWidgets);
      expect(find.text('Isuzu NPR 75L Refrijerator (5t)'), findsWidgets);
      expect(find.text('Lizing kalkulyatori (Taxminiy hisob)'), findsOneWidget);

      // Filter by Traktorlar
      await tester.tap(find.text('Traktorlar'));
      await tester.pumpAndSettle();

      expect(find.text('Belarus 82.1 (MTZ)'), findsWidgets);
      expect(find.text('Lovol 904 Kuchaytirilgan Traktor'), findsWidgets);
      expect(find.text('Case IH Axial-Flow 4088 Gʻalla Kombayni'), findsNothing);
    });

    testWidgets('Opening application modal, submitting application, and viewing contract schedule', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestApp(
        LogistikaLeasingScreen(repository: repository),
      ));
      await tester.pumpAndSettle();

      // Tap first "Ariza Topshirish" button
      final applyButtons = find.text('Ariza Topshirish');
      expect(applyButtons, findsWidgets);
      await tester.tap(applyButtons.first);
      await tester.pumpAndSettle();

      expect(find.text('Lizing Arizasi: Belarus 82.1'), findsOneWidget);
      expect(find.text('Xoʻjalik yuridik shakli:'), findsOneWidget);
      expect(find.text('Arizani Yuborish'), findsOneWidget);

      // Submit application
      await tester.tap(find.text('Arizani Yuborish'));
      await tester.pumpAndSettle();

      // Automatically transitions to Tab 1 (Mening Arizalarim)
      expect(find.text('Maʼqullandi'), findsOneWidget);
      expect(find.text('Shartnoma va Grafika'), findsOneWidget);

      // Open contract & repayment schedule modal
      await tester.tap(find.text('Shartnoma va Grafika'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Shartnoma: LCT-2026-'), findsOneWidget);
      expect(find.text('Oylik Toʻlovlar Grafigi'), findsOneWidget);
      expect(find.text('Shartnomani Imzolash'), findsOneWidget);

      // Sign contract
      await tester.tap(find.text('Shartnomani Imzolash'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // After signing, dialog is closed and application card shows "Shartnoma imzolandi"
      await tester.pumpAndSettle();
      expect(find.text('Shartnoma imzolandi'), findsOneWidget);
    });

    testWidgets('Draft application saving and withdrawal workflow', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestApp(
        LogistikaLeasingScreen(repository: repository),
      ));
      await tester.pumpAndSettle();

      // Tap first "Ariza Topshirish" button
      final applyButtons = find.text('Ariza Topshirish');
      await tester.tap(applyButtons.first);
      await tester.pumpAndSettle();

      // Tap "Qoralama" button
      await tester.tap(find.text('Qoralama'));
      await tester.pumpAndSettle();

      // Automatically transitions to Tab 1
      expect(find.text('Qoralama'), findsOneWidget);
      expect(find.text('Qaytarib Olish'), findsOneWidget);

      // Tap withdraw
      await tester.tap(find.text('Qaytarib Olish'));
      await tester.pumpAndSettle();

      expect(find.text('Qaytarib olindi'), findsOneWidget);
    });

    testWidgets('LogistikaLeasingScreen backed by HttpLogisticsRepository renders server data and error state', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      bool shouldFail = true;

      final mockClient = MockClient((request) async {
        if (shouldFail) {
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'SERVICE_UNAVAILABLE',
                'message': 'Lizing xizmati vaqtincha mavjud emas',
                'path': request.url.path,
                'timestamp': DateTime.now().toIso8601String(),
              }
            }),
            503,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.url.path == '/api/v1/logistics/equipment') {
          return http.Response(
            jsonEncode({
              'content': [
                {
                  'id': 'eq-srv-01',
                  'title': 'Server Traktori 2026',
                  'category': 'TRACTOR',
                  'manufacturer': 'Case IH',
                  'modelName': 'Puma 210',
                  'yearOfManufacture': 2025,
                  'condition': 'NEW',
                  'marketValue': 350000000.0,
                  'monthlyRate': 18000000.0,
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
        }

        if (request.url.path == '/api/v1/logistics/leasing/applications') {
          return http.Response(
            jsonEncode({
              'content': [],
              'pageNumber': 0,
              'pageSize': 20,
              'totalElements': 0,
              'totalPages': 0,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('Not Found', 404);
      });

      final apiClient = HosilApiClient(baseUrl: 'http://localhost:8080/api/v1', httpClient: mockClient);
      apiClient.setAuthToken('test-token');
      final httpRepo = HttpLogisticsRepository(apiClient: apiClient);

      await tester.pumpWidget(createTestApp(
        LogistikaLeasingScreen(repository: httpRepo, apiClient: apiClient),
      ));
      await tester.pumpAndSettle();

      // Verify error state is shown with retry button
      expect(find.text('Lizing xizmati vaqtincha mavjud emas'), findsOneWidget);
      expect(find.text('Qayta urinish'), findsOneWidget);

      // Now recovery: set shouldFail to false and tap retry
      shouldFail = false;
      await tester.tap(find.text('Qayta urinish'));
      await tester.pumpAndSettle();

      // Expect server-provided equipment title
      expect(find.text('Server Traktori 2026'), findsWidgets);
      expect(find.textContaining('Case IH'), findsWidgets);
    });
  });
}
