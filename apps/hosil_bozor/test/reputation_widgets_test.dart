import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_bozor/features/reputation/widgets/order_review_sheet.dart';
import 'package:hosil_bozor/features/reputation/widgets/reputation_badge.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'dart:convert';

void main() {
  group('ReputationBadge Widget', () {
    testWidgets('renders user reputation presentation invariant correctly', (tester) async {
      const userRep = UserReputationModel(
        userId: 'u-123',
        roleContext: 'SELLER',
        averageRating: 4.8,
        totalReviews: 34,
        totalCompletedOrders: 142,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ReputationBadge.user(userReputation: userRep),
          ),
        ),
      );

      expect(find.text('4.8'), findsOneWidget);
      expect(find.text('(34 ta fikr) · 142 bitim'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('renders product reputation badge correctly', (tester) async {
      const prodRep = ProductReputationModel(
        targetListingId: 'listing-123',
        averageRating: 4.5,
        totalReviews: 12,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ReputationBadge.product(productReputation: prodRep),
          ),
        ),
      );

      expect(find.text('4.5'), findsOneWidget);
      expect(find.text('(12 ta sharh)'), findsOneWidget);
    });
  });

  group('OrderReviewSheet Widget', () {
    testWidgets('renders review sheet with double-blind notice and criteria', (tester) async {
      bool reviewSubmitted = false;

      final mockClient = MockClient((request) async {
        if (request.method == 'POST' && request.url.path.contains('/reviews')) {
          reviewSubmitted = true;
          return http.Response(
            jsonEncode({
              'id': 'rev-test-1',
              'orderId': 'ord-test-1',
              'authorId': 'u-buyer-1',
              'reviewType': 'BUYER_TO_SELLER',
              'overallRating': 5,
              'status': 'BLIND_PENDING',
              'counterpartyBlind': true,
              'createdAt': '2026-10-22T10:00:00Z',
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not found', 404);
      });

      final apiClient = HosilApiClient(httpClient: mockClient);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OrderReviewSheet(
              apiClient: apiClient,
              orderId: 'ord-test-1',
              reviewType: 'BUYER_TO_SELLER',
            ),
          ),
        ),
      );

      // Verify title and double-blind guarantee banner
      expect(find.text('Sotuvchini baholash'), findsOneWidget);
      expect(find.textContaining('Xolislik kafolati:'), findsOneWidget);
      expect(find.text('Tavsifga muvofiqlik'), findsOneWidget);
      expect(find.text('Muloqot va tezkorlik'), findsOneWidget);
      expect(find.text('Yuklash va joʻnatish'), findsOneWidget);
      expect(find.text('Bahoni topshirish'), findsOneWidget);

      // Tap submit
      await tester.tap(find.text('Bahoni topshirish'));
      await tester.pumpAndSettle();

      expect(reviewSubmitted, isTrue);
    });
  });
}
