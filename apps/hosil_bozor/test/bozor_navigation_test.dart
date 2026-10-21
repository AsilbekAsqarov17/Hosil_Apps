import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import 'package:hosil_bozor/data/repositories/catalog_repository.dart';
import 'package:hosil_bozor/features/catalog/state/catalog_notifier.dart';
import 'package:hosil_bozor/main.dart';

class FakeCatalogRepository implements CatalogRepository {
  @override
  Future<List<CategoryModel>> getCategories({String? categoryType}) async => [
        const CategoryModel(
          id: 'cat-1',
          code: 'FERTILIZER',
          uzName: 'Oʻgʻitlar',
          ruName: 'Удобрения',
          isActive: true,
        ),
      ];

  @override
  Future<PageEnvelope<CatalogProductSummary>> getProducts({
    String? categoryId,
    String? search,
    int page = 0,
    int size = 20,
  }) async =>
      const PageEnvelope(
        content: [
          CatalogProductSummary(
            id: 'p-1',
            categoryId: 'cat-1',
            nameUz: 'Ammiakli selitra',
            activeOffersCount: 1,
            minPrice: 150000,
            maxPrice: 150000,
            currency: 'UZS',
          ),
        ],
        pageNumber: 0,
        pageSize: 20,
        totalElements: 1,
        totalPages: 1,
        isLast: true,
      );

  @override
  Future<CatalogProductDetail> getProductDetail(String productId) async =>
      const CatalogProductDetail(
        id: 'p-1',
        categoryId: 'cat-1',
        nameUz: 'Ammiakli selitra',
      );

  @override
  Future<PageEnvelope<PublicSellerOffer>> getProductOffers(
    String productId, {
    String? region,
    int page = 0,
    int size = 20,
  }) async =>
      const PageEnvelope(
        content: [],
        pageNumber: 0,
        pageSize: 20,
        totalElements: 0,
        totalPages: 0,
        isLast: true,
      );
}

void main() {
  testWidgets('BozorNavigationShell navigates across all 4 primary tabs', (tester) async {
    final repo = FakeCatalogRepository();
    final notifier = CatalogNotifier(repository: repo);

    await tester.pumpWidget(
      HosilBozorApp(
        catalogRepository: repo,
        catalogNotifier: notifier,
      ),
    );
    await tester.pumpAndSettle();

    // Verify Tab 0 (Bozor Catalog)
    expect(find.text('Qishloq Xoʻjaligi Bozori'), findsOneWidget);
    expect(find.text('Ammiakli selitra'), findsOneWidget);

    // Navigate to Tab 1 (Qidiruv)
    await tester.tap(find.byIcon(Icons.search_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Qidiruv va Kengaytirilgan Filtrlar'), findsOneWidget);

    // Navigate to Tab 2 (Savat)
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Xarid Savati'), findsOneWidget);
    expect(find.text('Savatingiz boʻsh'), findsOneWidget);

    // Navigate to Tab 3 (Profil)
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expect(find.text('Profil va Buyurtmalar'), findsOneWidget);
    expect(find.text('Kirish yoki Roʻyxatdan oʻtish'), findsOneWidget);
    expect(find.text('Tasdiqlash kodini olish'), findsOneWidget);
  });
}
