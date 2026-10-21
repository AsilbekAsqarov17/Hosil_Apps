import 'package:flutter/material.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../data/repositories/logistics_repository.dart';

/// Screen 2 & 10: Shipments Dashboard & Available Loads Board (LOG-SCR-02 & LOG-SCR-10).
class LogistikaShipmentsScreen extends StatefulWidget {
  final LogisticsRepository repository;

  const LogistikaShipmentsScreen({super.key, required this.repository});

  @override
  State<LogistikaShipmentsScreen> createState() => _LogistikaShipmentsScreenState();
}

class _LogistikaShipmentsScreenState extends State<LogistikaShipmentsScreen> {
  int _tabIndex = 0; // 0: Faol, 1: Kotirovkalar, 2: Yetkazilgan
  List<ShipmentRequestModel> _shipments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadShipments();
  }

  Future<void> _loadShipments() async {
    setState(() => _isLoading = true);
    final data = await widget.repository.getMyShipments();
    if (!mounted) return;
    setState(() {
      _shipments = data;
      _isLoading = false;
    });
  }

  void _showCreateShipmentModal() {
    final cargoController = TextEditingController();
    final weightController = TextEditingController(text: '3.5');
    String originDistrict = 'Yangiyoʻl tumani';
    String destinationDistrict = 'Qoʻqon shahri';
    String vehicleType = 'Tentli';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
              const Text('Yangi yuk tashish buyurtmasi (LOG-SCR-03)', style: HosilTypography.titleLarge),
              const SizedBox(height: HosilSpacing.s8),

              // Privacy Disclosure Banner (LOG-002)
              Container(
                padding: const EdgeInsets.all(HosilSpacing.s8),
                decoration: BoxDecoration(
                  color: HosilColors.amberSurface,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: HosilColors.amberDark, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'LOG-002: Tashuvchilar faqat tuman nomini koʻradi. Aniq manzil taklif qabul qilingandan soʻng taqdim etiladi.',
                        style: TextStyle(color: HosilColors.amberDark, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: HosilSpacing.s12),
              TextField(
                controller: cargoController,
                decoration: const InputDecoration(
                  labelText: 'Yuk tavsifi',
                  hintText: 'Masalan: Pomidor hosili (120 dona yogʻoch yashik)',
                ),
              ),
              const SizedBox(height: HosilSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: weightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Brutto ogʻirlik (tonna)',
                        hintText: '3.5',
                      ),
                    ),
                  ),
                  const SizedBox(width: HosilSpacing.s12),
                  DropdownButton<String>(
                    value: vehicleType,
                    items: const [
                      DropdownMenuItem(value: 'Tentli', child: Text('Tentli')),
                      DropdownMenuItem(value: 'Refrijerator', child: Text('Refrijerator')),
                      DropdownMenuItem(value: 'Bortli', child: Text('Bortli')),
                      DropdownMenuItem(value: 'Furgon', child: Text('Furgon')),
                    ],
                    onChanged: (val) => setModalState(() => vehicleType = val!),
                  ),
                ],
              ),
              const SizedBox(height: HosilSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(labelText: 'Yuk ortish tumani'),
                      controller: TextEditingController(text: originDistrict),
                      onChanged: (val) => originDistrict = val,
                    ),
                  ),
                  const SizedBox(width: HosilSpacing.s12),
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(labelText: 'Yetkazish tumani'),
                      controller: TextEditingController(text: destinationDistrict),
                      onChanged: (val) => destinationDistrict = val,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HosilSpacing.s16),
              SizedBox(
                width: double.infinity,
                child: HosilButton(
                  label: 'Buyurtmani eʼlon qilish',
                  variant: HosilButtonVariant.logistics,
                  icon: const Icon(Icons.check, size: 20),
                  onPressed: () async {
                    final desc = cargoController.text.trim();
                    if (desc.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Iltimos, yuk tavsifini kiriting')),
                      );
                      return;
                    }
                    final weight = double.tryParse(weightController.text.trim()) ?? 1.0;
                    final newShp = ShipmentRequestModel(
                      id: 'shp-${DateTime.now().millisecondsSinceEpoch}',
                      requestNumber: 'SHP-2026-${(100 + _shipments.length)}',
                      cargoDescription: desc,
                      cargoWeightKg: weight * 1000,
                      originRegion: 'Toshkent viloyati',
                      originDistrict: originDistrict,
                      destinationRegion: 'Fargʻona viloyati',
                      destinationDistrict: destinationDistrict,
                      status: 'REQUESTED',
                    );
                    await widget.repository.createShipment(newShp);
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                    }
                    _loadShipments();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Yuk tashish buyurtmasi muvaffaqiyatli eʼlon qilindi!')),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hosil Logistika • LOG-SCR-02',
              style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
            ),
            const Text(
              'Mening Yuk Buyurtmalarim',
              style: HosilTypography.titleLarge,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Yangi buyurtma',
            onPressed: _showCreateShipmentModal,
          ),
        ],
      ),
      body: _isLoading
          ? const HosilLoadingIndicator(
              message: 'Yuklar yuklanmoqda...',
              color: HosilColors.bluePrimary,
            )
          : Column(
              children: [
                // Segmented tab control
                Padding(
                  padding: const EdgeInsets.all(HosilSpacing.s16),
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 0, label: Text('Faol'), icon: Icon(Icons.local_shipping)),
                      ButtonSegment(value: 1, label: Text('Kotirovkalar'), icon: Icon(Icons.request_quote)),
                      ButtonSegment(value: 2, label: Text('Yetkazilgan'), icon: Icon(Icons.check_circle_outline)),
                    ],
                    selected: {_tabIndex},
                    onSelectionChanged: (val) => setState(() => _tabIndex = val.first),
                  ),
                ),

                Expanded(
                  child: _shipments.isEmpty
                      ? HosilEmptyState(
                          icon: Icons.local_shipping_outlined,
                          title: 'Yuk buyurtmalari mavjud emas',
                          description: 'Fermer xoʻjaligi mahsulotlarini tashish uchun yangi buyurtma bering.',
                          actionLabel: '+ Yangi buyurtma',
                          onAction: _showCreateShipmentModal,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s16),
                          itemCount: _shipments.length,
                          itemBuilder: (context, index) {
                            final shp = _shipments[index];
                            return Card(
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
                                      style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate900),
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
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: HosilColors.bluePrimary,
        onPressed: _showCreateShipmentModal,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
