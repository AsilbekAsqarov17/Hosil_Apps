import 'package:flutter/material.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../data/repositories/farm_repository.dart';

/// Screen 6: Crop Cycle List & Timeline (FARM-SCR-06 & FARM-SCR-07).
class FarmCropsScreen extends StatefulWidget {
  final FarmRepository repository;

  const FarmCropsScreen({super.key, required this.repository});

  @override
  State<FarmCropsScreen> createState() => _FarmCropsScreenState();
}

class _FarmCropsScreenState extends State<FarmCropsScreen> {
  int _tabIndex = 0; // 0: Faol, 1: Arxiv
  List<CropCycleModel> _cropCycles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCrops();
  }

  Future<void> _loadCrops() async {
    setState(() => _isLoading = true);
    final crops = await widget.repository.getCropCycles('farm-001');
    setState(() {
      _cropCycles = crops;
      _isLoading = false;
    });
  }

  void _showAddCropDialog() {
    final varietyController = TextEditingController();
    String selectedCrop = 'Pomidor';
    DateTime plantingDate = DateTime.now();
    DateTime expectedHarvest = DateTime.now().add(const Duration(days: 90));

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
              const Text('Yangi ekin sikli (FARM-SCR-07)', style: HosilTypography.titleLarge),
              const SizedBox(height: HosilSpacing.s12),
              DropdownButtonFormField<String>(
                initialValue: selectedCrop,
                decoration: const InputDecoration(labelText: 'Ekin turi'),
                items: const [
                  DropdownMenuItem(value: 'Pomidor', child: Text('Pomidor (Solanaceae)')),
                  DropdownMenuItem(value: 'Bugʻdoy', child: Text('Bugʻdoy (Triticum)')),
                  DropdownMenuItem(value: 'Paxta', child: Text('Paxta (Gossypium)')),
                  DropdownMenuItem(value: 'Piyoz', child: Text('Piyoz (Allium cepa)')),
                  DropdownMenuItem(value: 'Kartoshka', child: Text('Kartoshka (Solanum tuberosum)')),
                ],
                onChanged: (val) => setModalState(() => selectedCrop = val!),
              ),
              const SizedBox(height: HosilSpacing.s12),
              TextField(
                controller: varietyController,
                decoration: const InputDecoration(
                  labelText: 'Nav nomi (Variety)',
                  hintText: 'Masalan: Elita F1, Grom, Bahor',
                ),
              ),
              const SizedBox(height: HosilSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text('Ekish: ${plantingDate.toIso8601String().substring(0, 10)}', style: const TextStyle(fontSize: 12)),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: plantingDate,
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) setModalState(() => plantingDate = picked);
                      },
                    ),
                  ),
                  const SizedBox(width: HosilSpacing.s8),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.event, size: 16),
                      label: Text('Hosil: ${expectedHarvest.toIso8601String().substring(0, 10)}', style: const TextStyle(fontSize: 12)),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: expectedHarvest,
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) setModalState(() => expectedHarvest = picked);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HosilSpacing.s16),
              SizedBox(
                width: double.infinity,
                child: HosilButton(
                  label: 'Ekin siklini boshlash',
                  icon: const Icon(Icons.check, size: 20),
                  onPressed: () async {
                    final newCrop = CropCycleModel(
                      id: 'crop-${DateTime.now().millisecondsSinceEpoch}',
                      fieldId: 'fld-001',
                      cropType: selectedCrop,
                      variety: varietyController.text.trim().isNotEmpty ? varietyController.text.trim() : 'Standart',
                      plantingDate: plantingDate,
                      expectedHarvestDate: expectedHarvest,
                      status: 'ACTIVE',
                    );
                    await widget.repository.addCropCycle(newCrop);
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                    }
                    _loadCrops();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Yangi ekin sikli muvaffaqiyatli boshlandi!')),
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
    final activeCrops = _cropCycles.where((c) => c.status == 'ACTIVE').toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hosil Farm • FARM-SCR-06',
              style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
            ),
            const Text(
              'Ekin Sikllari va Agrotexnika',
              style: HosilTypography.titleLarge,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Ekin ekish',
            onPressed: _showAddCropDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const HosilLoadingIndicator(message: 'Ekinlar yuklanmoqda...')
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(HosilSpacing.s16),
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 0, label: Text('Faol sikllar'), icon: Icon(Icons.eco)),
                      ButtonSegment(value: 1, label: Text('Arxiv / Oʻtgan mavsum'), icon: Icon(Icons.archive_outlined)),
                    ],
                    selected: {_tabIndex},
                    onSelectionChanged: (val) => setState(() => _tabIndex = val.first),
                  ),
                ),

                Expanded(
                  child: _tabIndex == 1
                      ? const Center(
                          child: HosilEmptyState(
                            icon: Icons.archive_outlined,
                            title: 'Arxivlangan ekinlar yoʻq',
                            description: 'Yakunlangan mavsumiy ekinlar bu yerda saqlanadi.',
                          ),
                        )
                      : activeCrops.isEmpty
                          ? HosilEmptyState(
                              icon: Icons.eco_outlined,
                              title: 'Faol ekinlar mavjud emas',
                              description: 'Ushbu maydon uchun birinchi ekin siklini roʻyxatdan oʻtkazing.',
                              actionLabel: '+ Yangi ekin ekish',
                              onAction: _showAddCropDialog,
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s16),
                              itemCount: activeCrops.length,
                              itemBuilder: (context, index) {
                                final crop = activeCrops[index];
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
                                            Text(
                                              '${crop.cropType} (${crop.variety ?? ""})',
                                              style: HosilTypography.titleMedium,
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: HosilColors.greenSurface,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: const Text(
                                                'Faol oʻsishda',
                                                style: TextStyle(
                                                  color: HosilColors.greenDark,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: HosilSpacing.s8),
                                        Text(
                                          'Ekilgan sana: ${crop.plantingDate != null ? crop.plantingDate!.toIso8601String().substring(0, 10) : "Nomaʼlum"}',
                                          style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
                                        ),
                                        const SizedBox(height: HosilSpacing.s4),
                                        Text(
                                          'Kutilgan pishish: ${crop.expectedHarvestDate != null ? crop.expectedHarvestDate!.toIso8601String().substring(0, 10) : "Nomaʼlum"}',
                                          style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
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
        backgroundColor: HosilColors.greenPrimary,
        onPressed: _showAddCropDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
