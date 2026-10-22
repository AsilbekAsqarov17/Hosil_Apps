import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_bozor/features/cart/screens/bozor_payment_sheet.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('BozorPaymentSheet renders order summary and provider options', (tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'id': 'pay-001',
          'orderId': 'order-123',
          'buyerUserId': 'buyer-1',
          'paymentIntentReference': 'PI-TESTREF001',
          'providerName': 'MOCK_SANDBOX',
          'amount': 350000.0,
          'currency': 'UZS',
          'status': 'PENDING_PROVIDER',
        }),
        201,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final apiClient = HosilApiClient(httpClient: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BozorPaymentSheet(
            apiClient: apiClient,
            orderId: 'order-123',
            orderNumber: 'ORD-2026-001',
            totalAmount: 350000.0,
          ),
        ),
      ),
    );

    expect(find.text('Buyurtma toʻlovi'), findsOneWidget);
    expect(find.text('ORD-2026-001'), findsOneWidget);
    expect(find.textContaining('350 000 UZS'), findsOneWidget);
    expect(find.text('Toʻlov usulini tanlang'), findsOneWidget);
    expect(find.textContaining('Hosil Sinov Toʻlovi'), findsOneWidget);
    expect(find.text('Toʻlovni boshlash'), findsOneWidget);

    // Tap initiate payment
    await tester.tap(find.text('Toʻlovni boshlash'));
    await tester.pumpAndSettle();

    // After initiation, it should display the status and sandbox simulation actions
    expect(find.textContaining('Toʻlov kutilmoqda'), findsOneWidget);
    expect(find.textContaining('PI-TESTREF001'), findsOneWidget);
    expect(find.text('Toʻlovni tasdiqlash'), findsOneWidget);
  });
}
