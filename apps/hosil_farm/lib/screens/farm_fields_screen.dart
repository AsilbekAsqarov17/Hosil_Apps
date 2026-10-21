import 'package:flutter/material.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../data/repositories/farm_repository.dart';

/// Screen 3: Field Inventory & Map/List View (FARM-SCR-03 & FARM-SCR-05).
class FarmFieldsScreen extends StatefulWidget {
  final FarmRepository repository;

  const FarmFieldsScreen({super.key, required this.repository});

  @override
  State<FarmFieldsScreen> createState() => _FarmFieldsScreenState();
}

class _FarmFieldsScreenState extends State<FarmFieldsScreen> {
  int _viewMode = 0; // 0: Roʻyxat, 1: Xarita
  List<FieldModel> _fields = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFields();
  }

  Future<void> _loadFields() async {
    setState(() => _isLoading = true);
    final fields = await widget.repository.getFields('farm-001');
    setState(() {
      _fields = fields;
      _isLoading = false;
    });
  }

  void _showAddFieldDialog() {
    final nameController = TextEditingController();
    final areaController = TextEditingController();
    final notesController = TextEditingController();
    String areaUnit = 'HA';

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
              const Text('Yangi dala qoʻshish (FARM-SCR-05)', style: HosilTypography.titleLarge),
              const SizedBox(height: HosilSpacing.s12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Dala nomi / Raqami',
                  hintText: 'Masalan: 3-Maydon (Gʻarbiy)',
                ),
              ),
              const SizedBox(height: HosilSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: areaController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Maydon oʻlchami',
                        hintText: '5.0',
                      ),
                    ),
                  ),
                  const SizedBox(width: HosilSpacing.s12),
                  DropdownButton<String>(
                    value: areaUnit,
                    items: const [
                      DropdownMenuItem(value: 'HA', child: Text('Gektar (ha)')),
                      DropdownMenuItem(value: 'SOTKA', child: Text('Sotka')),
                    ],
                    onChanged: (val) => setModalState(() => areaUnit = val!),
                  ),
                ],
              ),
              const SizedBox(height: HosilSpacing.s12),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  labelText: 'Tuproq va sugʻorish eslatmalari',
                  hintText: 'Tomchilatib sugʻorish, shoʻrlanmagan boʻz tuproq',
                ),
              ),
              const SizedBox(height: HosilSpacing.s16),
              SizedBox(
                width: double.infinity,
                child: HosilButton(
                  label: 'Maydonni saqlash',
                  icon: const Icon(Icons.check, size: 20),
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Dala nomini kiriting')),
                      );
                      return;
                    }
                    final newField = FieldModel(
                      id: 'fld-${DateTime.now().millisecondsSinceEpoch}',
                      farmId: 'farm-001',
                      name: name,
                      area: areaController.text.trim().isNotEmpty ? areaController.text.trim() : '1.0',
                      areaUnit: areaUnit,
                      notes: notesController.text.trim(),
                    );
                    await widget.repository.addField(newField);
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                    }
                    _loadFields();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Dala muvaffaqiyatli qoʻshildi!')),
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
              'Hosil Farm • FARM-SCR-03',
              style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
            ),
            const Text(
              'Dalalar va Maydonlar',
              style: HosilTypography.titleLarge,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Dala qoʻshish',
            onPressed: _showAddFieldDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const HosilLoadingIndicator(message: 'Dalalar yuklanmoqda...')
          : Column(
              children: [
                // Segmented control: Roʻyxat / Xarita
                Padding(
                  padding: const EdgeInsets.all(HosilSpacing.s16),
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 0, label: Text('Roʻyxat'), icon: Icon(Icons.list)),
                      ButtonSegment(value: 1, label: Text('Xarita chegaralari'), icon: Icon(Icons.map_outlined)),
                    ],
                    selected: {_viewMode},
                    onSelectionChanged: (val) => setState(() => _viewMode = val.first),
                  ),
                ),

                Expanded(
                  child: _viewMode == 1
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(HosilSpacing.s24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.map_outlined, size: 64, color: HosilColors.slate400),
                                const SizedBox(height: HosilSpacing.s16),
                                const Text(
                                  'GPS Poligon chegaralari',
                                  style: HosilTypography.titleLarge,
                                ),
                                const SizedBox(height: HosilSpacing.s8),
                                Text(
                                  'Dala chegaralarini GPS koordinatalari orqali xaritada chizish moduli offline xaritalar paketi ulanganda faollashadi.',
                                  textAlign: TextAlign.center,
                                  style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _fields.isEmpty
                          ? HosilEmptyState(
                              icon: Icons.map_outlined,
                              title: 'Dalalar mavjud emas',
                              description: 'Fermer xoʻjaligingizning birinchi dalasini qoʻshing.',
                              actionLabel: '+ Dala qoʻshish',
                              onAction: _showAddFieldDialog,
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s16),
                              itemCount: _fields.length,
                              itemBuilder: (context, index) {
                                final field = _fields[index];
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
                                            Text(field.name, style: HosilTypography.titleMedium),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: HosilColors.greenSurface,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                '${field.area ?? 0} ${field.areaUnit}',
                                                style: const TextStyle(
                                                  color: HosilColors.greenDark,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (field.notes != null && field.notes!.isNotEmpty) ...[
                                          const SizedBox(height: HosilSpacing.s8),
                                          Text(
                                            field.notes!,
                                            style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
                                          ),
                                        ],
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
        onPressed: _showAddFieldDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
