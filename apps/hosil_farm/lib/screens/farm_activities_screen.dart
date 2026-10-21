import 'package:flutter/material.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../data/repositories/farm_repository.dart';

/// Screen 10: Activity History & Daily Operations (FARM-SCR-09 & FARM-SCR-10).
class FarmActivitiesScreen extends StatefulWidget {
  final FarmRepository repository;

  const FarmActivitiesScreen({super.key, required this.repository});

  @override
  State<FarmActivitiesScreen> createState() => _FarmActivitiesScreenState();
}

class _FarmActivitiesScreenState extends State<FarmActivitiesScreen> {
  String _selectedFilter = 'Barchasi';
  List<FarmActivityModel> _activities = [];
  bool _isLoading = true;

  static const List<String> _filters = [
    'Barchasi',
    'Sugʻorish',
    'Oʻgʻitlash',
    'Dorilash',
    'Chopiq',
  ];

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    setState(() => _isLoading = true);
    final acts = await widget.repository.getActivities('farm-001');
    setState(() {
      _activities = acts;
      _isLoading = false;
    });
  }

  void _showAddActivityDialog() {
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
              const Text('Kundalik faoliyat qayd etish (FARM-SCR-09)', style: HosilTypography.titleLarge),
              const SizedBox(height: HosilSpacing.s8),
              Container(
                padding: const EdgeInsets.all(HosilSpacing.s8),
                decoration: BoxDecoration(
                  color: HosilColors.greenSurface,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.offline_pin_outlined, color: HosilColors.greenDark, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Oflayn rejim: Qayd qurilma xotirasida saqlanadi va aloqa mavjud boʻlganda sinxronlanadi.',
                        style: TextStyle(color: HosilColors.greenDark, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: HosilSpacing.s12),
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                decoration: const InputDecoration(labelText: 'Faoliyat turi'),
                items: const [
                  DropdownMenuItem(value: 'Sugʻorish', child: Text('Sugʻorish')),
                  DropdownMenuItem(value: 'Oʻgʻitlash', child: Text('Oʻgʻitlash (Mineral/Organik)')),
                  DropdownMenuItem(value: 'Dorilash', child: Text('Dorilash / Pestitsid')),
                  DropdownMenuItem(value: 'Chopiq', child: Text('Chopiq / Yovvoyi oʻt tozalash')),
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
                decoration: const InputDecoration(
                  labelText: 'Eslatma / Kuzatuv',
                  hintText: 'Suv sarfi, preparat nomi yoki ob-havo holati',
                ),
              ),
              const SizedBox(height: HosilSpacing.s16),
              SizedBox(
                width: double.infinity,
                child: HosilButton(
                  label: 'Qaydni saqlash',
                  icon: const Icon(Icons.check, size: 20),
                  onPressed: () async {
                    final newAct = FarmActivityModel(
                      id: 'act-${DateTime.now().millisecondsSinceEpoch}',
                      cropCycleId: 'crop-001',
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
                    _loadActivities();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Faoliyat muvaffaqiyatli qayd etildi!')),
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
    final filtered = _selectedFilter == 'Barchasi'
        ? _activities
        : _activities.where((a) => a.activityType == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hosil Farm • FARM-SCR-10',
              style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
            ),
            const Text(
              'Faoliyatlar Jurnali',
              style: HosilTypography.titleLarge,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Faoliyat kiritish',
            onPressed: _showAddActivityDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const HosilLoadingIndicator(message: 'Faoliyatlar jurnali yuklanmoqda...')
          : Column(
              children: [
                // Filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s16, vertical: HosilSpacing.s8),
                  child: Row(
                    children: _filters.map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: HosilSpacing.s8),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) setState(() => _selectedFilter = filter);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                Expanded(
                  child: filtered.isEmpty
                      ? HosilEmptyState(
                          icon: Icons.history_outlined,
                          title: 'Tanlangan turda faoliyat yoʻq',
                          description: 'Fermer xoʻjaligi kundalik ishlarini qayd eting.',
                          actionLabel: '+ Yangi faoliyat kiritish',
                          onAction: _showAddActivityDialog,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s16),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final act = filtered[index];
                            return Card(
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
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (act.notes?.isNotEmpty == true)
                                      Text(
                                        act.notes!,
                                        style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate700),
                                      ),
                                    Text(
                                      'Vaqt: ${act.activityTimestamp.toIso8601String().substring(0, 16)}',
                                      style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
                                    ),
                                  ],
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: HosilColors.greenSurface,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    '✓ Saqlangan',
                                    style: TextStyle(
                                      color: HosilColors.greenDark,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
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
        onPressed: _showAddActivityDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
