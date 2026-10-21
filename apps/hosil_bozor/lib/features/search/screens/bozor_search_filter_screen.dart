import 'package:flutter/material.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../catalog/screens/bozor_product_detail_screen.dart';
import '../../catalog/state/catalog_notifier.dart';

/// Screen 3: Search & Multi-Facet Filtering (BOZOR-SCR-03).
/// Allows buyers to search marketplace listings live by keyword and filter by category, region, and sort order.
class BozorSearchFilterScreen extends StatefulWidget {
  final CatalogNotifier notifier;
  final CatalogRepository repository;
  final VoidCallback? onApply;

  const BozorSearchFilterScreen({
    super.key,
    required this.notifier,
    required this.repository,
    this.onApply,
  });

  @override
  State<BozorSearchFilterScreen> createState() => _BozorSearchFilterScreenState();
}

class _BozorSearchFilterScreenState extends State<BozorSearchFilterScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;
  String _selectedRegion = 'Barchasi';
  String _selectedGrade = 'Barchasi';
  String _selectedSort = 'Eng yangi';

  static const List<String> _regions = [
    'Barchasi',
    'Toshkent viloyati',
    'Fargʻona vodiysi',
    'Samarqand viloyati',
    'Buxoro viloyati',
    'Qashqadaryo viloyati',
    'Surxondaryo viloyati',
  ];

  static const List<String> _qualityGrades = [
    'Barchasi',
    'Oliy (Premium)',
    '1-nav (Standard)',
    '2-nav (Qayta ishlash)',
  ];

  static const List<String> _sortOptions = [
    'Eng yangi',
    'Arzondan qimmatga',
    'Qimmatdan arzonga',
    'Sotuvchi reytingi',
  ];

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.notifier.searchQuery;
    _selectedCategory = widget.notifier.selectedCategoryId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchSubmitted(String query) {
    widget.notifier.setSearchQuery(query.trim());
  }

  void _onCategorySelected(String? categoryId) {
    setState(() => _selectedCategory = categoryId);
    widget.notifier.selectCategory(categoryId);
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedCategory = null;
      _selectedRegion = 'Barchasi';
      _selectedGrade = 'Barchasi';
      _selectedSort = 'Eng yangi';
    });
    widget.notifier.setSearchQuery('');
    widget.notifier.selectCategory(null);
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

  void _openFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(HosilSpacing.s16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + HosilSpacing.s16,
            left: HosilSpacing.s16,
            right: HosilSpacing.s16,
            top: HosilSpacing.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Qoʻshimcha Filtrlar', style: HosilTypography.titleLarge),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: HosilSpacing.s12),
              const Text('Hudud boʻyicha', style: HosilTypography.titleMedium),
              const SizedBox(height: HosilSpacing.s8),
              Wrap(
                spacing: HosilSpacing.s8,
                runSpacing: HosilSpacing.s8,
                children: _regions.map((reg) {
                  final isSelected = _selectedRegion == reg;
                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    label: Text(reg),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setModalState(() => _selectedRegion = reg);
                        setState(() => _selectedRegion = reg);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: HosilSpacing.s16),
              const Text('Sifat navi', style: HosilTypography.titleMedium),
              const SizedBox(height: HosilSpacing.s8),
              Wrap(
                spacing: HosilSpacing.s8,
                runSpacing: HosilSpacing.s8,
                children: _qualityGrades.map((grade) {
                  final isSelected = _selectedGrade == grade;
                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    label: Text(grade),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setModalState(() => _selectedGrade = grade);
                        setState(() => _selectedGrade = grade);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: HosilSpacing.s16),
              const Text('Saralash', style: HosilTypography.titleMedium),
              const SizedBox(height: HosilSpacing.s8),
              Wrap(
                spacing: HosilSpacing.s8,
                runSpacing: HosilSpacing.s8,
                children: _sortOptions.map((opt) {
                  final isSelected = _selectedSort == opt;
                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    label: Text(opt),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setModalState(() => _selectedSort = opt);
                        setState(() => _selectedSort = opt);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: HosilSpacing.s24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _resetFilters();
                        Navigator.pop(ctx);
                      },
                      child: const Text('Tozalash'),
                    ),
                  ),
                  const SizedBox(width: HosilSpacing.s12),
                  Expanded(
                    child: HosilButton(
                      label: 'Qoʻllash',
                      onPressed: () {
                        Navigator.pop(ctx);
                        _onSearchSubmitted(_searchController.text);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.notifier,
      builder: (context, _) {
        final notifier = widget.notifier;
        final categories = notifier.categories;
        final products = notifier.products;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hosil Bozor • BOZOR-SCR-03',
                  style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
                ),
                const Text(
                  'Qidiruv va Kengaytirilgan Filtrlar',
                  style: HosilTypography.titleLarge,
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.tune),
                tooltip: 'Filtrlar',
                onPressed: _openFilterModal,
              ),
              TextButton(
                onPressed: _resetFilters,
                child: const Text('Tozalash', style: TextStyle(color: HosilColors.slate700)),
              ),
            ],
          ),
          body: Column(
            children: [
              // Search Input Box
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HosilSpacing.s16,
                  HosilSpacing.s12,
                  HosilSpacing.s16,
                  HosilSpacing.s8,
                ),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _onSearchSubmitted,
                  decoration: InputDecoration(
                    hintText: 'Mahsulot nomi yoki taʼminotchi...',
                    prefixIcon: const Icon(Icons.search, color: HosilColors.slate500),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: HosilColors.slate400),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchSubmitted('');
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: HosilColors.slate50,
                    contentPadding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s16, vertical: HosilSpacing.s12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(HosilSpacing.s8),
                      borderSide: const BorderSide(color: HosilColors.slate200),
                    ),
                  ),
                  onChanged: (val) {
                    setState(() {});
                  },
                ),
              ),

              // Category Choice Chips Row (Anti-overflow height & compact density)
              if (categories.isNotEmpty)
                SizedBox(
                  height: 58,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s16, vertical: 4),
                    itemCount: categories.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(width: HosilSpacing.s8),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        final isSelected = _selectedCategory == null;
                        return ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          label: const Text('Barchasi'),
                          selected: isSelected,
                          onSelected: (_) => _onCategorySelected(null),
                          selectedColor: HosilColors.greenSurface,
                          labelStyle: TextStyle(
                            color: isSelected ? HosilColors.greenDark : HosilColors.slate700,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            fontSize: 13,
                          ),
                        );
                      }
                      final cat = categories[index - 1];
                      final isSelected = _selectedCategory == cat.id;
                      return ChoiceChip(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        label: Text(cat.uzName),
                        selected: isSelected,
                        onSelected: (_) => _onCategorySelected(cat.id),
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

              // Results Count / Status Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s16, vertical: HosilSpacing.s8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      notifier.isLoading
                          ? 'Qidirilmoqda...'
                          : '${products.length} ta mahsulot topildi',
                      style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate600),
                    ),
                    if (_selectedRegion != 'Barchasi' || _selectedGrade != 'Barchasi')
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: HosilColors.greenSurface,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Faol filtrlar mavjud',
                          style: HosilTypography.labelMedium.copyWith(
                            color: HosilColors.greenDark,
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Live Product Results List
              Expanded(
                child: _buildResultsView(notifier, products),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResultsView(CatalogNotifier notifier, List<CatalogProductSummary> products) {
    if (notifier.isLoading && products.isEmpty) {
      return const Center(
        child: HosilLoadingIndicator(message: 'Qidiruv natijalari yuklanmoqda...'),
      );
    }

    if (notifier.status == CatalogStatus.error && products.isEmpty) {
      return Center(
        child: HosilErrorState(
          title: notifier.isNetworkError ? 'Aloqa uzildi' : 'Xatolik yuz berdi',
          message: notifier.errorMessage ?? 'Qidiruv maʼlumotlarini olib boʻlmadi',
          isNetworkError: notifier.isNetworkError,
          onRetry: notifier.refresh,
        ),
      );
    }

    if (products.isEmpty) {
      return Center(
        child: HosilEmptyState(
          icon: Icons.search_off_outlined,
          title: 'Mahsulotlar topilmadi',
          description: _searchController.text.isNotEmpty
              ? '"${_searchController.text}" boʻyicha hech qanday mahsulot topilmadi.'
              : 'Tanlangan filtrlar boʻyicha mahsulotlar mavjud emas.',
          actionLabel: 'Qidiruvni tozalash',
          onAction: _resetFilters,
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(HosilSpacing.s16),
      itemCount: products.length,
      separatorBuilder: (_, __) => const SizedBox(height: HosilSpacing.s12),
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildProductCard(product);
      },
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Narx diapazoni', style: HosilTypography.labelMedium),
                  const SizedBox(height: 2),
                  if (product.minPrice != null)
                    Text(
                      product.formatPriceRange(),
                      style: HosilTypography.titleMedium.copyWith(
                        color: HosilColors.greenPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  else
                    const Text(
                      'Narx belgilanmagan',
                      style: TextStyle(
                        color: HosilColors.slate500,
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
              const Icon(Icons.arrow_forward, color: HosilColors.slate400, size: 20),
            ],
          ),
        ],
      ),
    );
  }
}
