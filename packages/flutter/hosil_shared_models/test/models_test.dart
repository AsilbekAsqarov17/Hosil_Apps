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
}
