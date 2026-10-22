import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../../data/repositories/farm_repository.dart';

/// Screen 15: AI Disease Diagnosis Result Screen (FARM-SCR-15).
/// Conforms to docs/01_prd.md AI-003, AI-004, FARM-011, and docs/design/03_hosil_farm_ui.md.
class CropDiagnosisResultScreen extends StatefulWidget {
  final CropDiseaseDiagnosisModel diagnosis;
  final FarmRepository repository;
  final HosilApiClient? apiClient;

  const CropDiagnosisResultScreen({
    super.key,
    required this.diagnosis,
    required this.repository,
    this.apiClient,
  });

  @override
  State<CropDiagnosisResultScreen> createState() => _CropDiagnosisResultScreenState();
}

class _CropDiagnosisResultScreenState extends State<CropDiagnosisResultScreen> {
  bool _isConverting = false;
  bool _convertedToActivity = false;

  Color _getSeverityColor(String? severity) {
    switch (severity?.toUpperCase()) {
      case 'CRITICAL':
        return HosilColors.redDark;
      case 'HIGH':
        return HosilColors.redAlert;
      case 'MEDIUM':
        return HosilColors.amberWarning;
      case 'LOW':
        return HosilColors.bluePrimary;
      case 'NONE':
      default:
        return HosilColors.greenPrimary;
    }
  }

  Future<void> _handleConvertToActivity() async {
    if (_convertedToActivity || _isConverting) return;
    setState(() => _isConverting = true);

    try {
      if (widget.apiClient != null && widget.apiClient!.isAuthenticated) {
        await widget.apiClient!.convertDiagnosisToActivity(
          widget.diagnosis.id,
          activityType: widget.diagnosis.isHealthy == true ? 'SCOUTING' : 'PESTICIDE',
          additionalNotes: 'AI tahlilidan saqlangan faoliyat',
        );
      } else {
        // Fallback to local repository
        final activity = FarmActivityModel(
          id: 'act-${DateTime.now().millisecondsSinceEpoch}',
          cropCycleId: widget.diagnosis.cropCycleId ?? 'crop-001',
          fieldId: widget.diagnosis.fieldId ?? 'fld-001',
          activityType: widget.diagnosis.isHealthy == true ? 'Kuzatuv' : 'Dorilash',
          activityTimestamp: DateTime.now(),
          notes: '[AI Tahlili]: ${widget.diagnosis.conditionName ?? 'Kasallik'} (${widget.diagnosis.confidencePercentage ?? ''})\n'
              '${widget.diagnosis.culturalControls ?? ''}',
          syncVersion: 1,
        );
        await widget.repository.recordActivity(activity);
      }

      if (!mounted) return;
      setState(() {
        _convertedToActivity = true;
        _isConverting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tashxis fermerlik faoliyati jurnaliga muvaffaqiyatli saqlandi!'),
          backgroundColor: HosilColors.greenPrimary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isConverting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Xatolik yuz berdi: $e'),
          backgroundColor: HosilColors.redAlert,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final diag = widget.diagnosis;
    final severityColor = _getSeverityColor(diag.severity);

    return Scaffold(
      backgroundColor: HosilColors.slate50,
      appBar: AppBar(
        title: const Text('AI Tashxis Natijasi'),
        backgroundColor: Colors.white,
        foregroundColor: HosilColors.slate900,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(HosilSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status and Condition Header Card
            Container(
              padding: const EdgeInsets.all(HosilSpacing.s16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: HosilColors.slate200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s8, vertical: 4),
                        decoration: BoxDecoration(
                          color: HosilColors.greenPrimary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          diag.cropType.toUpperCase(),
                          style: const TextStyle(
                            color: HosilColors.greenPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s8, vertical: 4),
                        decoration: BoxDecoration(
                          color: severityColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          diag.severity != null ? 'Xavf: ${diag.severity}' : 'Holat: ${diag.status}',
                          style: TextStyle(
                            color: severityColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: HosilSpacing.s12),
                  Text(
                    diag.conditionName ?? 'Aniqlanmagan holat',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: HosilColors.slate900,
                    ),
                  ),
                  const SizedBox(height: HosilSpacing.s8),
                  if (diag.confidenceScore != null) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Ishonchlilik darajasi:',
                          style: TextStyle(fontSize: 13, color: HosilColors.slate600),
                        ),
                        Text(
                          diag.confidencePercentage ?? '',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: diag.confidenceScore! > 0.70 ? HosilColors.greenPrimary : HosilColors.amberWarning,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: HosilSpacing.s8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: diag.confidenceScore,
                        minHeight: 8,
                        backgroundColor: HosilColors.slate200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          diag.confidenceScore! > 0.70 ? HosilColors.greenPrimary : HosilColors.amberWarning,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: HosilSpacing.s16),

            // Mandatory Staged Advisory Disclaimer Card (FARM-011)
            Container(
              padding: const EdgeInsets.all(HosilSpacing.s16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: Color(0xFFB45309), size: 22),
                  SizedBox(width: HosilSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Agronomik Maslahat Ogohlantirishi (FARM-011):',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB45309),
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Ushbu tashxis sunʼiy intellekt tomonidan dastlabki tavsiya sifatida taqdim etildi. Kimyoviy preparatlar yoki dozalash boʻyicha yakuniy qaror qabul qilishdan avval mutaxassis agronom bilan maslahatlashing.',
                          style: TextStyle(
                            color: Color(0xFF92400E),
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: HosilSpacing.s16),

            // Agronomic Advice & Symptoms
            if (diag.agronomicAdvice != null && diag.agronomicAdvice!.isNotEmpty) ...[
              _buildSectionCard(
                title: 'Alomatlar va Tahlil',
                icon: Icons.biotech_outlined,
                content: diag.agronomicAdvice!,
              ),
              const SizedBox(height: HosilSpacing.s16),
            ],

            // Cultural & Biological Controls
            if (diag.culturalControls != null && diag.culturalControls!.isNotEmpty) ...[
              _buildSectionCard(
                title: 'Tavsiya Etilgan Agrotexnik Choralar',
                icon: Icons.eco_outlined,
                content: diag.culturalControls!,
              ),
              const SizedBox(height: HosilSpacing.s16),
            ],

            // Visual Checks
            if (diag.recommendedChecks != null && diag.recommendedChecks!.isNotEmpty) ...[
              _buildSectionCard(
                title: 'Qoʻshimcha Vizual Tekshiruvlar',
                icon: Icons.search_outlined,
                content: diag.recommendedChecks!,
              ),
              const SizedBox(height: HosilSpacing.s16),
            ],

            // Model Provenance Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s12, vertical: HosilSpacing.s8),
              decoration: BoxDecoration(
                color: HosilColors.slate100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.memory_outlined, size: 14, color: HosilColors.slate500),
                  const SizedBox(width: HosilSpacing.s8),
                  Flexible(
                    child: Text(
                      'Model: ${diag.modelName ?? 'Hosil-AI'} (${diag.modelVersion ?? 'v1.0'}) | ${diag.isSimulated ? "Simulyatsiya maʼlumoti" : "Tasdiqlangan model"}',
                      style: const TextStyle(fontSize: 11, color: HosilColors.slate600),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: HosilSpacing.s24),

            // Action CTAs
            ElevatedButton.icon(
              onPressed: _convertedToActivity ? null : _handleConvertToActivity,
              style: ElevatedButton.styleFrom(
                backgroundColor: HosilColors.greenPrimary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: HosilSpacing.s16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: _isConverting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : Icon(_convertedToActivity ? Icons.check_circle_outline : Icons.assignment_turned_in_outlined),
              label: Text(
                _convertedToActivity ? 'Faoliyatga saqlandi' : 'Faoliyat Jurnaliga Saqlash',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),

            const SizedBox(height: HosilSpacing.s12),

            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: HosilColors.slate900,
                side: const BorderSide(color: HosilColors.slate300),
                padding: const EdgeInsets.symmetric(vertical: HosilSpacing.s16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Yangi Rasm Olish', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(HosilSpacing.s16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: HosilColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: HosilColors.greenPrimary),
              const SizedBox(width: HosilSpacing.s8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: HosilColors.slate900,
                ),
              ),
            ],
          ),
          const SizedBox(height: HosilSpacing.s8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 13,
              color: HosilColors.slate700,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
