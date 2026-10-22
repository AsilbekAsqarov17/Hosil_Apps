import 'package:test/test.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';

void main() {
  group('CategoryModel', () {
    test('parses CategoryDto JSON correctly', () {
      final json = {
        'id': 'c8a32991-3832-475f-9dc2-6cb1a8b98211',
        'parentId': null,
        'code': 'FERTILIZER',
        'uzName': 'Oʻgʻitlar',
        'ruName': 'Удобрения',
        'sortOrder': 2,
        'categoryType': 'AGRICULTURAL_INPUT',
        'isActive': true,
      };

      final category = CategoryModel.fromJson(json);
      expect(category.id, equals('c8a32991-3832-475f-9dc2-6cb1a8b98211'));
      expect(category.code, equals('FERTILIZER'));
      expect(category.uzName, equals('Oʻgʻitlar'));
      expect(category.ruName, equals('Удобрения'));
      expect(category.localizedName('uz'), equals('Oʻgʻitlar'));
      expect(category.localizedName('ru'), equals('Удобрения'));
      expect(category.isActive, isTrue);

      final serialized = category.toJson();
      expect(serialized['code'], equals('FERTILIZER'));
    });
  });

  group('CatalogProductSummary', () {
    test('parses summary JSON with price formatting', () {
      final json = {
        'id': 'p1234567-0000-0000-0000-000000000001',
        'categoryId': 'c8a32991-3832-475f-9dc2-6cb1a8b98211',
        'categoryNameUz': 'Oʻgʻitlar',
        'nameUz': 'Ammiakli selitra',
        'nameRu': 'Аммиачная селитра',
        'brandName': 'MAXAM-CHIRCHIQ',
        'activeOffersCount': 3,
        'minPrice': 175000.0,
        'maxPrice': 185000.0,
        'currency': 'UZS',
        'defaultUnitCode': 'BAG_50KG',
      };

      final product = CatalogProductSummary.fromJson(json);
      expect(product.id, equals('p1234567-0000-0000-0000-000000000001'));
      expect(product.brandName, equals('MAXAM-CHIRCHIQ'));
      expect(product.activeOffersCount, equals(3));
      expect(product.formatPriceRange(), contains('175 000'));
      expect(product.formatPriceRange(), contains('185 000 UZS'));
    });
  });

  group('PageEnvelope', () {
    test('parses paginated content correctly', () {
      final json = {
        'content': [
          {
            'id': 'cat-1',
            'code': 'FERTILIZER',
            'uzName': 'Oʻgʻitlar',
            'ruName': 'Удобрения',
            'isActive': true,
          }
        ],
        'pageNumber': 0,
        'pageSize': 20,
        'totalElements': 1,
        'totalPages': 1,
        'isLast': true,
      };

      final page = PageEnvelope.fromJson(json, (item) => CategoryModel.fromJson(item));
      expect(page.content.length, equals(1));
      expect(page.content.first.code, equals('FERTILIZER'));
      expect(page.totalElements, equals(1));
      expect(page.isLast, isTrue);
      expect(page.hasNextPage, isFalse);
    });
  });

  group('UserSession', () {
    test('correctly assesses expiry', () {
      final active = UserSession(
        userId: 'u1',
        phoneNumber: '+998901234567',
        accessToken: 'valid.token',
        expiresAt: DateTime.now().add(const Duration(minutes: 10)),
        roles: const ['BUYER'],
      );
      expect(active.isExpired, isFalse);
      expect(active.hasRole('BUYER'), isTrue);
      expect(active.hasRole('ADMIN'), isFalse);

      final expired = UserSession(
        userId: 'u2',
        phoneNumber: '+998901234567',
        accessToken: 'expired.token',
        expiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
      );
      expect(expired.isExpired, isTrue);
    });
  });

  group('FarmModel & FieldModel', () {
    test('parses FarmModel and FieldModel correctly', () {
      final farmJson = {
        'id': 'f1234567-0000-0000-0000-000000000001',
        'name': 'Baraka Agrofirma',
        'region': 'Toshkent viloyati',
        'district': 'Yangiyoʻl tumani',
        'totalAreaHa': '25.5',
        'legalType': 'FERMER_XOJALIGI',
      };
      final farm = FarmModel.fromJson(farmJson);
      expect(farm.name, equals('Baraka Agrofirma'));
      expect(farm.region, equals('Toshkent viloyati'));
      expect(farm.totalAreaHa, equals('25.5'));

      final fieldJson = {
        'id': 'fld-01',
        'farmId': farm.id,
        'name': '1-Maydon (Shimoliy)',
        'area': '5.0',
        'areaUnit': 'HA',
        'notes': 'Tomchilatib sugʻorish oʻrnatilgan',
      };
      final field = FieldModel.fromJson(fieldJson);
      expect(field.name, equals('1-Maydon (Shimoliy)'));
      expect(field.areaUnit, equals('HA'));
      expect(field.farmId, equals(farm.id));
    });
  });

  group('ShipmentRequestModel & CarrierProfileModel', () {
    test('parses ShipmentRequestModel and CarrierProfileModel correctly', () {
      final reqJson = {
        'id': 's1234567-0000-0000-0000-000000000001',
        'requestNumber': 'SHP-2026-001',
        'cargoDescription': 'Pomidor hosili (yogʻoch yashiklarda)',
        'cargoWeightKg': 5000.0,
        'originRegion': 'Toshkent viloyati',
        'originDistrict': 'Yangiyoʻl tumani',
        'destinationRegion': 'Fargʻona viloyati',
        'destinationDistrict': 'Qoʻqon shahri',
        'status': 'REQUESTED',
      };
      final req = ShipmentRequestModel.fromJson(reqJson);
      expect(req.requestNumber, equals('SHP-2026-001'));
      expect(req.cargoWeightKg, equals(5000.0));
      expect(req.status, equals('REQUESTED'));

      final carrierJson = {
        'id': 'c1234567-0000-0000-0000-000000000001',
        'userId': 'u-carrier-01',
        'companyName': 'Isuzu Express Trans',
        'licenseNumber': 'LIC-UZ-99812',
        'verificationStatus': 'VERIFIED',
      };
      final carrier = CarrierProfileModel.fromJson(carrierJson);
      expect(carrier.companyName, equals('Isuzu Express Trans'));
      expect(carrier.verificationStatus, equals('VERIFIED'));
    });
  });

  group('CropDiseaseDiagnosisModel', () {
    test('parses diagnosis JSON with confidence formatting and status helpers', () {
      final diagJson = {
        'id': 'diag-001',
        'userId': 'user-001',
        'farmId': 'farm-001',
        'cropType': 'TOMATO',
        'status': 'COMPLETED',
        'conditionName': 'Fitoftoroz (Late Blight)',
        'conditionCode': 'TOMATO_LATE_BLIGHT',
        'confidenceScore': 0.9420,
        'isHealthy': false,
        'severity': 'HIGH',
        'agronomicAdvice': 'Tomchilatib sugʻorishga oʻting',
        'culturalControls': 'Zararlangan barglarni olib tashlang',
        'modelName': 'Hosil-CropVision-Sandbox',
        'modelVersion': '1.0.0-dev',
        'isSimulated': true,
        'disclaimer': 'Tashxis dastlabki maslahatdir',
      };

      final model = CropDiseaseDiagnosisModel.fromJson(diagJson);
      expect(model.id, equals('diag-001'));
      expect(model.cropType, equals('TOMATO'));
      expect(model.isCompleted, isTrue);
      expect(model.isHealthy, isFalse);
      expect(model.severity, equals('HIGH'));
      expect(model.confidencePercentage, equals('94.2%'));
      expect(model.isSimulated, isTrue);
    });
  });

  group('Equipment & Leasing Models', () {
    test('parses equipment, application, contract, and repayment schedule models correctly', () {
      final eqJson = {
        'id': 'eq-001',
        'ownerUserId': 'u-supp-01',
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
        'minDownPaymentPercent': 20.0,
        'minTermMonths': 12,
        'maxTermMonths': 36,
        'availabilityStatus': 'AVAILABLE',
        'publicationStatus': 'PUBLISHED',
      };
      final eq = EquipmentListingModel.fromJson(eqJson);
      expect(eq.title, equals('Belarus 82.1'));
      expect(eq.isAvailable, isTrue);
      expect(eq.formattedMarketValue, contains('240.0 mln UZS'));

      final appJson = {
        'id': 'app-001',
        'applicationNumber': 'LAP-2026-1001',
        'applicantUserId': 'u-farm-01',
        'equipmentId': 'eq-001',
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
      };
      final app = LeasingApplicationModel.fromJson(appJson);
      expect(app.applicationNumber, equals('LAP-2026-1001'));
      expect(app.isApproved, isTrue);
      expect(app.statusDisplayUz, equals('Maʼqullandi'));

      final contractJson = {
        'id': 'cnt-001',
        'contractNumber': 'LCT-2026-5001',
        'applicationId': 'app-001',
        'equipmentId': 'eq-001',
        'lesseeUserId': 'u-farm-01',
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
        'isSimulated': true,
      };
      final contract = LeasingContractModel.fromJson(contractJson);
      expect(contract.contractNumber, equals('LCT-2026-5001'));
      expect(contract.isActive, isTrue);

      final scheduleJson = {
        'id': 'sch-001',
        'contractId': 'cnt-001',
        'installmentNumber': 1,
        'dueDate': '2026-11-22',
        'principalAmount': 7500000.0,
        'interestAmount': 2700000.0,
        'totalInstallment': 10200000.0,
        'currency': 'UZS',
        'status': 'PENDING',
      };
      final schedule = RepaymentScheduleItemModel.fromJson(scheduleJson);
      expect(schedule.installmentNumber, equals(1));
      expect(schedule.isPending, isTrue);
    });
  });

  group('ReputationModels', () {
    test('parses ReviewModel and ReviewResponseModel correctly', () {
      final json = {
        'id': 'rev-001',
        'orderId': 'ord-001',
        'orderItemId': null,
        'authorId': 'u-buyer-01',
        'targetUserId': 'u-seller-01',
        'targetListingId': null,
        'reviewType': 'BUYER_TO_SELLER',
        'overallRating': 5,
        'dimensionScores': {'accuracy': 5, 'communication': 4, 'fulfillment': 5},
        'commentary': 'Zoʻr mahsulot va tez yetkazib berish!',
        'status': 'PUBLISHED',
        'counterpartyBlind': false,
        'publishedAt': '2026-10-22T10:00:00Z',
        'createdAt': '2026-10-22T09:00:00Z',
        'rebuttal': {
          'id': 'reb-001',
          'reviewId': 'rev-001',
          'authorId': 'u-seller-01',
          'responseText': 'Xaridingiz uchun rahmat, doim xizmatdamiz!',
          'createdAt': '2026-10-22T11:00:00Z',
        },
      };

      final review = ReviewModel.fromJson(json);
      expect(review.id, equals('rev-001'));
      expect(review.overallRating, equals(5));
      expect(review.dimensionScores?['accuracy'], equals(5));
      expect(review.rebuttal?.responseText, contains('rahmat'));

      final serialized = review.toJson();
      expect(serialized['id'], equals('rev-001'));
      expect(serialized['overallRating'], equals(5));
    });

    test('UserReputationModel formats displayBadge correctly', () {
      final rep = UserReputationModel(
        userId: 'u-seller-01',
        roleContext: 'SELLER',
        averageRating: 4.8,
        totalReviews: 34,
        totalCompletedOrders: 142,
        dimensionAverages: {'accuracy': 4.9, 'communication': 4.7},
      );

      expect(rep.displayBadge, equals('⭐ 4.8 (34 ta fikr) · 142 bitim'));

      final json = rep.toJson();
      final restored = UserReputationModel.fromJson(json);
      expect(restored.averageRating, equals(4.8));
      expect(restored.totalCompletedOrders, equals(142));
    });

    test('ProductReputationModel parses and formats displayBadge', () {
      final prep = ProductReputationModel(
        targetListingId: 'listing-001',
        averageRating: 4.5,
        totalReviews: 12,
      );

      expect(prep.displayBadge, equals('⭐ 4.5 (12 ta sharh)'));
    });
  });
}
