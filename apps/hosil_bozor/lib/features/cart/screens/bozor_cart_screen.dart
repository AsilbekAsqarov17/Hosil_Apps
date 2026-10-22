import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'bozor_payment_sheet.dart';

/// Screen 7: Multi-Item Single-Seller Cart & Checkout Preview (BOZOR-SCR-07).
/// Implements the single-seller cart constraint and shows honest cart state.
class BozorCartScreen extends StatelessWidget {
  final HosilApiClient? apiClient;
  final VoidCallback? onBrowseCatalog;

  const BozorCartScreen({
    super.key,
    this.apiClient,
    this.onBrowseCatalog,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hosil Bozor • BOZOR-SCR-07',
              style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
            ),
            const Text(
              'Xarid Savati',
              style: HosilTypography.titleLarge,
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(HosilSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Single-Seller Constraint Banner (BOZOR-SCR-07 specification)
            Container(
              padding: const EdgeInsets.all(HosilSpacing.s12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(HosilSpacing.s8),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: Color(0xFF2563EB), size: 20),
                  const SizedBox(width: HosilSpacing.s8),
                  Expanded(
                    child: Text(
                      'Yagona sotuvchi qoidasi: Hosil Bozor savatida bir vaqtning oʻzida faqat bitta yetkazib beruvchi mahsulotlari saqlanadi. Bu toʻlov va logistika hisob-kitoblarining shaffofligini taʼminlaydi.',
                      style: HosilTypography.labelMedium.copyWith(
                        color: const Color(0xFF1E40AF),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: HosilSpacing.s24),

            // Empty Cart State
            HosilEmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Savatingiz boʻsh',
              description:
                  'Hozircha xarid savatiga hech qanday mahsulot qoʻshilmagan. Bozordagi sertifikatlangan taʼminotchilar va fermerlar takliflarini koʻrib chiqing.',
              actionLabel: 'Katalogga oʻtish',
              onAction: onBrowseCatalog,
            ),

            const SizedBox(height: HosilSpacing.s24),

            // Order summary preview (Disabled/Sample calculation card)
            HosilCard(
              backgroundColor: HosilColors.slate50,
              border: Border.all(color: HosilColors.slate200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Buyurtma hisob-kitobi',
                    style: HosilTypography.titleMedium,
                  ),
                  const SizedBox(height: HosilSpacing.s12),
                  _buildSummaryRow('Mahsulotlar qiymati', '0 UZS'),
                  const SizedBox(height: HosilSpacing.s8),
                  _buildSummaryRow('Yetkazib berish (Hosil Logistika)', 'Kelishiladi'),
                  const Divider(height: HosilSpacing.s24),
                  _buildSummaryRow(
                    'Jami toʻlov',
                    '0 UZS',
                    isTotal: true,
                  ),
                  if (apiClient != null) ...[
                    const SizedBox(height: HosilSpacing.s16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.payment),
                        label: const Text('Sinov toʻlov oynasini ochish (PAY-001)'),
                        onPressed: () {
                          BozorPaymentSheet.show(
                            context,
                            apiClient: apiClient!,
                            orderId: '00000000-0000-0000-0000-000000000001',
                            orderNumber: 'ORD-TEST-001',
                            totalAmount: 350000.0,
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? HosilTypography.titleMedium.copyWith(fontWeight: FontWeight.w700)
              : HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
        ),
        Text(
          value,
          style: isTotal
              ? HosilTypography.titleMedium.copyWith(color: HosilColors.greenPrimary, fontWeight: FontWeight.w700)
              : HosilTypography.labelLarge,
        ),
      ],
    );
  }
}
