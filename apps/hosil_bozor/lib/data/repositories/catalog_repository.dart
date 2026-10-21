import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';

/// Repository interface for catalog discovery on Hosil Bozor.
abstract class CatalogRepository {
  Future<List<CategoryModel>> getCategories({String? categoryType});
  Future<PageEnvelope<CatalogProductSummary>> getProducts({
    String? categoryId,
    String? search,
    int page = 0,
    int size = 20,
  });
  Future<CatalogProductDetail> getProductDetail(String productId);
  Future<PageEnvelope<PublicSellerOffer>> getProductOffers(
    String productId, {
    String? region,
    int page = 0,
    int size = 20,
  });
}

/// Production implementation of CatalogRepository backed by HosilApiClient.
class HttpCatalogRepository implements CatalogRepository {
  final HosilApiClient _apiClient;

  HttpCatalogRepository({HosilApiClient? apiClient})
      : _apiClient = apiClient ?? HosilApiClient();

  @override
  Future<List<CategoryModel>> getCategories({String? categoryType}) async {
    final queryParams = <String, dynamic>{};
    if (categoryType != null && categoryType.isNotEmpty) {
      queryParams['categoryType'] = categoryType;
    }

    final list = await _apiClient.getJsonList(
      '/market/catalog/categories',
      queryParameters: queryParams,
    );

    return list
        .whereType<Map<String, dynamic>>()
        .map((json) => CategoryModel.fromJson(json))
        .toList();
  }

  @override
  Future<PageEnvelope<CatalogProductSummary>> getProducts({
    String? categoryId,
    String? search,
    int page = 0,
    int size = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'size': size,
    };
    if (categoryId != null && categoryId.isNotEmpty) {
      queryParams['categoryId'] = categoryId;
    }
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }

    final json = await _apiClient.getJsonMap(
      '/market/catalog/products',
      queryParameters: queryParams,
    );

    return PageEnvelope.fromJson(
      json,
      (itemJson) => CatalogProductSummary.fromJson(itemJson),
    );
  }

  @override
  Future<CatalogProductDetail> getProductDetail(String productId) async {
    final json = await _apiClient.getJsonMap('/market/catalog/products/$productId');
    return CatalogProductDetail.fromJson(json);
  }

  @override
  Future<PageEnvelope<PublicSellerOffer>> getProductOffers(
    String productId, {
    String? region,
    int page = 0,
    int size = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'size': size,
    };
    if (region != null && region.isNotEmpty) {
      queryParams['region'] = region;
    }

    final json = await _apiClient.getJsonMap(
      '/market/catalog/products/$productId/offers',
      queryParameters: queryParams,
    );

    return PageEnvelope.fromJson(
      json,
      (itemJson) => PublicSellerOffer.fromJson(itemJson),
    );
  }
}
