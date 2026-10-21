import 'package:flutter/material.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../data/repositories/logistics_repository.dart';

/// Screen 1: Logistika Mode Selector & Operational Home (LOG-SCR-01).
class LogistikaHomeScreen extends StatefulWidget {
  final LogisticsRepository repository;
  final VoidCallback? onNavigateToShipments;
  final VoidCallback? onNavigateToTracker;

  const LogistikaHomeScreen({
    super.key,
    required this.repository,
    this.onNavigateToShipments,
    this.onNavigateToTracker,
  });

  @override
  State<LogistikaHomeScreen> createState() => _LogistikaHomeScreenState();
}

class _LogistikaHomeScreenState extends State<LogistikaHomeScreen> {
  bool _isCarrierMode = false;
  List<ShipmentRequestModel> _shipments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadShipments();
  }

  Future<void> _loadShipments() async {
    setState(() => _isLoading = true);
    final list = _isCarrierMode
        ? await widget.repository.getAvailableLoads()
        : await widget.repository.getMyShipments();
    if (!mounted) return;
    setState(() {
      _shipments = list;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hosil Logistika • LOG-SCR-01',
              style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
            ),
            Text(
              _isCarrierMode ? 'Tashuvchi Boshqaruv Paneli' : 'Yuk Joʻnatuvchi Paneli',
              style: HosilTypography.titleLarge,
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: HosilSpacing.s12),
            child: FilterChip(
              label: Text(_isCarrierMode ? 'Tashuvchi' : 'Joʻnatuvchi'),
              selected: _isCarrierMode,
              onSelected: (val) {
                setState(() => _isCarrierMode = val);
                _loadShipments();
              },
              selectedColor: HosilColors.blueSurface,
              checkmarkColor: HosilColors.blueDark,
              labelStyle: TextStyle(
                color: _isCarrierMode ? HosilColors.blueDark : HosilColors.slate700,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const HosilLoadingIndicator(
              message: 'Yuk maʼlumotlari yuklanmoqda...',
              color: HosilColors.bluePrimary,
            )
          : RefreshIndicator(
              color: HosilColors.bluePrimary,
              onRefresh: _loadShipments,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(HosilSpacing.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mode Explanation & Privacy Card (LOG-002)
                    Container(
                      padding: const EdgeInsets.all(HosilSpacing.s12),
                      decoration: BoxDecoration(
                        color: _isCarrierMode ? HosilColors.amberSurface : HosilColors.blueSurface,
                        borderRadius: BorderRadius.circular(HosilSpacing.s8),
                        border: Border.all(
                          color: _isCarrierMode ? const Color(0xFFFDE68A) : const Color(0xFFBFDBFE),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            _isCarrierMode ? Icons.shield_outlined : Icons.local_shipping_outlined,
                            color: _isCarrierMode ? HosilColors.amberDark : HosilColors.blueDark,
                            size: 22,
                          ),
                          const SizedBox(width: HosilSpacing.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isCarrierMode
                                      ? 'Tashuvchi maxfiylik siyosati (LOG-002)'
                                      : 'Xavfsiz agrologistika tizimi',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: _isCarrierMode ? HosilColors.amberDark : HosilColors.blueDark,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: HosilSpacing.s4),
                                Text(
                                  _isCarrierMode
                                      ? 'Ochiq taklif bosqichida faqat tuman koʻrinadi. Joʻnatuvchining aniq manzili va telefon raqami taklif qabul qilingach ochiladi.'
                                      : 'Bozor va fermer xoʻjaliklari yuklarini sertifikatlangan haydovchilar orqali xavfsiz manzilingizga yetkazing.',
                                  style: HosilTypography.bodyMedium.copyWith(
                                    color: _isCarrierMode ? HosilColors.amberDark : HosilColors.blueDark,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: HosilSpacing.s16),

                    // Quick Actions
                    const Text('Tezkor Amallar', style: HosilTypography.titleMedium),
                    const SizedBox(height: HosilSpacing.s12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, HosilSpacing.s48),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            icon: Icon(
                              _isCarrierMode ? Icons.search : Icons.add_circle_outline,
                              color: HosilColors.bluePrimary,
                              size: 20,
                            ),
                            label: Text(
                              _isCarrierMode ? 'Yuklar roʻyxati' : '+ Yangi yuk',
                              style: const TextStyle(fontSize: 13),
                            ),
                            onPressed: widget.onNavigateToShipments,
                          ),
                        ),
                        const SizedBox(width: HosilSpacing.s8),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, HosilSpacing.s48),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            icon: const Icon(Icons.alt_route, color: HosilColors.bluePrimary, size: 20),
                            label: const Text('Marshrut / Kuzatuv', style: TextStyle(fontSize: 13)),
                            onPressed: widget.onNavigateToTracker,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: HosilSpacing.s24),

                    // Active Freight Summary
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isCarrierMode ? 'Mavjud Yuk Boshqaruvi' : 'Faol Yuk Buyurtmalari',
                          style: HosilTypography.titleLarge,
                        ),
                        if (widget.onNavigateToShipments != null)
                          TextButton(
                            onPressed: widget.onNavigateToShipments,
                            child: const Text('Barchasi'),
                          ),
                      ],
                    ),
                    const SizedBox(height: HosilSpacing.s8),
                    if (_shipments.isEmpty)
                      HosilEmptyState(
                        icon: Icons.local_shipping_outlined,
                        title: 'Faol yuklar mavjud emas',
                        description: _isCarrierMode
                            ? 'Hozirda yangi yuk takliflari mavjud emas. Filtrlarni tekshiring.'
                            : 'Yangi agroyuk tashish buyurtmasini roʻyxatdan oʻtkazing.',
                        actionLabel: _isCarrierMode ? 'Yangilash' : '+ Yangi buyurtma',
                        onAction: _isCarrierMode ? _loadShipments : widget.onNavigateToShipments,
                      )
                    else
                      ..._shipments.map((shp) => Card(
                            margin: const EdgeInsets.only(bottom: HosilSpacing.s12),
                            child: Padding(
                              padding: const EdgeInsets.all(HosilSpacing.s16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(shp.requestNumber, style: HosilTypography.titleMedium),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: HosilColors.blueSurface,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          shp.status,
                                          style: const TextStyle(
                                            color: HosilColors.blueDark,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: HosilSpacing.s8),
                                  Text(
                                    shp.cargoDescription,
                                    style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate800),
                                  ),
                                  const SizedBox(height: HosilSpacing.s4),
                                  Text(
                                    'Yoʻnalish: ${shp.originDistrict} → ${shp.destinationDistrict}',
                                    style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate600),
                                  ),
                                  const SizedBox(height: HosilSpacing.s4),
                                  Text(
                                    'Ogʻirlik: ${(shp.cargoWeightKg / 1000).toStringAsFixed(1)} tonna',
                                    style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate600),
                                  ),
                                ],
                              ),
                            ),
                          )),
                  ],
                ),
              ),
            ),
    );
  }
}
