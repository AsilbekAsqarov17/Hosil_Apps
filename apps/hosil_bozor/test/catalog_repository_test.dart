import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_bozor/data/repositories/catalog_repository.dart';

void main() {
  group('HttpCatalogRepository', () {
    test('getCategories maps CategoryModel list correctly', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/market/catalog/categories'));
        return http.Response(
          jsonEncode([
            {
              'id': 'cat-1',
              'parentId': null,
              'code': 'FERTILIZER',
              'uzName': 'Oʻgʻitlar',
              'ruName': 'Удобрения',
              'sortOrder': 1,
              'categoryType': 'AGRICULTURAL_INPUT',
              'isActive': true,
            },
            {
              'id': 'cat-2',
              'parentId': null,
              'code': 'SEEDS',
              'uzName': 'Urugʻlar',
              'ruName': 'Семена',
              'sortOrder': 2,
              'categoryType': 'AGRICULTURAL_INPUT',
              'isActive': true,
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = HosilApiClient(httpClient: mockClient);
      final repository = HttpCatalogRepository(apiClient: apiClient);

      final categories = await repository.getCategories();
      expect(categories.length, equals(2));
      expect(categories[0].code, equals('FERTILIZER'));
      expect(categories[1].code, equals('SEEDS'));
    });

    test('getProducts parses PageEnvelope and product summaries', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/market/catalog/products'));
        expect(request.url.queryParameters['search'], equals('selitra'));
        return http.Response(
          jsonEncode({
            'content': [
              {
                'id': 'prod-1',
                'categoryId': 'cat-1',
                'nameUz': 'Ammiakli selitra',
                'brandName': 'MAXAM-CHIRCHIQ',
                'activeOffersCount': 2,
                'minPrice': 175000.0,
                'maxPrice': 180000.0,
                'currency': 'UZS',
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
      });

      final apiClient = HosilApiClient(httpClient: mockClient);
      final repository = HttpCatalogRepository(apiClient: apiClient);

      final page = await repository.getProducts(search: 'selitra');
      expect(page.content.length, equals(1));
      expect(page.content.first.nameUz, equals('Ammiakli selitra'));
      expect(page.content.first.activeOffersCount, equals(2));
      expect(page.isLast, isTrue);
    });

    test('getProductDetail parses full product details', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/market/catalog/products/prod-1'));
        return http.Response(
          jsonEncode({
            'id': 'prod-1',
            'categoryId': 'cat-1',
            'categoryCode': 'FERTILIZER',
            'categoryNameUz': 'Oʻgʻitlar',
            'nameUz': 'Ammiakli selitra',
            'brandName': 'MAXAM-CHIRCHIQ',
            'activeSubstance': 'Azot (N) 34.4%',
            'description': 'Yuqori samarali azotli mineral oʻgʻit.',
            'isActive': true,
            'activeOffersCount': 2,
            'minPrice': 175000.0,
            'maxPrice': 180000.0,
            'currency': 'UZS',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = HosilApiClient(httpClient: mockClient);
      final repository = HttpCatalogRepository(apiClient: apiClient);

      final detail = await repository.getProductDetail('prod-1');
      expect(detail.id, equals('prod-1'));
      expect(detail.brandName, equals('MAXAM-CHIRCHIQ'));
      expect(detail.activeSubstance, contains('34.4%'));
    });
  });
}
