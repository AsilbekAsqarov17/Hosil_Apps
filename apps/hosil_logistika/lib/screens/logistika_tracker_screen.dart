import 'package:flutter/material.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../data/repositories/logistics_repository.dart';

/// Screen 7: Live Milestone Status Tracker & Dispatch Gate (LOG-SCR-07).
class LogistikaTrackerScreen extends StatefulWidget {
  final LogisticsRepository repository;

  const LogistikaTrackerScreen({super.key, required this.repository});

  @override
  State<LogistikaTrackerScreen> createState() => _LogistikaTrackerScreenState();
}

class _LogistikaTrackerScreenState extends State<LogistikaTrackerScreen> {
  ShipmentRequestModel? _activeShipment;
  bool _isLoading = true;

  static const List<(String code, String labelUz)> _stages = [
    ('REQUESTED', '1. Buyurtma berildi'),
    ('ACCEPTED', '2. Taklif qabul qilindi'),
    ('PICKUP_ARRANGED', '3. Yuk ortish kelishildi'),
    ('PICKED_UP', '4. Yuk ortildi'),
    ('IN_TRANSIT', '5. Yoʻlda'),
    ('DELIVERED', '6. Yetkazildi'),
  ];

  @override
  void initState() {
    super.initState();
    _loadActiveShipment();
  }

  Future<void> _loadActiveShipment() async {
    setState(() => _isLoading = true);
    final shipments = await widget.repository.getMyShipments();
    final active = shipments.isNotEmpty ? shipments.first : null;
    if (!mounted) return;
    setState(() {
      _activeShipment = active;
      _isLoading = false;
    });
  }

  int _getStageIndex(String status) {
    final idx = _stages.indexWhere((s) => s.$1 == status);
    return idx != -1 ? idx : 0;
  }

  @override
  Widget build(BuildContext context) {
    final currentStage = _activeShipment != null ? _getStageIndex(_activeShipment!.status) : 0;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hosil Logistika • LOG-SCR-07',
              style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
            ),
            const Text(
              'Jonli Marshrut va Kuzatuv',
              style: HosilTypography.titleLarge,
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const HosilLoadingIndicator(
              message: 'Marshrut maʼlumotlari yuklanmoqda...',
              color: HosilColors.bluePrimary,
            )
          : _activeShipment == null
              ? const Center(
                  child: HosilEmptyState(
                    icon: Icons.alt_route_outlined,
                    title: 'Faol reys mavjud emas',
                    description: 'Kuzatish uchun faol yuk tashish buyurtmasi talab qilinadi.',
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(HosilSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Active Shipment Header Card
                      HosilCard(
                        backgroundColor: HosilColors.blueSurface,
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_activeShipment!.requestNumber, style: HosilTypography.titleLarge),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: HosilColors.bluePrimary,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    _activeShipment!.status,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: HosilSpacing.s8),
                            Text(
                              _activeShipment!.cargoDescription,
                              style: HosilTypography.titleMedium.copyWith(fontSize: 14),
                            ),
                            const SizedBox(height: HosilSpacing.s4),
                            Text(
                              'Marshrut: ${_activeShipment!.originDistrict} → ${_activeShipment!.destinationDistrict}',
                              style: HosilTypography.bodyMedium.copyWith(color: HosilColors.blueDark),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: HosilSpacing.s16),

                      // Marketplace Order Safety & Dispatch Authorization Rule
                      Container(
                        padding: const EdgeInsets.all(HosilSpacing.s12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(HosilSpacing.s8),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.gavel_outlined, color: HosilColors.redAlert, size: 20),
                            SizedBox(width: HosilSpacing.s8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Yuk qabul qilish xavfsizlik qoidasi:',
                                    style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF991B1B), fontSize: 12),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Marketplace buyurtmalari uchun sotuvchining rasmiy joʻnatish ruxsatisiz (authoritative dispatch authorization) jismoniy yukni qabul qilish taqiqlanadi.',
                                    style: TextStyle(color: Color(0xFF991B1B), fontSize: 11, height: 1.3),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: HosilSpacing.s24),

                      // Linear Milestone Timeline (LOG-007)
                      const Text('Yuk Yetkazish Bosqichlari (LOG-007)', style: HosilTypography.titleLarge),
                      const SizedBox(height: HosilSpacing.s16),

                      ...List.generate(_stages.length, (index) {
                        final stage = _stages[index];
                        final isCompleted = index <= currentStage;
                        final isCurrent = index == currentStage;

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: isCompleted ? HosilColors.bluePrimary : HosilColors.slate200,
                                    shape: BoxShape.circle,
                                    border: isCurrent
                                        ? Border.all(color: HosilColors.blueDark, width: 3)
                                        : null,
                                  ),
                                  child: Center(
                                    child: Icon(
                                      isCompleted ? Icons.check : Icons.circle,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                                if (index < _stages.length - 1)
                                  Container(
                                    width: 2,
                                    height: 36,
                                    color: isCompleted ? HosilColors.bluePrimary : HosilColors.slate200,
                                  ),
                              ],
                            ),
                            const SizedBox(width: HosilSpacing.s16),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  stage.$2,
                                  style: HosilTypography.titleMedium.copyWith(
                                    color: isCompleted ? HosilColors.slate900 : HosilColors.slate400,
                                    fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
    );
  }
}
