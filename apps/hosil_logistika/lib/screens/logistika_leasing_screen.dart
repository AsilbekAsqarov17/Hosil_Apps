import 'package:flutter/material.dart';
import 'package:hosil_design_system/hosil_design_system.dart';

/// Screen 14: Agricultural Equipment & Vehicle Leasing Discovery (LOG-SCR-14).
/// Conforms to DEC-013: Educational calculator with disabled submission pending partner bank agreement.
class LogistikaLeasingScreen extends StatefulWidget {
  const LogistikaLeasingScreen({super.key});

  @override
  State<LogistikaLeasingScreen> createState() => _LogistikaLeasingScreenState();
}

class _LogistikaLeasingScreenState extends State<LogistikaLeasingScreen> {
  double _downPaymentPercent = 30.0;
  int _termMonths = 24;
  static const double _samplePriceUzs = 320000000.0; // 320 million UZS for Isuzu Refrijerator

  double get _downPaymentAmount => _samplePriceUzs * (_downPaymentPercent / 100);
  double get _financedAmount => _samplePriceUzs - _downPaymentAmount;
  // Simple indicative interest rate 18% annual
  double get _monthlyPayment {
    const annualRate = 0.18;
    final totalInterest = _financedAmount * annualRate * (_termMonths / 12);
    return (_financedAmount + totalInterest) / _termMonths;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hosil Logistika • LOG-SCR-14',
              style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
            ),
            const Text(
              'Texnika va Avtotransport Lizingi',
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
            // DEC-013 Disclaimer Banner
            Container(
              padding: const EdgeInsets.all(HosilSpacing.s12),
              decoration: BoxDecoration(
                color: HosilColors.amberSurface,
                borderRadius: BorderRadius.circular(HosilSpacing.s8),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: HosilColors.amberDark, size: 22),
                  SizedBox(width: HosilSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DEC-013 Moliyaviy sheriklik holati:',
                          style: TextStyle(fontWeight: FontWeight.w700, color: HosilColors.amberDark, fontSize: 13),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Qishloq xoʻjaligi texnikasi va refrijeratorlar lizingi hamkor tijorat banklari bilan integratsiya bosqichida. Ariza topshirish shartnoma imzolangach ishga tushadi.',
                          style: TextStyle(color: HosilColors.amberDark, fontSize: 12, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: HosilSpacing.s24),

            // Calculator Card
            HosilCard(
              backgroundColor: HosilColors.slate50,
              border: Border.all(color: HosilColors.slate200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Lizing kalkulyatori (Taxminiy hisob)', style: HosilTypography.titleMedium),
                  const SizedBox(height: HosilSpacing.s12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Model:', style: HosilTypography.bodyMedium),
                      Text('Isuzu NPR 75L Refrijerator (5t)', style: HosilTypography.titleMedium.copyWith(fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: HosilSpacing.s8),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Bozor bahosi:', style: HosilTypography.bodyMedium),
                      Text('320 000 000 UZS', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    ],
                  ),
                  const Divider(height: HosilSpacing.s24),

                  // Down payment slider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Boshlangʻich toʻlov:', style: HosilTypography.bodyMedium),
                      Text('${_downPaymentPercent.toInt()}% (${(_downPaymentAmount / 1000000).toStringAsFixed(1)} mln UZS)',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  Slider(
                    value: _downPaymentPercent,
                    min: 20.0,
                    max: 50.0,
                    divisions: 6,
                    label: '${_downPaymentPercent.toInt()}%',
                    activeColor: HosilColors.bluePrimary,
                    onChanged: (val) => setState(() => _downPaymentPercent = val),
                  ),

                  const SizedBox(height: HosilSpacing.s8),

                  // Term selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Lizing muddati:', style: HosilTypography.bodyMedium),
                      SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 12, label: Text('12 oy')),
                          ButtonSegment(value: 24, label: Text('24 oy')),
                          ButtonSegment(value: 36, label: Text('36 oy')),
                        ],
                        selected: {_termMonths},
                        onSelectionChanged: (val) => setState(() => _termMonths = val.first),
                      ),
                    ],
                  ),

                  const Divider(height: HosilSpacing.s24),

                  // Estimated Monthly
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Oylik toʻlov (taxminiy):', style: HosilTypography.titleMedium),
                      Text(
                        '${(_monthlyPayment / 1000000).toStringAsFixed(2)} mln UZS / oy',
                        style: const TextStyle(
                          color: HosilColors.bluePrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: HosilSpacing.s24),

            // Eligible Catalog Showcase
            const Text('Lizing Dasturiga Kiritilgan Texnikalar', style: HosilTypography.titleLarge),
            const SizedBox(height: HosilSpacing.s12),

            _buildMachineryCard('Belarus 82.1 (MTZ)', 'Universal gʻildirakli traktor (81 ot kuchi)', '240 mln UZS'),
            _buildMachineryCard('Lovol 904', 'Kuchaytirilgan agrotraktor (90 ot kuchi)', '285 mln UZS'),
            _buildMachineryCard('Case IH Axial-Flow 4088', 'Yuqori unumli gʻalla kombayni', '1 250 mln UZS'),

            const SizedBox(height: HosilSpacing.s24),

            // Disabled Submit Button per DEC-013
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: null, // Disabled pending partner bank
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, HosilSpacing.s48),
                  backgroundColor: HosilColors.slate300,
                  foregroundColor: HosilColors.slate600,
                ),
                child: const Text('Tez kunda ishga tushadi (Bank shartnomasi kutilmoqda)'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMachineryCard(String title, String desc, String price) {
    return Card(
      margin: const EdgeInsets.only(bottom: HosilSpacing.s12),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: HosilColors.blueSurface,
          child: Icon(Icons.precision_manufacturing, color: HosilColors.blueDark),
        ),
        title: Text(title, style: HosilTypography.titleMedium),
        subtitle: Text(desc, style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate600)),
        trailing: Text(price, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
      ),
    );
  }
}
