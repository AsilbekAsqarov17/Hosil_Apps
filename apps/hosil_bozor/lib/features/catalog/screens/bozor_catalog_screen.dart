import 'package:flutter/material.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../state/catalog_notifier.dart';
import 'bozor_product_detail_screen.dart';

/// Screen 2: Hosil Bozor Marketplace Catalog & Discovery Screen.
/// Vertical slice connecting to real backend endpoints:
/// - GET /api/v1/market/catalog/categories
/// - GET /api/v1/market/catalog/products
class BozorCatalogScreen extends StatefulWidget {
  final CatalogNotifier notifier;
  final CatalogRepository repository;

  const BozorCatalogScreen({
    super.key,
    required this.notifier,
    required this.repository,
  });

  @override
  State<BozorCatalogScreen> createState() => _BozorCatalogScreenState();
}

class _BozorCatalogScreenState extends State<BozorCatalogScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (widget.notifier.status == CatalogStatus.initial) {
      widget.notifier.init();
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      widget.notifier.loadNextPage();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.notifier,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hosil Bozor • Marketplace',
                  style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
                ),
                const Text(
                  'Qishloq Xoʻjaligi Bozori',
                  style: HosilTypography.titleLarge,
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_outlined),
                tooltip: 'Yangilash',
                onPressed: widget.notifier.refresh,
              ),
            ],
          ),
          body: RefreshIndicator(
            color: HosilColors.greenPrimary,
            onRefresh: widget.notifier.refresh,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Top Search & Filter Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      HosilSpacing.s16,
                      HosilSpacing.s12,
                      HosilSpacing.s16,
                      HosilSpacing.s8,
                    ),
                    child: HosilSearchBar(
                      hintText: 'Mahsulot nomi yoki brend boʻyicha qidiruv...',
                      initialValue: widget.notifier.searchQuery,
                      onSubmitted: widget.notifier.setSearchQuery,
                      onClear: () => widget.notifier.setSearchQuery(''),
                    ),
                  ),
                ),

                // Horizontal Category Chips Bar
                if (widget.notifier.categories.isNotEmpty)
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 58,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s16, vertical: 4),
                        itemCount: widget.notifier.categories.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(width: HosilSpacing.s8),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            final isAllSelected = widget.notifier.selectedCategoryId == null;
                            return ChoiceChip(
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              label: const Text('Barchasi'),
                              selected: isAllSelected,
                              onSelected: (_) => widget.notifier.selectCategory(null),
                              selectedColor: HosilColors.greenSurface,
                              labelStyle: TextStyle(
                                color: isAllSelected ? HosilColors.greenDark : HosilColors.slate700,
                                fontWeight: isAllSelected ? FontWeight.w700 : FontWeight.w500,
                                fontSize: 13,
                              ),
                            );
                          }

                          final category = widget.notifier.categories[index - 1];
                          final isSelected = widget.notifier.selectedCategoryId == category.id;
                          return ChoiceChip(
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            avatar: Icon(
                              _getCategoryIcon(category.code),
                              size: 16,
                              color: isSelected ? HosilColors.greenPrimary : HosilColors.slate500,
                            ),
                            label: Text(category.uzName),
                            selected: isSelected,
                            onSelected: (_) => widget.notifier.selectCategory(category.id),
                            selectedColor: HosilColors.greenSurface,
                            labelStyle: TextStyle(
                              color: isSelected ? HosilColors.greenDark : HosilColors.slate700,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              fontSize: 13,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                // Main Content Body based on CatalogStatus
                _buildSliverContent(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSliverContent() {
    final notifier = widget.notifier;

    if (notifier.isLoading && notifier.products.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: HosilLoadingIndicator(message: 'Katalog mahsulotlari yuklanmoqda...'),
      );
    }

    if (notifier.status == CatalogStatus.error && notifier.products.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: HosilErrorState(
          title: notifier.isNetworkError ? 'Aloqa uzildi' : 'Xatolik yuz berdi',
          message: notifier.errorMessage ?? 'Maʼlumotlarni yuklab boʻlmadi',
          isNetworkError: notifier.isNetworkError,
          onRetry: notifier.refresh,
        ),
      );
    }

    if (notifier.status == CatalogStatus.empty || notifier.products.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: HosilEmptyState(
          icon: Icons.search_off_outlined,
          title: 'Mahsulotlar topilmadi',
          description: notifier.searchQuery.isNotEmpty
              ? '"${notifier.searchQuery}" boʻyicha hech qanday mahsulot mavjud emas.'
              : 'Tanlangan toifada hozircha mahsulotlar kiritilmagan.',
          actionLabel: 'Filtrni tozalash',
          onAction: () {
            notifier.selectCategory(null);
            notifier.setSearchQuery('');
          },
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(HosilSpacing.s16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            if (index == notifier.products.length) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: HosilSpacing.s16),
                child: Center(
                  child: notifier.isLoadingMore
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.0),
                        )
                      : const SizedBox.shrink(),
                ),
              );
            }

            final product = notifier.products[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: HosilSpacing.s12),
              child: _buildProductCard(product),
            );
          },
          childCount: notifier.products.length + (notifier.hasMore ? 1 : 0),
        ),
      ),
    );
  }

  Widget _buildProductCard(CatalogProductSummary product) {
    return HosilCard(
      onTap: () => _openDetail(product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (product.categoryNameUz != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: HosilColors.greenSurface,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    product.categoryNameUz!,
                    style: const TextStyle(
                      color: HosilColors.greenDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: HosilColors.slate100,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: HosilColors.slate200),
                ),
                child: Text(
                  '${product.activeOffersCount} ta taklif',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: HosilColors.slate700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: HosilSpacing.s12),
          Text(product.nameUz, style: HosilTypography.titleMedium),
          if (product.brandName != null && product.brandName!.isNotEmpty) ...[
            const SizedBox(height: HosilSpacing.s4),
            Text(
              'Brend: ${product.brandName}',
              style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
            ),
          ],
          if (product.activeSubstance != null && product.activeSubstance!.isNotEmpty) ...[
            const SizedBox(height: HosilSpacing.s2),
            Text(
              'Modda: ${product.activeSubstance}',
              style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate500, fontSize: 12),
            ),
          ],
          const SizedBox(height: HosilSpacing.s16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Narxi (${product.defaultUnitCode ?? 'birlik'})',
                      style: HosilTypography.labelSmall.copyWith(color: HosilColors.slate500),
                    ),
                    Text(
                      product.formatPriceRange(),
                      style: HosilTypography.tabular(
                        HosilTypography.titleMedium.copyWith(color: HosilColors.greenDark),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: HosilSpacing.s12),
              HosilButton(
                label: 'Batafsil',
                variant: HosilButtonVariant.outlined,
                onPressed: () => _openDetail(product),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openDetail(CatalogProductSummary product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BozorProductDetailScreen(
          productId: product.id,
          productName: product.nameUz,
          repository: widget.repository,
        ),
      ),
    );
  }

  static IconData _getCategoryIcon(String code) {
    return switch (code.toUpperCase()) {
      'FERTILIZER' => Icons.science_outlined,
      'SEEDS' => Icons.spa_outlined,
      'MACHINERY' => Icons.agriculture_outlined,
      'HARVEST' => Icons.grass_outlined,
      _ => Icons.category_outlined,
    };
  }
}
