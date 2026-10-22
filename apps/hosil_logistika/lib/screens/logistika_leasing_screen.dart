import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import 'package:hosil_logistika/data/repositories/logistics_repository.dart';

/// Screen 14: Agricultural Equipment & Vehicle Leasing (LOG-SCR-14).
/// Conforms to docs/01_prd.md LEASE-001 - LEASE-005 and DEC-013.
class LogistikaLeasingScreen extends StatefulWidget {
  final LogisticsRepository? repository;
  final HosilApiClient? apiClient;

  const LogistikaLeasingScreen({
    super.key,
    this.repository,
    this.apiClient,
  });

  @override
  State<LogistikaLeasingScreen> createState() => _LogistikaLeasingScreenState();
}

class _LogistikaLeasingScreenState extends State<LogistikaLeasingScreen> with SingleTickerProviderStateMixin {
  late final LogisticsRepository _repo;
  late final TabController _tabController;

  List<EquipmentListingModel> _equipmentList = [];
  List<LeasingApplicationModel> _myApplications = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  String _selectedCategory = 'ALL';

  // Calculator state
  double _downPaymentPercent = 25.0;
  int _termMonths = 24;
  EquipmentListingModel? _selectedCalculatorEquipment;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? HttpLogisticsRepository(apiClient: widget.apiClient);
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final eq = await _repo.getEquipmentListings();
      final apps = await _repo.getMyLeasingApplications();
      if (!mounted) return;
      setState(() {
        _equipmentList = eq;
        _myApplications = apps;
        if (eq.isNotEmpty && _selectedCalculatorEquipment == null) {
          _selectedCalculatorEquipment = eq.first;
        }
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _userFriendlyErrorMessage(e);
        _isLoading = false;
      });
    }
  }

  String _userFriendlyErrorMessage(dynamic error) {
    if (error is HosilAuthException) {
      return error.isForbidden
          ? 'Amalni bajarish uchun ruxsat berilmagan'
          : 'Iltimos, profilingizdan tizimga kiring';
    }
    if (error is HosilApiException) {
      if (error.statusCode == 409) {
        return error.error.message.isNotEmpty
            ? error.error.message
            : 'Ushbu amal boʻyicha ziddiyat yuz berdi';
      }
      return error.error.message.isNotEmpty
          ? error.error.message
          : 'Server bilan aloqada xatolik yuz berdi (${error.statusCode})';
    }
    if (error is HosilNetworkException) {
      return 'Internet aloqasi yoʻq yoki server javob bermadi';
    }
    return error.toString();
  }

  double get _calcMarketValue => _selectedCalculatorEquipment?.marketValue ?? 240000000.0;
  double get _downPaymentAmount => _calcMarketValue * (_downPaymentPercent / 100);
  double get _financedAmount => _calcMarketValue - _downPaymentAmount;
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
        bottom: TabBar(
          controller: _tabController,
          labelColor: HosilColors.bluePrimary,
          indicatorColor: HosilColors.bluePrimary,
          tabs: const [
            Tab(text: 'Katalog va Kalkulyator'),
            Tab(text: 'Mening Arizalarim'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: HosilColors.bluePrimary))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildCatalogTab(),
                _buildApplicationsTab(),
              ],
            ),
    );
  }

  // =========================================================================
  // TAB 0: Catalog & Calculator
  // =========================================================================

  Widget _buildCatalogTab() {
    final filtered = _selectedCategory == 'ALL'
        ? _equipmentList
        : _equipmentList.where((e) => e.category == _selectedCategory).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(HosilSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildErrorBanner(),

          // DEC-013 Disclaimer Banner
          _buildDecDisclaimerBanner(),

          const SizedBox(height: HosilSpacing.s16),

          // Category filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildCategoryChip('Barchasi', 'ALL'),
                _buildCategoryChip('Traktorlar', 'TRACTOR'),
                _buildCategoryChip('Kombaynlar', 'COMBINE_HARVESTER'),
                _buildCategoryChip('Refrijeratorlar', 'REFRIGERATED_TRANSPORT'),
              ],
            ),
          ),

          const SizedBox(height: HosilSpacing.s16),

          // Equipment List Cards
          const Text('Mavjud Qishloq Xoʻjaligi Texnikalari', style: HosilTypography.titleLarge),
          const SizedBox(height: HosilSpacing.s8),

          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: HosilSpacing.s24),
              child: Center(child: Text('Ushbu toifada texnikalar topilmadi')),
            )
          else
            ...filtered.map(_buildEquipmentCard),

          const SizedBox(height: HosilSpacing.s24),

          // Calculator Card
          _buildCalculatorCard(),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, String code) {
    final isSelected = _selectedCategory == code;
    return Padding(
      padding: const EdgeInsets.only(right: HosilSpacing.s8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: HosilColors.blueSurface,
        labelStyle: TextStyle(
          color: isSelected ? HosilColors.blueDark : HosilColors.slate700,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        ),
        onSelected: (val) {
          if (val) setState(() => _selectedCategory = code);
        },
      ),
    );
  }

  Widget _buildEquipmentCard(EquipmentListingModel item) {
    return Card(
      margin: const EdgeInsets.only(bottom: HosilSpacing.s12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: HosilColors.slate200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(HosilSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: HosilColors.blueSurface,
                  child: Icon(
                    item.category == 'COMBINE_HARVESTER'
                        ? Icons.agriculture_outlined
                        : (item.category == 'REFRIGERATED_TRANSPORT'
                            ? Icons.local_shipping_outlined
                            : Icons.precision_manufacturing_outlined),
                    color: HosilColors.blueDark,
                  ),
                ),
                const SizedBox(width: HosilSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: HosilTypography.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        '${item.manufacturer} • ${item.yearOfManufacture ?? 2024} • ${item.region}',
                        style: const TextStyle(fontSize: 12, color: HosilColors.slate500),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s8, vertical: 4),
                  decoration: BoxDecoration(
                    color: HosilColors.greenSurface,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.availabilityStatus,
                    style: const TextStyle(color: HosilColors.greenDark, fontWeight: FontWeight.w700, fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: HosilSpacing.s12),
            if (item.specifications != null)
              Text(
                item.specifications!,
                style: const TextStyle(fontSize: 12, color: HosilColors.slate600, height: 1.4),
              ),
            const Divider(height: HosilSpacing.s24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Bozor bahosi:', style: TextStyle(fontSize: 11, color: HosilColors.slate500)),
                    Text(item.formattedMarketValue, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Oylik toʻlov (taxminiy):', style: TextStyle(fontSize: 11, color: HosilColors.slate500)),
                    Text(
                      item.formattedMonthlyRate,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: HosilColors.bluePrimary),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () => _openApplicationDialog(item),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HosilColors.bluePrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s12, vertical: 8),
                  ),
                  child: const Text('Ariza Topshirish', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalculatorCard() {
    return HosilCard(
      backgroundColor: HosilColors.slate50,
      border: Border.all(color: HosilColors.slate200),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Lizing kalkulyatori (Taxminiy hisob)', style: HosilTypography.titleMedium),
          const SizedBox(height: HosilSpacing.s12),

          // Model dropdown
          DropdownButtonFormField<EquipmentListingModel>(
            value: _selectedCalculatorEquipment,
            decoration: const InputDecoration(
              labelText: 'Texnika modelini tanlang',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: HosilSpacing.s12, vertical: 8),
            ),
            items: _equipmentList.map((e) => DropdownMenuItem(value: e, child: Text(e.title))).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedCalculatorEquipment = val);
            },
          ),

          const SizedBox(height: HosilSpacing.s16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Bozor bahosi:', style: HosilTypography.bodyMedium),
              Text(
                _selectedCalculatorEquipment?.formattedMarketValue ?? '240 mln UZS',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ],
          ),

          const Divider(height: HosilSpacing.s24),

          // Down payment slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Boshlangʻich toʻlov:', style: HosilTypography.bodyMedium),
              Text(
                '${_downPaymentPercent.toInt()}% (${(_downPaymentAmount / 1000000).toStringAsFixed(1)} mln UZS)',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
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
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    if (_errorMessage == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: HosilSpacing.s16),
      padding: const EdgeInsets.all(HosilSpacing.s12),
      decoration: BoxDecoration(
        color: HosilColors.redSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: HosilColors.redAlert.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: HosilColors.redAlert),
          const SizedBox(width: HosilSpacing.s12),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: HosilColors.redAlert, fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: _loadData,
            child: const Text('Qayta urinish', style: TextStyle(fontWeight: FontWeight.w700, color: HosilColors.redAlert)),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 1: Applications & Contracts
  // =========================================================================

  Widget _buildApplicationsTab() {
    return Column(
      children: [
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(HosilSpacing.s16, HosilSpacing.s16, HosilSpacing.s16, 0),
            child: _buildErrorBanner(),
          ),
        Expanded(
          child: _myApplications.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(HosilSpacing.s32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.assignment_outlined, size: 48, color: HosilColors.slate400),
                        const SizedBox(height: HosilSpacing.s16),
                        const Text(
                          'Sizda hali lizing arizalari mavjud emas',
                          style: HosilTypography.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: HosilSpacing.s8),
                        const Text(
                          'Texnikalar katalogidan oʻzingizga kerakli texnikani tanlab, ariza topshirishingiz mumkin.',
                          style: TextStyle(color: HosilColors.slate500, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: HosilSpacing.s16),
                        ElevatedButton(
                          onPressed: () => _tabController.animateTo(0),
                          style: ElevatedButton.styleFrom(backgroundColor: HosilColors.bluePrimary, foregroundColor: Colors.white),
                          child: const Text('Katalogni Koʻrish'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(HosilSpacing.s16),
                  itemCount: _myApplications.length,
                  itemBuilder: (context, idx) {
                    final app = _myApplications[idx];
                    return _buildApplicationCard(app);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildApplicationCard(LeasingApplicationModel app) {
    Color badgeColor = HosilColors.bluePrimary;
    Color badgeBg = HosilColors.blueSurface;

    if (app.isApproved || app.isContractSigned) {
      badgeColor = HosilColors.greenDark;
      badgeBg = HosilColors.greenSurface;
    } else if (app.isRejected || app.isWithdrawn) {
      badgeColor = HosilColors.redDark;
      badgeBg = HosilColors.redSurface;
    } else if (app.isDraft) {
      badgeColor = HosilColors.slate600;
      badgeBg = HosilColors.slate100;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: HosilSpacing.s12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: HosilColors.slate200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(HosilSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(app.applicationNumber, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s8, vertical: 4),
                  decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(4)),
                  child: Text(
                    app.statusDisplayUz,
                    style: TextStyle(color: badgeColor, fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: HosilSpacing.s8),
            Text(
              'Ariza beruvchi: ${app.applicantName} (${app.applicantBusinessType})',
              style: const TextStyle(fontSize: 13, color: HosilColors.slate700),
            ),
            Text(
              'Lizing summasi: ${(app.estimatedEquipmentCost / 1000000).toStringAsFixed(1)} mln ${app.currency} | Muddat: ${app.desiredTermMonths} oy',
              style: const TextStyle(fontSize: 12, color: HosilColors.slate500),
            ),
            if (app.approvedMonthlyInstallment != null) ...[
              const SizedBox(height: 4),
              Text(
                'Maʼqullangan oylik toʻlov: ${(app.approvedMonthlyInstallment! / 1000000).toStringAsFixed(2)} mln UZS',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: HosilColors.greenPrimary),
              ),
            ],
            if (app.rejectionReason != null) ...[
              const SizedBox(height: 4),
              Text(
                'Rad etish sababi: ${app.rejectionReason}',
                style: const TextStyle(fontSize: 12, color: HosilColors.redDark),
              ),
            ],
            const Divider(height: HosilSpacing.s24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (app.isApproved || app.isContractPending || app.isContractSigned)
                  ElevatedButton.icon(
                    onPressed: () => _openContractModal(app),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HosilColors.bluePrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s12, vertical: 8),
                    ),
                    icon: const Icon(Icons.description_outlined, size: 16),
                    label: const Text('Shartnoma va Grafika', style: TextStyle(fontSize: 12)),
                  ),
                if (app.isDraft || app.isSubmitted) ...[
                  const SizedBox(width: HosilSpacing.s8),
                  OutlinedButton(
                    onPressed: () => _handleWithdrawApplication(app),
                    style: OutlinedButton.styleFrom(foregroundColor: HosilColors.redDark),
                    child: const Text('Qaytarib Olish', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // Application Modal / Bottom Sheet
  // =========================================================================

  void _openApplicationDialog(EquipmentListingModel item) {
    final nameCtrl = TextEditingController(text: 'Bahodir Dehqon');
    final phoneCtrl = TextEditingController(text: '+998 91 123 45 67');
    final notesCtrl = TextEditingController();
    String businessType = 'FERMER';
    double appDownPayment = item.marketValue * 0.25;
    int appTerm = item.minTermMonths;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final appPrincipal = item.marketValue - appDownPayment;
            final annualInterest = appPrincipal * 0.18 * (appTerm / 12);
            final monthly = (appPrincipal + annualInterest) / appTerm;

            return Padding(
              padding: EdgeInsets.only(
                left: HosilSpacing.s16,
                right: HosilSpacing.s16,
                top: HosilSpacing.s16,
                bottom: MediaQuery.of(context).viewInsets.bottom + HosilSpacing.s16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Lizing Arizasi: ${item.modelName}', style: HosilTypography.titleLarge),
                        IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                      ],
                    ),
                    const Divider(),

                    Text('Bozor narxi: ${item.formattedMarketValue}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: HosilSpacing.s12),

                    // Business type
                    const Text('Xoʻjalik yuridik shakli:', style: HosilTypography.labelMedium),
                    const SizedBox(height: 4),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'FERMER', label: Text('Fermer')),
                        ButtonSegment(value: 'DEHQON', label: Text('Dehqon')),
                        ButtonSegment(value: 'MCHJ', label: Text('MCHJ')),
                      ],
                      selected: {businessType},
                      onSelectionChanged: (val) => setModalState(() => businessType = val.first),
                    ),

                    const SizedBox(height: HosilSpacing.s12),

                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'F.I.SH / Xoʻjalik nomi', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: HosilSpacing.s8),
                    TextField(
                      controller: phoneCtrl,
                      decoration: const InputDecoration(labelText: 'Bogʻlanish telefoni', border: OutlineInputBorder()),
                    ),

                    const SizedBox(height: HosilSpacing.s12),

                    // Term
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Lizing muddati:'),
                        DropdownButton<int>(
                          value: appTerm,
                          items: const [
                            DropdownMenuItem(value: 12, child: Text('12 oy')),
                            DropdownMenuItem(value: 24, child: Text('24 oy')),
                            DropdownMenuItem(value: 36, child: Text('36 oy')),
                          ],
                          onChanged: (val) {
                            if (val != null) setModalState(() => appTerm = val);
                          },
                        ),
                      ],
                    ),

                    // Down payment
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Boshlangʻich toʻlov:'),
                        Text('${(appDownPayment / 1000000).toStringAsFixed(1)} mln UZS (${(appDownPayment / item.marketValue * 100).toInt()}%)',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    Slider(
                      value: appDownPayment,
                      min: item.marketValue * 0.20,
                      max: item.marketValue * 0.50,
                      divisions: 6,
                      activeColor: HosilColors.bluePrimary,
                      onChanged: (val) => setModalState(() => appDownPayment = val),
                    ),

                    Container(
                      padding: const EdgeInsets.all(HosilSpacing.s8),
                      decoration: BoxDecoration(color: HosilColors.blueSurface, borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Kutilayotgan oylik toʻlov:', style: TextStyle(fontSize: 12)),
                          Text('${(monthly / 1000000).toStringAsFixed(2)} mln UZS/oy',
                              style: const TextStyle(fontWeight: FontWeight.w800, color: HosilColors.blueDark)),
                        ],
                      ),
                    ),

                    const SizedBox(height: HosilSpacing.s12),

                    TextField(
                      controller: notesCtrl,
                      decoration: const InputDecoration(labelText: 'Maqsad va izohlar (ixtiyoriy)', border: OutlineInputBorder()),
                    ),

                    const SizedBox(height: HosilSpacing.s16),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              Navigator.pop(ctx);
                              await _saveApplication(item, nameCtrl.text, phoneCtrl.text, businessType, appTerm, appDownPayment, notesCtrl.text, isDraft: true);
                            },
                            child: const Text('Qoralama'),
                          ),
                        ),
                        const SizedBox(width: HosilSpacing.s12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () async {
                              Navigator.pop(ctx);
                              await _saveApplication(item, nameCtrl.text, phoneCtrl.text, businessType, appTerm, appDownPayment, notesCtrl.text, isDraft: false);
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: HosilColors.bluePrimary, foregroundColor: Colors.white),
                            child: const Text('Arizani Yuborish'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _saveApplication(
    EquipmentListingModel item,
    String name,
    String phone,
    String businessType,
    int term,
    double downPayment,
    String notes, {
    required bool isDraft,
  }) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final idempKey = 'app-${DateTime.now().millisecondsSinceEpoch}-${item.id.length > 8 ? item.id.substring(0, 8) : item.id}';
    final newApp = LeasingApplicationModel(
      id: '',
      applicationNumber: '',
      applicantUserId: 'current-user-01',
      equipmentId: item.id,
      applicantBusinessType: businessType,
      applicantName: name.trim().isEmpty ? 'Bahodir Dehqon' : name.trim(),
      applicantPhone: phone.trim().isEmpty ? '+998901234567' : phone.trim(),
      desiredTermMonths: term,
      proposedDownPayment: downPayment,
      estimatedEquipmentCost: item.marketValue,
      intendedUseNotes: notes.trim().isNotEmpty ? notes.trim() : null,
      status: isDraft ? 'DRAFT' : 'SUBMITTED',
      idempotencyKey: idempKey,
    );

    try {
      if (isDraft) {
        await _repo.saveDraftLeasingApplication(newApp);
      } else {
        await _repo.submitLeasingApplication(newApp);
      }

      await _loadData();
      if (!mounted) return;
      _tabController.animateTo(1);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isDraft ? 'Ariza qoralama sifatida saqlandi' : 'Lizing arizasi yuborildi va koʻrib chiqildi!'),
          backgroundColor: HosilColors.bluePrimary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_userFriendlyErrorMessage(e)),
          backgroundColor: HosilColors.redDark,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _handleWithdrawApplication(LeasingApplicationModel app) async {
    try {
      await _repo.withdrawLeasingApplication(app.id, reason: 'Foydalanuvchi tomonidan bekor qilindi');
      await _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ariza muvaffaqiyatli qaytarib olindi'), backgroundColor: HosilColors.slate700),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_userFriendlyErrorMessage(e)),
          backgroundColor: HosilColors.redDark,
        ),
      );
    }
  }

  // =========================================================================
  // Contract & Repayment Schedule Modal
  // =========================================================================

  Future<void> _openContractModal(LeasingApplicationModel app) async {
    try {
      final contract = await _repo.getContractForApplication(app.id);
      if (contract == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ushbu ariza boʻyicha shartnoma hali tayyorlanmagan'),
            backgroundColor: HosilColors.amberDark,
          ),
        );
        return;
      }
      final schedules = await _repo.getRepaymentSchedule(contract.id);

      if (!mounted) return;
      bool isSigning = false;
      showDialog(
        context: context,
        builder: (ctx) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Shartnoma: ${contract.contractNumber}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s8, vertical: 4),
                      decoration: BoxDecoration(
                        color: contract.isActive ? HosilColors.greenSurface : HosilColors.amberSurface,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        contract.statusDisplayUz,
                        style: TextStyle(
                          color: contract.isActive ? HosilColors.greenDark : HosilColors.amberDark,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                content: SizedBox(
                  width: double.maxFinite,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Partner bank info
                        Text('Moliyalovchi bank: ${contract.partnerBankCode} (Simulyatsiya)',
                            style: const TextStyle(fontSize: 12, color: HosilColors.slate600)),
                        Text('Asosiy qarz: ${(contract.approvedPrincipal / 1000000).toStringAsFixed(1)} mln UZS',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        Text('Oylik toʻlov: ${(contract.monthlyInstallment / 1000000).toStringAsFixed(2)} mln UZS | Muddat: ${contract.termMonths} oy',
                            style: const TextStyle(fontSize: 12, color: HosilColors.slate600)),
                        const Divider(height: HosilSpacing.s24),

                        const Text('Oylik Toʻlovlar Grafigi', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        const SizedBox(height: HosilSpacing.s8),

                        if (schedules.isEmpty)
                          const Text('Toʻlov grafigi mavjud emas', style: TextStyle(fontSize: 12))
                        else
                          ...schedules.take(6).map((sch) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('${sch.installmentNumber}-oy (${sch.dueDate})', style: const TextStyle(fontSize: 12)),
                                    Text(
                                      '${(sch.totalInstallment / 1000000).toStringAsFixed(2)} mln UZS',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                    ),
                                    Text(sch.status, style: const TextStyle(fontSize: 11, color: HosilColors.slate500)),
                                  ],
                                ),
                              )),

                        if (schedules.length > 6)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text('... va yana ${schedules.length - 6} ta oylik toʻlov', style: const TextStyle(fontSize: 11, color: HosilColors.slate500)),
                          ),

                        const SizedBox(height: HosilSpacing.s12),
                        Container(
                          padding: const EdgeInsets.all(HosilSpacing.s8),
                          decoration: BoxDecoration(color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(4)),
                          child: const Text(
                            'Eslatma: Ushbu shartnoma DEC-013 sinov simulyatsiyasi hisoblanadi. Haqiqiy bank kreditini yuklamaydi.',
                            style: TextStyle(fontSize: 11, color: Color(0xFF92400E)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  if (contract.isPendingSignature)
                    ElevatedButton(
                      onPressed: isSigning
                          ? null
                          : () async {
                              setDialogState(() => isSigning = true);
                              final messenger = ScaffoldMessenger.of(this.context);
                              final navigator = Navigator.of(ctx);
                              try {
                                await _repo.signContract(contract.id);
                                await _loadData();
                                navigator.pop();
                                messenger.showSnackBar(
                                  const SnackBar(
                                    content: Text('Lizing shartnomasi imzolandi va faollashtirildi!'),
                                    backgroundColor: HosilColors.greenPrimary,
                                  ),
                                );
                              } catch (e) {
                                setDialogState(() => isSigning = false);
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(_userFriendlyErrorMessage(e)),
                                    backgroundColor: HosilColors.redDark,
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(backgroundColor: HosilColors.greenPrimary, foregroundColor: Colors.white),
                      child: isSigning
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Shartnomani Imzolash'),
                    ),
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Yopish')),
                ],
              );
            },
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_userFriendlyErrorMessage(e)),
          backgroundColor: HosilColors.redDark,
        ),
      );
    }
  }

  Widget _buildDecDisclaimerBanner() {
    return Container(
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
                  'DEC-013 Moliyaviy sheriklik holati (Simulyatsiya):',
                  style: TextStyle(fontWeight: FontWeight.w700, color: HosilColors.amberDark, fontSize: 13),
                ),
                SizedBox(height: 4),
                Text(
                  'Qishloq xoʻjaligi texnikalari lizing arizalari hamkor bank (Agrobank) integratsiyasi sinov rejimida ishlamoqda. Taqdim etilgan qarorlar simulyatsiya hisoblanadi.',
                  style: TextStyle(color: HosilColors.amberDark, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
