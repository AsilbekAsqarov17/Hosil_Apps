import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../../data/repositories/farm_repository.dart';
import 'crop_diagnosis_result_screen.dart';

/// Screen listing previous crop health inspections for a farm.
class CropDiagnosisHistoryScreen extends StatefulWidget {
  final FarmRepository repository;
  final HosilApiClient? apiClient;
  final String farmId;

  const CropDiagnosisHistoryScreen({
    super.key,
    required this.repository,
    this.apiClient,
    required this.farmId,
  });

  @override
  State<CropDiagnosisHistoryScreen> createState() => _CropDiagnosisHistoryScreenState();
}

class _CropDiagnosisHistoryScreenState extends State<CropDiagnosisHistoryScreen> {
  List<CropDiseaseDiagnosisModel> _diagnoses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    List<CropDiseaseDiagnosisModel> list = [];

    if (widget.apiClient != null && widget.apiClient!.isAuthenticated) {
      try {
        list = await widget.apiClient!.listCropDiagnoses(farmId: widget.farmId);
      } catch (_) {
        // Fallback to local offline cache
        list = await widget.repository.getDiagnoses(widget.farmId);
      }
    } else {
      list = await widget.repository.getDiagnoses(widget.farmId);
    }

    if (!mounted) return;
    setState(() {
      _diagnoses = list;
      _isLoading = false;
    });
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HosilColors.slate50,
      appBar: AppBar(
        title: const Text('Tahlillar Tarixi'),
        backgroundColor: Colors.white,
        foregroundColor: HosilColors.slate900,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: HosilColors.greenPrimary))
          : _diagnoses.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  color: HosilColors.greenPrimary,
                  onRefresh: _loadHistory,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(HosilSpacing.s16),
                    itemCount: _diagnoses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: HosilSpacing.s12),
                    itemBuilder: (ctx, index) {
                      final item = _diagnoses[index];
                      final severityColor = _getSeverityColor(item.severity);
                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: HosilColors.slate200),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CropDiagnosisResultScreen(
                                  diagnosis: item,
                                  repository: widget.repository,
                                  apiClient: widget.apiClient,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(HosilSpacing.s16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: HosilColors.greenPrimary.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        item.cropType,
                                        style: const TextStyle(
                                          color: HosilColors.greenPrimary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    if (item.confidencePercentage != null)
                                      Text(
                                        item.confidencePercentage!,
                                        style: TextStyle(
                                          color: severityColor,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: HosilSpacing.s8),
                                Text(
                                  item.conditionName ?? 'Noaniq tashxis',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: HosilColors.slate900,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today_outlined, size: 14, color: HosilColors.slate500),
                                    const SizedBox(width: 4),
                                    Text(
                                      item.createdAt != null
                                          ? '${item.createdAt!.day}.${item.createdAt!.month}.${item.createdAt!.year}'
                                          : 'Yaqinda',
                                      style: const TextStyle(fontSize: 12, color: HosilColors.slate500),
                                    ),
                                    const Spacer(),
                                    const Icon(Icons.arrow_forward_ios, size: 12, color: HosilColors.slate400),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(HosilSpacing.s24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.psychology_outlined, size: 64, color: HosilColors.slate300),
            const SizedBox(height: HosilSpacing.s16),
            const Text(
              'Hali tahlillar mavjud emas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: HosilColors.slate900,
              ),
            ),
            const SizedBox(height: HosilSpacing.s8),
            const Text(
              'Ekin barglarini AI skaneri orqali suratga olib, tahlildan oʻtkazishingiz mumkin.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: HosilColors.slate600),
            ),
          ],
        ),
      ),
    );
  }
}
