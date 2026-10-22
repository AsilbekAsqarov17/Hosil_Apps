/// Domain model representing crop-disease diagnosis records in Hosil Farm.
/// Conforms to docs/01_prd.md AI-001..AI-007 and uz.hosil.platform.farm.web DTOs.
class CropDiseaseDiagnosisModel {
  final String id;
  final String userId;
  final String? farmId;
  final String? fieldId;
  final String? cropCycleId;
  final String cropType;
  final String? userNotes;
  final String? imageContentType;
  final int? imageFileSize;
  final int? imageWidth;
  final int? imageHeight;
  final String status;
  final String? conditionName;
  final String? conditionCode;
  final double? confidenceScore;
  final bool? isHealthy;
  final String? severity;
  final String? agronomicAdvice;
  final String? culturalControls;
  final String? recommendedChecks;
  final String? modelName;
  final String? modelVersion;
  final bool isSimulated;
  final String? disclaimer;
  final String? failureReason;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CropDiseaseDiagnosisModel({
    required this.id,
    required this.userId,
    this.farmId,
    this.fieldId,
    this.cropCycleId,
    required this.cropType,
    this.userNotes,
    this.imageContentType,
    this.imageFileSize,
    this.imageWidth,
    this.imageHeight,
    required this.status,
    this.conditionName,
    this.conditionCode,
    this.confidenceScore,
    this.isHealthy,
    this.severity,
    this.agronomicAdvice,
    this.culturalControls,
    this.recommendedChecks,
    this.modelName,
    this.modelVersion,
    this.isSimulated = false,
    this.disclaimer,
    this.failureReason,
    this.createdAt,
    this.updatedAt,
  });

  bool get isCompleted => status.toUpperCase() == 'COMPLETED';
  bool get isFailed => status.toUpperCase() == 'FAILED';
  bool get isUnsupported => status.toUpperCase() == 'UNSUPPORTED';
  bool get isProcessing => status.toUpperCase() == 'PROCESSING' || status.toUpperCase() == 'QUEUED';

  String? get confidencePercentage =>
      confidenceScore != null ? '${(confidenceScore! * 100).toStringAsFixed(1)}%' : null;

  factory CropDiseaseDiagnosisModel.fromJson(Map<String, dynamic> json) {
    return CropDiseaseDiagnosisModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      farmId: json['farmId']?.toString(),
      fieldId: json['fieldId']?.toString(),
      cropCycleId: json['cropCycleId']?.toString(),
      cropType: json['cropType'] as String? ?? '',
      userNotes: json['userNotes'] as String?,
      imageContentType: json['imageContentType'] as String?,
      imageFileSize: (json['imageFileSize'] as num?)?.toInt(),
      imageWidth: (json['imageWidth'] as num?)?.toInt(),
      imageHeight: (json['imageHeight'] as num?)?.toInt(),
      status: json['status'] as String? ?? 'QUEUED',
      conditionName: json['conditionName'] as String?,
      conditionCode: json['conditionCode'] as String?,
      confidenceScore: (json['confidenceScore'] as num?)?.toDouble(),
      isHealthy: json['isHealthy'] as bool?,
      severity: json['severity'] as String?,
      agronomicAdvice: json['agronomicAdvice'] as String?,
      culturalControls: json['culturalControls'] as String?,
      recommendedChecks: json['recommendedChecks'] as String?,
      modelName: json['modelName'] as String?,
      modelVersion: json['modelVersion'] as String?,
      isSimulated: json['isSimulated'] as bool? ?? false,
      disclaimer: json['disclaimer'] as String?,
      failureReason: json['failureReason'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'farmId': farmId,
      'fieldId': fieldId,
      'cropCycleId': cropCycleId,
      'cropType': cropType,
      'userNotes': userNotes,
      'imageContentType': imageContentType,
      'imageFileSize': imageFileSize,
      'imageWidth': imageWidth,
      'imageHeight': imageHeight,
      'status': status,
      'conditionName': conditionName,
      'conditionCode': conditionCode,
      'confidenceScore': confidenceScore,
      'isHealthy': isHealthy,
      'severity': severity,
      'agronomicAdvice': agronomicAdvice,
      'culturalControls': culturalControls,
      'recommendedChecks': recommendedChecks,
      'modelName': modelName,
      'modelVersion': modelVersion,
      'isSimulated': isSimulated,
      'disclaimer': disclaimer,
      'failureReason': failureReason,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
