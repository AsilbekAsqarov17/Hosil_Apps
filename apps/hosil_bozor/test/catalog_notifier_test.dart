import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import 'package:hosil_bozor/data/repositories/catalog_repository.dart';
import 'package:hosil_bozor/features/catalog/state/catalog_notifier.dart';

class FakeCatalogRepository implements CatalogRepository {
  List<CategoryModel> categoriesResult = [];
  PageEnvelope<CatalogProductSummary> productsResult = const PageEnvelope(
    content: [],
    pageNumber: 0,
    pageSize: 20,
    totalElements: 0,
    totalPages: 1,
    isLast: true,
  );
  bool shouldThrowError = false;

  @override
  Future<List<CategoryModel>> getCategories({String? categoryType}) async {
    if (shouldThrowError) throw Exception('Server error');
    return categoriesResult;
  }

  @override
  Future<PageEnvelope<CatalogProductSummary>> getProducts({
    String? categoryId,
    String? search,
    int page = 0,
    int size = 20,
  }) async {
    if (shouldThrowError) throw Exception('Server error');
    return productsResult;
  }

  @override
  Future<CatalogProductDetail> getProductDetail(String productId) async {
    throw UnimplementedError();
  }

  @override
  Future<PageEnvelope<PublicSellerOffer>> getProductOffers(
    String productId, {
    String? region,
    int page = 0,
    int size = 20,
  }) async {
    throw UnimplementedError();
  }
}

void main() {
  group('CatalogNotifier', () {
    late FakeCatalogRepository fakeRepo;
    late CatalogNotifier notifier;

    setUp(() {
      fakeRepo = FakeCatalogRepository();
      notifier = CatalogNotifier(repository: fakeRepo);
    });

    test('init transitions from loading to loaded when products exist', () async {
      fakeRepo.categoriesResult = [
        const CategoryModel(
          id: 'cat-1',
          code: 'FERTILIZER',
          uzName: 'Oʻgʻitlar',
          ruName: 'Удобрения',
          isActive: true,
        ),
      ];
      fakeRepo.productsResult = const PageEnvelope(
        content: [
          CatalogProductSummary(
            id: 'prod-1',
            categoryId: 'cat-1',
            nameUz: 'Ammiakli selitra',
          ),
        ],
        pageNumber: 0,
        pageSize: 20,
        totalElements: 1,
        totalPages: 1,
        isLast: true,
      );

      expect(notifier.status, equals(CatalogStatus.initial));

      final initFuture = notifier.init();
      expect(notifier.status, equals(CatalogStatus.loading));

      await initFuture;
      expect(notifier.status, equals(CatalogStatus.loaded));
      expect(notifier.categories.length, equals(1));
      expect(notifier.products.length, equals(1));
    });

    test('init transitions to empty when no products match', () async {
      fakeRepo.categoriesResult = [];
      fakeRepo.productsResult = const PageEnvelope(
        content: [],
        pageNumber: 0,
        pageSize: 20,
        totalElements: 0,
        totalPages: 1,
        isLast: true,
      );

      await notifier.init();
      expect(notifier.status, equals(CatalogStatus.empty));
      expect(notifier.products, isEmpty);
    });

    test('init transitions to error on repository failure', () async {
      fakeRepo.shouldThrowError = true;

      await notifier.init();
      expect(notifier.status, equals(CatalogStatus.error));
      expect(notifier.errorMessage, isNotNull);
    });

    test('selectCategory toggles selection and refreshes', () async {
      fakeRepo.productsResult = const PageEnvelope(
        content: [
          CatalogProductSummary(id: 'prod-1', categoryId: 'cat-1', nameUz: 'Selitra'),
        ],
        pageNumber: 0,
        pageSize: 20,
        totalElements: 1,
        totalPages: 1,
        isLast: true,
      );

      await notifier.selectCategory('cat-1');
      expect(notifier.selectedCategoryId, equals('cat-1'));

      // Tapping the same category unselects it
      await notifier.selectCategory('cat-1');
      expect(notifier.selectedCategoryId, isNull);
    });
  });
}
