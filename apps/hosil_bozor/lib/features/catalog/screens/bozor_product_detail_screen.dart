import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../../../data/repositories/catalog_repository.dart';

/// Screen 4 & 5: Catalog Product Detail Screen.
/// Displays master product specifications and active verified seller offers.
class BozorProductDetailScreen extends StatefulWidget {
  final String productId;
  final String productName;
  final CatalogRepository repository;

  const BozorProductDetailScreen({
    super.key,
    required this.productId,
    required this.productName,
    required this.repository,
  });

  @override
  State<BozorProductDetailScreen> createState() => _BozorProductDetailScreenState();
}

class _BozorProductDetailScreenState extends State<BozorProductDetailScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  CatalogProductDetail? _detail;
  List<PublicSellerOffer> _offers = [];

  @override
  void initState() {
    super.initState();
    _loadProductData();
  }

  Future<void> _loadProductData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detail = await widget.repository.getProductDetail(widget.productId);
      PageEnvelope<PublicSellerOffer>? offersPage;
      try {
        offersPage = await widget.repository.getProductOffers(widget.productId);
      } catch (_) {
        // Offers endpoint optional if none exist
      }

      setState(() {
        _detail = detail;
        _offers = offersPage?.content ?? [];
        _isLoading = false;
      });
    } on HosilNetworkException catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } on HosilApiException catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.error.message;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Kutilmagan xatolik yuz berdi: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.productName,
          style: HosilTypography.titleLarge,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const HosilLoadingIndicator(message: 'Mahsulot maʼlumotlari yuklanmoqda...');
    }

    if (_errorMessage != null) {
      return HosilErrorState(
        message: _errorMessage!,
        onRetry: _loadProductData,
      );
    }

    final detail = _detail!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(HosilSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          HosilCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (detail.categoryNameUz != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: HosilColors.greenSurface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      detail.categoryNameUz!,
                      style: HosilTypography.labelSmall.copyWith(color: HosilColors.greenDark),
                    ),
                  ),
                  const SizedBox(height: HosilSpacing.s8),
                ],
                Text(
                  detail.nameUz,
                  style: HosilTypography.titleLarge,
                ),
                if (detail.brandName != null) ...[
                  const SizedBox(height: HosilSpacing.s4),
                  Text(
                    'Brend: ${detail.brandName}',
                    style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
                  ),
                ],
                if (detail.activeSubstance != null) ...[
                  const SizedBox(height: HosilSpacing.s4),
                  Text(
                    'Taʼsir etuvchi modda: ${detail.activeSubstance}',
                    style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
                  ),
                ],
                const SizedBox(height: HosilSpacing.s16),
                const Divider(),
                const SizedBox(height: HosilSpacing.s8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Narx oraligʻi',
                          style: HosilTypography.labelSmall.copyWith(color: HosilColors.slate500),
                        ),
                        Text(
                          _formatPriceRange(detail.minPrice, detail.maxPrice, detail.currency),
                          style: HosilTypography.tabular(
                            HosilTypography.titleMedium.copyWith(color: HosilColors.greenDark),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Mavjud takliflar',
                          style: HosilTypography.labelSmall.copyWith(color: HosilColors.slate500),
                        ),
                        Text(
                          '${detail.activeOffersCount} ta',
                          style: HosilTypography.titleMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: HosilSpacing.s24),

          // Technical Description
          if (detail.description != null && detail.description!.isNotEmpty) ...[
            const Text('Tavsif va qoʻllanilishi', style: HosilTypography.titleMedium),
            const SizedBox(height: HosilSpacing.s8),
            HosilCard(
              child: Text(
                detail.description!,
                style: HosilTypography.bodyMedium,
              ),
            ),
            const SizedBox(height: HosilSpacing.s24),
          ],

          // Active Seller Offers List
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tasdiqlangan Taʼminotchilar', style: HosilTypography.titleMedium),
              Text(
                '${_offers.length} ta taklif',
                style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate500),
              ),
            ],
          ),
          const SizedBox(height: HosilSpacing.s8),

          if (_offers.isEmpty)
            const HosilEmptyState(
              icon: Icons.store_outlined,
              title: 'Hozircha sotuvchi takliflari yoʻq',
              description: 'Ushbu mahsulot boʻyicha yaqin orada yangi taʼminotchilar takliflari paydo boʻladi.',
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _offers.length,
              separatorBuilder: (_, __) => const SizedBox(height: HosilSpacing.s8),
              itemBuilder: (context, index) {
                final offer = _offers[index];
                return HosilCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              offer.sellerCompanyName ?? 'Rasmiy Taʼminotchi',
                              style: HosilTypography.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: HosilColors.greenSurface,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'VERIFIED',
                              style: TextStyle(
                                color: HosilColors.greenDark,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: HosilSpacing.s4),
                      Text(
                        offer.locationDescription,
                        style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
                      ),
                      const SizedBox(height: HosilSpacing.s12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Narx (${offer.unitCode})',
                                style: HosilTypography.labelSmall.copyWith(color: HosilColors.slate500),
                              ),
                              Text(
                                '${_formatNumber(offer.price)} ${offer.currency}',
                                style: HosilTypography.tabular(
                                  HosilTypography.titleMedium.copyWith(color: HosilColors.greenDark),
                                ),
                              ),
                            ],
                          ),
                          if (offer.minOrderQuantity != null)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Min. buyurtma',
                                  style: HosilTypography.labelSmall.copyWith(color: HosilColors.slate500),
                                ),
                                Text(
                                  '${offer.minOrderQuantity!.toInt()} ${offer.unitCode}',
                                  style: HosilTypography.bodyMedium,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  static String _formatPriceRange(double? min, double? max, String? currency) {
    if (min == null && max == null) return 'Narx belgilanmagan';
    final curr = currency ?? 'UZS';
    if (min != null && max != null && (min - max).abs() > 0.01) {
      return '${_formatNumber(min)} – ${_formatNumber(max)} $curr';
    }
    return '${_formatNumber(min ?? max!)} $curr';
  }

  static String _formatNumber(double value) {
    final intPart = value.toInt();
    final str = intPart.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }
}
