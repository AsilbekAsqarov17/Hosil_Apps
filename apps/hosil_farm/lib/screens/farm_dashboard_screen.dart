import 'package:flutter/material.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../data/repositories/farm_repository.dart';

/// Screen 1: Hosil Farm Dashboard Screen (FARM-SCR-01).
/// Displays operational summary, sync status pill, quick actions,
/// honest agro-weather state, and active crop cycles.
class FarmDashboardScreen extends StatefulWidget {
  final FarmRepository repository;
  final VoidCallback? onNavigateToFields;
  final VoidCallback? onNavigateToCrops;
  final VoidCallback? onNavigateToActivities;

  const FarmDashboardScreen({
    super.key,
    required this.repository,
    this.onNavigateToFields,
    this.onNavigateToCrops,
    this.onNavigateToActivities,
  });

  @override
  State<FarmDashboardScreen> createState() => _FarmDashboardScreenState();
}

class _FarmDashboardScreenState extends State<FarmDashboardScreen> {
  SyncStatus _syncStatus = SyncStatus.synced;
  int _pendingCount = 0;
  FarmModel? _selectedFarm;
  List<CropCycleModel> _cropCycles = [];
  List<FarmActivityModel> _activities = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    final (status, count) = await widget.repository.getSyncStatus();
    final farms = await widget.repository.getFarms();
    final currentFarm = farms.isNotEmpty ? farms.first : null;

    List<CropCycleModel> cycles = [];
    List<FarmActivityModel> activities = [];
    if (currentFarm != null) {
      cycles = await widget.repository.getCropCycles(currentFarm.id);
      activities = await widget.repository.getActivities(currentFarm.id);
    }

    if (!mounted) return;
    setState(() {
      _syncStatus = status;
      _pendingCount = count;
      _selectedFarm = currentFarm;
      _cropCycles = cycles;
      _activities = activities;
      _isLoading = false;
    });
  }

  void _showAiScannerModal() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.psychology_outlined, color: HosilColors.greenPrimary),
            SizedBox(width: HosilSpacing.s8),
            Text('Agro AI Kasallik Skaneri'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FARM-011 Agronomik ogohlantirish:',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: HosilSpacing.s8),
            Text(
              'Sunʼiy intellekt tahlillari faqat maslahat tusiga ega. Muhim davolash qarorlarini qabul qilishdan avval mutaxassis agronom bilan maslahatlashing.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
            SizedBox(height: HosilSpacing.s12),
            Text(
              'Kamera orqali zararkunanda va kasalliklarni aniqlash moduli keyingi bosqichda toʻliq faollashtiriladi.',
              style: TextStyle(color: HosilColors.slate600, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tushunarli'),
          ),
        ],
      ),
    );
  }

  void _showQuickActivityDialog() {
    final notesController = TextEditingController();
    String selectedType = 'Sugʻorish';
    String quantity = '1';
    String unit = 'soat';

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
              const Text('Tezkor faoliyat kiritish', style: HosilTypography.titleLarge),
              const SizedBox(height: HosilSpacing.s12),
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                decoration: const InputDecoration(labelText: 'Faoliyat turi'),
                items: const [
                  DropdownMenuItem(value: 'Sugʻorish', child: Text('Sugʻorish')),
                  DropdownMenuItem(value: 'Oʻgʻitlash', child: Text('Oʻgʻitlash')),
                  DropdownMenuItem(value: 'Dorilash', child: Text('Dorilash / Pestitsid')),
                  DropdownMenuItem(value: 'Chopiq', child: Text('Chopiq / Oʻtash')),
                ],
                onChanged: (val) => setModalState(() => selectedType = val!),
              ),
              const SizedBox(height: HosilSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: quantity,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Miqdor'),
                      onChanged: (val) => quantity = val,
                    ),
                  ),
                  const SizedBox(width: HosilSpacing.s12),
                  Expanded(
                    child: TextFormField(
                      initialValue: unit,
                      decoration: const InputDecoration(labelText: 'Birlik (kg/litr/soat)'),
                      onChanged: (val) => unit = val,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HosilSpacing.s12),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(labelText: 'Eslatma / Izoh'),
              ),
              const SizedBox(height: HosilSpacing.s16),
              SizedBox(
                width: double.infinity,
                child: HosilButton(
                  label: 'Saqlash (Lokal xotira)',
                  icon: const Icon(Icons.check, size: 20),
                  onPressed: () async {
                    if (_selectedFarm != null) {
                      final newAct = FarmActivityModel(
                        id: 'act-${DateTime.now().millisecondsSinceEpoch}',
                        cropCycleId: _cropCycles.isNotEmpty ? _cropCycles.first.id : 'crop-001',
                        fieldId: 'fld-001',
                        activityType: selectedType,
                        activityTimestamp: DateTime.now(),
                        quantity: quantity,
                        unit: unit,
                        notes: notesController.text.trim(),
                        syncVersion: 1,
                      );
                      await widget.repository.recordActivity(newAct);
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                      }
                      _loadDashboardData();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Faoliyat muvaffaqiyatli saqlandi!')),
                        );
                      }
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
              'Hosil Farm • Kundalik Yordamchi',
              style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
            ),
            Text(
              _selectedFarm?.name ?? 'Fermer Boshqaruv Paneli',
              style: HosilTypography.titleLarge,
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: HosilSpacing.s12),
            child: Center(
              child: HosilStatusPill.fromSyncStatus(
                _syncStatus,
                queuedCount: _pendingCount,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Lokal maʼlumotlar toʻliq sinxronlangan (Drift SQLite outbox).'),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const HosilLoadingIndicator(message: 'Fermer maʼlumotlari yuklanmoqda...')
          : RefreshIndicator(
              color: HosilColors.greenPrimary,
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(HosilSpacing.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Agro-Weather Notice Card (Honest state per DEC-014)
                    HosilCard(
                      backgroundColor: const Color(0xFFEFF6FF),
                      border: Border.all(color: const Color(0xFFBFDBFE), width: 1.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.cloud_outlined, color: Color(0xFF2563EB), size: 32),
                          const SizedBox(width: HosilSpacing.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Agro Ob-havo Xizmati',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E3A8A),
                                  ),
                                ),
                                const SizedBox(height: HosilSpacing.s4),
                                Text(
                                  'DEC-014 provayder integratsiyasi (Open-Meteo). Mahalliy stansiya maʼlumotlari hudud tanlangandan soʻng ulanadi.',
                                  style: HosilTypography.bodyMedium.copyWith(
                                    color: const Color(0xFF1E40AF),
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

                    // Quick Actions Row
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
                            icon: const Icon(Icons.add_task, color: HosilColors.greenPrimary, size: 20),
                            label: const Text('+ Faoliyat', style: TextStyle(fontSize: 13)),
                            onPressed: _showQuickActivityDialog,
                          ),
                        ),
                        const SizedBox(width: HosilSpacing.s8),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, HosilSpacing.s48),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            icon: const Icon(Icons.psychology_outlined, color: HosilColors.greenPrimary, size: 20),
                            label: const Text('AI Skaner', style: TextStyle(fontSize: 13)),
                            onPressed: _showAiScannerModal,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: HosilSpacing.s24),

                    // Active Crop Cycles Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Faol Ekin Sikllari', style: HosilTypography.titleLarge),
                        if (widget.onNavigateToCrops != null)
                          TextButton(
                            onPressed: widget.onNavigateToCrops,
                            child: const Text('Barchasi'),
                          ),
                      ],
                    ),
                    const SizedBox(height: HosilSpacing.s8),
                    if (_cropCycles.isEmpty)
                      HosilEmptyState(
                        icon: Icons.eco_outlined,
                        title: 'Faol ekinlar mavjud emas',
                        description: 'Fermer xoʻjaligingizda yangi ekin siklini boshlang.',
                        actionLabel: '+ Yangi ekin ekish',
                        onAction: widget.onNavigateToCrops,
                      )
                    else
                      ..._cropCycles.map((crop) => Card(
                            margin: const EdgeInsets.only(bottom: HosilSpacing.s8),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFDCFCE7),
                                child: Icon(Icons.eco, color: HosilColors.greenPrimary),
                              ),
                              title: Text(
                                '${crop.cropType} (${crop.variety ?? "Nav belgilanmagan"})',
                                style: HosilTypography.titleMedium,
                              ),
                              subtitle: Text(
                                'Holat: ${crop.status} • Kutilgan hosil: ${crop.expectedHarvestDate != null ? crop.expectedHarvestDate!.toIso8601String().substring(0, 10) : "Nomaʼlum"}',
                                style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate600),
                              ),
                              trailing: const Icon(Icons.chevron_right, color: HosilColors.slate400),
                              onTap: widget.onNavigateToCrops,
                            ),
                          )),

                    const SizedBox(height: HosilSpacing.s24),

                    // Recent Farm Activities Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Oxirgi Faoliyatlar', style: HosilTypography.titleLarge),
                        if (widget.onNavigateToActivities != null)
                          TextButton(
                            onPressed: widget.onNavigateToActivities,
                            child: const Text('Barchasi'),
                          ),
                      ],
                    ),
                    const SizedBox(height: HosilSpacing.s8),
                    if (_activities.isEmpty)
                      HosilEmptyState(
                        icon: Icons.history_outlined,
                        title: 'Qaydlar mavjud emas',
                        description: 'Sugʻorish, oʻgʻitlash yoki dorilash ishlarini qayd eting.',
                        actionLabel: '+ Faoliyat kiritish',
                        onAction: _showQuickActivityDialog,
                      )
                    else
                      ..._activities.take(3).map((act) => Card(
                            margin: const EdgeInsets.only(bottom: HosilSpacing.s8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: HosilColors.slate100,
                                child: Icon(
                                  act.activityType == 'Sugʻorish'
                                      ? Icons.water_drop
                                      : act.activityType == 'Oʻgʻitlash'
                                          ? Icons.science
                                          : Icons.agriculture,
                                  color: HosilColors.slate700,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                '${act.activityType}: ${act.quantity ?? ""} ${act.unit ?? ""}',
                                style: HosilTypography.titleMedium,
                              ),
                              subtitle: Text(
                                act.notes?.isNotEmpty == true
                                    ? act.notes!
                                    : act.activityTimestamp.toIso8601String().substring(0, 16),
                                style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
                              ),
                              trailing: const Icon(Icons.check_circle_outline, color: HosilColors.greenPrimary, size: 18),
                            ),
                          )),
                  ],
                ),
              ),
            ),
    );
  }
}
