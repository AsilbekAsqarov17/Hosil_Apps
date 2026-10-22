import 'package:hosil_shared_models/hosil_shared_models.dart';

/// Architectural contract defining the repository boundary for Hosil Farm.
/// Conforms to docs/07_offline_strategy.md §2 and docs/design/03_hosil_farm_ui.md.
abstract class FarmRepository {
  Future<List<FarmModel>> getFarms();
  Future<List<FieldModel>> getFields(String farmId);
  Future<void> addField(FieldModel field);
  Future<List<CropCycleModel>> getCropCycles(String farmId);
  Future<void> addCropCycle(CropCycleModel cropCycle);
  Future<List<FarmActivityModel>> getActivities(String farmId);
  Future<void> recordActivity(FarmActivityModel activity);
  Future<List<CropDiseaseDiagnosisModel>> getDiagnoses(String farmId);
  Future<void> saveDiagnosis(CropDiseaseDiagnosisModel diagnosis);
  Future<void> queueOfflineDiagnosis(CropDiseaseDiagnosisModel diagnosis);
  Future<(SyncStatus status, int pendingCount)> getSyncStatus();
}

/// In-memory reactive repository implementing local storage semantics for development
/// and physical Android device verification before full Drift SQLite outbox engine is provisioned.
class InMemoryFarmRepository implements FarmRepository {
  final List<FarmModel> _farms = [
    const FarmModel(
      id: 'farm-001',
      name: 'Baraka Fermer Xoʻjaligi',
      region: 'Toshkent viloyati',
      district: 'Yangiyoʻl tumani',
      totalAreaHa: '25.5',
      legalType: 'FERMER_XOJALIGI',
    ),
  ];

  final List<FieldModel> _fields = [
    const FieldModel(
      id: 'fld-001',
      farmId: 'farm-001',
      name: '1-Maydon (Shimoliy)',
      area: '5.0',
      areaUnit: 'HA',
      notes: 'Tomchilatib sugʻorish tizimi mavjud',
    ),
    const FieldModel(
      id: 'fld-002',
      farmId: 'farm-001',
      name: '2-Maydon (Janubiy)',
      area: '7.5',
      areaUnit: 'HA',
      notes: 'Kanal suvi orqali sugʻoriladi',
    ),
  ];

  final List<CropCycleModel> _cropCycles = [
    CropCycleModel(
      id: 'crop-001',
      fieldId: 'fld-001',
      cropType: 'Pomidor',
      variety: 'Elita F1',
      plantingDate: DateTime.now().subtract(const Duration(days: 45)),
      expectedHarvestDate: DateTime.now().add(const Duration(days: 35)),
      status: 'ACTIVE',
    ),
  ];

  final List<FarmActivityModel> _activities = [
    FarmActivityModel(
      id: 'act-001',
      cropCycleId: 'crop-001',
      fieldId: 'fld-001',
      activityType: 'Sugʻorish',
      activityTimestamp: DateTime.now().subtract(const Duration(hours: 6)),
      quantity: '4',
      unit: 'soat',
      notes: 'Tomchilatib sugʻorish tizimi ishlatildi',
      syncVersion: 1,
    ),
    FarmActivityModel(
      id: 'act-002',
      cropCycleId: 'crop-001',
      fieldId: 'fld-001',
      activityType: 'Oʻgʻitlash',
      activityTimestamp: DateTime.now().subtract(const Duration(days: 2)),
      quantity: '50',
      unit: 'kg',
      notes: 'Ammiakli selitra berildi',
      syncVersion: 1,
    ),
  ];

  final List<CropDiseaseDiagnosisModel> _diagnoses = [
    CropDiseaseDiagnosisModel(
      id: 'diag-demo-001',
      userId: 'user-001',
      farmId: 'farm-001',
      fieldId: 'fld-001',
      cropType: 'Pomidor',
      status: 'COMPLETED',
      conditionName: 'Fitoftoroz (Late Blight)',
      conditionCode: 'TOMATO_LATE_BLIGHT',
      confidenceScore: 0.9250,
      isHealthy: false,
      severity: 'HIGH',
      agronomicAdvice: 'Tomchilatib sugʻorishga oʻting, barglarni namlantirishdan saqlaning.',
      culturalControls: 'Zararlangan barg va poyalarni zudlik bilan kesib olib, maydondan tashqarida yoʻqoting.',
      recommendedChecks: 'Bargning orqa tomonida oq mogʻor tolalari bor-yoʻqligini tekshiring.',
      modelName: 'Hosil-CropVision-Sandbox',
      modelVersion: '1.0.0-dev',
      isSimulated: true,
      disclaimer: 'Ushbu tashxis sunʼiy intellekt dastlabki tavsiyasi hisoblanadi. Agronom bilan maslahatlashing.',
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
    ),
  ];

  @override
  Future<List<FarmModel>> getFarms() async => List.unmodifiable(_farms);

  @override
  Future<List<FieldModel>> getFields(String farmId) async =>
      _fields.where((f) => f.farmId == farmId).toList();

  @override
  Future<void> addField(FieldModel field) async {
    _fields.add(field);
  }

  @override
  Future<List<CropCycleModel>> getCropCycles(String farmId) async =>
      List.unmodifiable(_cropCycles);

  @override
  Future<void> addCropCycle(CropCycleModel cropCycle) async {
    _cropCycles.add(cropCycle);
  }

  @override
  Future<List<FarmActivityModel>> getActivities(String farmId) async =>
      List.unmodifiable(_activities);

  @override
  Future<void> recordActivity(FarmActivityModel activity) async {
    _activities.insert(0, activity);
  }

  @override
  Future<List<CropDiseaseDiagnosisModel>> getDiagnoses(String farmId) async =>
      _diagnoses.where((d) => d.farmId == null || d.farmId == farmId).toList();

  @override
  Future<void> saveDiagnosis(CropDiseaseDiagnosisModel diagnosis) async {
    _diagnoses.removeWhere((d) => d.id == diagnosis.id);
    _diagnoses.insert(0, diagnosis);
  }

  @override
  Future<void> queueOfflineDiagnosis(CropDiseaseDiagnosisModel diagnosis) async {
    _diagnoses.removeWhere((d) => d.id == diagnosis.id);
    _diagnoses.insert(0, diagnosis);
  }

  @override
  Future<(SyncStatus status, int pendingCount)> getSyncStatus() async {
    return (SyncStatus.synced, 0);
  }
}
