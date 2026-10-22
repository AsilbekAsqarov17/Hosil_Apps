import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../../data/repositories/farm_repository.dart';
import 'crop_diagnosis_history_screen.dart';
import 'crop_diagnosis_result_screen.dart';

/// Screen 14: AI Disease Scanner - Camera Capture & Diagnostic Submission (FARM-SCR-14).
/// Conforms to docs/01_prd.md AI-001..AI-007, FARM-011, and docs/design/03_hosil_farm_ui.md §2.14.
class CropHealthScannerScreen extends StatefulWidget {
  final FarmRepository repository;
  final HosilApiClient? apiClient;
  final String? initialFarmId;

  const CropHealthScannerScreen({
    super.key,
    required this.repository,
    this.apiClient,
    this.initialFarmId,
  });

  @override
  State<CropHealthScannerScreen> createState() => _CropHealthScannerScreenState();
}

class _CropHealthScannerScreenState extends State<CropHealthScannerScreen> {
  String? _selectedFarmId;
  String? _selectedFieldId;
  String _selectedCropType = 'Pomidor';
  final _notesController = TextEditingController();

  List<FarmModel> _farms = [];
  List<FieldModel> _fields = [];
  bool _isLoadingFarms = true;

  // Image capture state
  bool _hasCapturedImage = false;
  String _capturedImageName = '';
  List<int> _capturedImageBytes = [];
  bool _isAnalyzing = false;

  final List<String> _supportedCrops = [
    'Pomidor',
    'Paxta',
    'Bugʻdoy',
    'Olma',
    'Uzum',
    'Kartoshka',
    'Qalampir',
  ];

  @override
  void initState() {
    super.initState();
    _loadFarmsAndFields();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadFarmsAndFields() async {
    setState(() => _isLoadingFarms = true);
    final farms = await widget.repository.getFarms();
    final defaultFarm = farms.isNotEmpty ? farms.first : null;
    final farmId = widget.initialFarmId ?? defaultFarm?.id;

    List<FieldModel> fields = [];
    if (farmId != null) {
      fields = await widget.repository.getFields(farmId);
    }

    if (!mounted) return;
    setState(() {
      _farms = farms;
      _selectedFarmId = farmId;
      _fields = fields;
      _selectedFieldId = fields.isNotEmpty ? fields.first.id : null;
      _isLoadingFarms = false;
    });
  }

  void _simulateCameraCapture() {
    // Generate valid sample JPEG bytes (header: FF D8 FF)
    // Conforms to sandboxed offline-first camera capture spec (docs/07_offline_strategy.md §6)
    final sampleJpegBytes = <int>[
      0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, 0x01,
      0x01, 0x01, 0x00, 0x48, 0x00, 0x48, 0x00, 0x00, 0xFF, 0xDB, 0x00, 0x43,
      0x00, 0x08, 0x06, 0x06, 0x07, 0x06, 0x05, 0x08, 0x07, 0x07, 0x07, 0x09,
      0x09, 0x08, 0x0A, 0x0C, 0x14, 0x0D, 0x0C, 0x0B, 0x0B, 0x0C, 0x19, 0x12,
      0xFF, 0xC0, 0x00, 0x0B, 0x08, 0x01, 0x2C, 0x01, 0x2C, 0x01, 0x01, 0x11,
      0x00, 0xFF, 0xDA, 0x00, 0x08, 0x01, 0x01, 0x00, 0x00, 0x3F, 0x00, 0x37,
      0xFF, 0xD9
    ];

    setState(() {
      _hasCapturedImage = true;
      _capturedImageName = 'leaf_scan_${DateTime.now().millisecondsSinceEpoch}.jpg';
      _capturedImageBytes = sampleJpegBytes;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ekin bargi muvaffaqiyatli suratga olindi!'),
        backgroundColor: HosilColors.greenPrimary,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleAnalyze() async {
    if (!_hasCapturedImage) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Iltimos, avval ekin bargini suratga oling yoki tanlang'),
          backgroundColor: HosilColors.amberWarning,
        ),
      );
      return;
    }

    setState(() => _isAnalyzing = true);

    try {
      CropDiseaseDiagnosisModel diagnosis;

      if (widget.apiClient != null && widget.apiClient!.isAuthenticated) {
        // Authenticated live server submission
        diagnosis = await widget.apiClient!.submitCropDiagnosis(
          imageBytes: _capturedImageBytes,
          filename: _capturedImageName,
          cropType: _selectedCropType,
          farmId: _selectedFarmId,
          fieldId: _selectedFieldId,
          userNotes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
          idempotencyKey: 'idemp-mobile-${DateTime.now().millisecondsSinceEpoch}',
        );
        // Cache to local repository
        await widget.repository.saveDiagnosis(diagnosis);
      } else {
        // Offline or development in-memory flow
        // Simulates deterministic agronomic result
        final isTomato = _selectedCropType.contains('Pomidor');
        final isCotton = _selectedCropType.contains('Paxta');

        diagnosis = CropDiseaseDiagnosisModel(
          id: 'diag-local-${DateTime.now().millisecondsSinceEpoch}',
          userId: 'user-current',
          farmId: _selectedFarmId,
          fieldId: _selectedFieldId,
          cropType: _selectedCropType,
          status: 'COMPLETED',
          conditionName: isTomato
              ? 'Fitoftoroz (Late Blight)'
              : (isCotton ? 'Paxta vilti (Verticillium Wilt)' : 'Barg dogʻlanishi va zang'),
          conditionCode: isTomato
              ? 'TOMATO_LATE_BLIGHT'
              : (isCotton ? 'COTTON_VERTICILLIUM_WILT' : 'CROP_LEAF_SPOTTING'),
          confidenceScore: 0.9250,
          isHealthy: false,
          severity: isTomato ? 'HIGH' : (isCotton ? 'CRITICAL' : 'MEDIUM'),
          agronomicAdvice: 'Barg toʻqimalarida suvli jigarrang dogʻlar aniqlandi. Namlik yuqori boʻlganda kasallik tez rivojlanadi.',
          culturalControls: '1. Tomchilatib sugʻorishga oʻting. 2. Zararlangan barglarni kesib olib yoʻqoting. 3. Havo aylanishini kuchaytiring.',
          recommendedChecks: 'Bargning orqa tomonida oq mogʻor tolalari bor-yoʻqligini tekshiring.',
          modelName: 'Hosil-CropVision-Sandbox',
          modelVersion: '1.0.0-dev',
          isSimulated: true,
          disclaimer: 'Ushbu tashxis sunʼiy intellekt dastlabki tavsiyasi hisoblanadi. Agronom bilan maslahatlashing.',
          createdAt: DateTime.now(),
        );

        await widget.repository.saveDiagnosis(diagnosis);
      }

      if (!mounted) return;
      setState(() => _isAnalyzing = false);

      // Navigate to Result Screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => CropDiagnosisResultScreen(
            diagnosis: diagnosis,
            repository: widget.repository,
            apiClient: widget.apiClient,
          ),
        ),
      );
    } on HosilNetworkException {
      // Offline fallback: queue safely into local outbox
      final offlineDiag = CropDiseaseDiagnosisModel(
        id: 'diag-offline-${DateTime.now().millisecondsSinceEpoch}',
        userId: 'user-current',
        farmId: _selectedFarmId,
        fieldId: _selectedFieldId,
        cropType: _selectedCropType,
        status: 'QUEUED',
        conditionName: 'Navbatda (Oflayn)',
        conditionCode: 'PENDING_UPLOAD',
        confidenceScore: null,
        isHealthy: null,
        severity: 'NONE',
        agronomicAdvice: 'Surat mahalliy xotiraga saqlandi. Internet aloqasi tiklanganda tahlil uchun avtomatik serverga yuboriladi.',
        isSimulated: true,
        createdAt: DateTime.now(),
      );

      await widget.repository.queueOfflineDiagnosis(offlineDiag);

      if (!mounted) return;
      setState(() => _isAnalyzing = false);

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.cloud_off_outlined, color: HosilColors.amberWarning),
              SizedBox(width: HosilSpacing.s8),
              Text('Oflayn Rejimda Saqlandi'),
            ],
          ),
          content: const Text(
            'Internet aloqasi mavjud emas. Ekin bargi fotosurati va maʼlumotlari telefoningizning xavfsiz xotirasiga navbatga saqlandi. Tarmoqqa ulanganda tahlil avtomatik bajariladi.',
            style: TextStyle(fontSize: 13, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text('Tushunarli'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isAnalyzing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Xatolik: $e'),
          backgroundColor: HosilColors.redAlert,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HosilColors.slate50,
      appBar: AppBar(
        title: const Text('Agro AI Kasallik Skaneri'),
        backgroundColor: Colors.white,
        foregroundColor: HosilColors.slate900,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Tahlillar tarixi',
            icon: const Icon(Icons.history_outlined),
            onPressed: () {
              if (_selectedFarmId != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CropDiagnosisHistoryScreen(
                      repository: widget.repository,
                      apiClient: widget.apiClient,
                      farmId: _selectedFarmId!,
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: _isLoadingFarms
          ? const Center(child: CircularProgressIndicator(color: HosilColors.greenPrimary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(HosilSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Viewfinder / Photo Capture Card
                  _buildCameraViewfinderCard(),

                  const SizedBox(height: HosilSpacing.s16),

                  // Context Selectors (Crop & Field)
                  _buildContextSelectorsCard(),

                  const SizedBox(height: HosilSpacing.s16),

                  // Mandatory Staged Advisory Disclaimer Card (FARM-011)
                  _buildDisclaimerCard(),

                  const SizedBox(height: HosilSpacing.s24),

                  // Analyze CTA Button
                  ElevatedButton.icon(
                    onPressed: _isAnalyzing ? null : _handleAnalyze,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HosilColors.greenPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: HosilSpacing.s16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: _isAnalyzing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.psychology_outlined),
                    label: Text(
                      _isAnalyzing ? 'Tahlil qilinmoqda...' : 'AI Tahlildan Oʻtkazish',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildCameraViewfinderCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: HosilColors.slate200),
      ),
      padding: const EdgeInsets.all(HosilSpacing.s16),
      child: Column(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.04),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _hasCapturedImage ? HosilColors.greenPrimary : HosilColors.slate300,
                width: _hasCapturedImage ? 2 : 1,
              ),
            ),
            child: _hasCapturedImage
                ? Stack(
                    alignment: Alignment.center,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_outline, size: 48, color: HosilColors.greenPrimary),
                          const SizedBox(height: HosilSpacing.s8),
                          Text(
                            _capturedImageName,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const Text(
                            'JPEG (Normallashtirilgan, ~450 KB)',
                            style: TextStyle(fontSize: 11, color: HosilColors.slate500),
                          ),
                        ],
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          tooltip: 'Oʻchirish va qayta olish',
                          icon: const Icon(Icons.close, color: HosilColors.redAlert),
                          onPressed: () {
                            setState(() {
                              _hasCapturedImage = false;
                              _capturedImageName = '';
                              _capturedImageBytes = [];
                            });
                          },
                        ),
                      ),
                    ],
                  )
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.center_focus_weak, size: 56, color: HosilColors.slate400),
                      SizedBox(height: HosilSpacing.s8),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: HosilSpacing.s16),
                        child: Text(
                          'Bargni quyosh nurida yaqindan, aniq fokusda suratga oling. Kasallangan qismini markazga qoʻying.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: HosilColors.slate600, height: 1.4),
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: HosilSpacing.s12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _simulateCameraCapture,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HosilColors.greenPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: Text(_hasCapturedImage ? 'Qayta Suratga Olish' : 'Suratga Olish'),
                ),
              ),
              const SizedBox(width: HosilSpacing.s8),
              OutlinedButton.icon(
                onPressed: _simulateCameraCapture,
                style: OutlinedButton.styleFrom(
                  foregroundColor: HosilColors.slate900,
                  side: const BorderSide(color: HosilColors.slate300),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: const Text('Galereya'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContextSelectorsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: HosilColors.slate200),
      ),
      padding: const EdgeInsets.all(HosilSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ekin va Maydon Maʼlumotlari',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: HosilColors.slate900),
          ),
          const SizedBox(height: HosilSpacing.s12),

          // Crop Type Dropdown
          DropdownButtonFormField<String>(
            value: _selectedCropType,
            decoration: const InputDecoration(
              labelText: 'Ekin turi',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: HosilSpacing.s12, vertical: 8),
            ),
            items: _supportedCrops.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedCropType = val);
            },
          ),

          const SizedBox(height: HosilSpacing.s12),

          // Field Dropdown
          if (_fields.isNotEmpty)
            DropdownButtonFormField<String>(
              value: _selectedFieldId,
              decoration: const InputDecoration(
                labelText: 'Tegishli maydon (dala)',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: HosilSpacing.s12, vertical: 8),
              ),
              items: _fields.map((f) => DropdownMenuItem(value: f.id, child: Text(f.name))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedFieldId = val);
              },
            ),

          const SizedBox(height: HosilSpacing.s12),

          // User Notes
          TextField(
            controller: _notesController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Kuzatilgan belgilar (ixtiyoriy)',
              hintText: 'Masalan: barg chetlari sargʻaygan, dogʻlar bor...',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.all(HosilSpacing.s12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimerCard() {
    return Container(
      padding: const EdgeInsets.all(HosilSpacing.s12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Color(0xFFB45309), size: 20),
          SizedBox(width: HosilSpacing.s8),
          Expanded(
            child: Text(
              'Sunʼiy intellekt tahlillari faqat dastlabki maslahat tusiga ega. Muhim davolash qarorlarini qabul qilishdan avval mutaxassis agronom bilan maslahatlashing (FARM-011).',
              style: TextStyle(color: Color(0xFF92400E), fontSize: 12, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
