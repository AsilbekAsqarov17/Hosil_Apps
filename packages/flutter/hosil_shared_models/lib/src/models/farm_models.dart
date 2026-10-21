/// Client-side models for Farm Management.
/// Matches uz.hosil.platform.farm.web DTOs.
class FarmModel {
  final String id;
  final String? ownerUserId;
  final String name;
  final String? region;
  final String? district;
  final String? totalAreaHa;
  final String? legalType;
  final DateTime? createdAt;

  const FarmModel({
    required this.id,
    this.ownerUserId,
    required this.name,
    this.region,
    this.district,
    this.totalAreaHa,
    this.legalType,
    this.createdAt,
  });

  factory FarmModel.fromJson(Map<String, dynamic> json) {
    return FarmModel(
      id: json['id']?.toString() ?? '',
      ownerUserId: json['ownerUserId']?.toString(),
      name: json['name'] as String? ?? '',
      region: json['region'] as String?,
      district: json['district'] as String?,
      totalAreaHa: json['totalAreaHa']?.toString(),
      legalType: json['legalType'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerUserId': ownerUserId,
      'name': name,
      'region': region,
      'district': district,
      'totalAreaHa': totalAreaHa,
      'legalType': legalType,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}

class FieldModel {
  final String id;
  final String farmId;
  final String name;
  final String? area;
  final String areaUnit;
  final String? boundaryGeojson;
  final String? notes;

  const FieldModel({
    required this.id,
    required this.farmId,
    required this.name,
    this.area,
    this.areaUnit = 'HA',
    this.boundaryGeojson,
    this.notes,
  });

  factory FieldModel.fromJson(Map<String, dynamic> json) {
    return FieldModel(
      id: json['id']?.toString() ?? '',
      farmId: json['farmId']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      area: json['area']?.toString(),
      areaUnit: json['areaUnit'] as String? ?? 'HA',
      boundaryGeojson: json['boundaryGeojson'] as String?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmId': farmId,
      'name': name,
      'area': area,
      'areaUnit': areaUnit,
      'boundaryGeojson': boundaryGeojson,
      'notes': notes,
    };
  }
}

class CropCycleModel {
  final String id;
  final String fieldId;
  final String cropType;
  final String? variety;
  final DateTime? plantingDate;
  final DateTime? expectedHarvestDate;
  final DateTime? actualHarvestDate;
  final String status;

  const CropCycleModel({
    required this.id,
    required this.fieldId,
    required this.cropType,
    this.variety,
    this.plantingDate,
    this.expectedHarvestDate,
    this.actualHarvestDate,
    this.status = 'ACTIVE',
  });

  factory CropCycleModel.fromJson(Map<String, dynamic> json) {
    return CropCycleModel(
      id: json['id']?.toString() ?? '',
      fieldId: json['fieldId']?.toString() ?? '',
      cropType: json['cropType'] as String? ?? '',
      variety: json['variety'] as String?,
      plantingDate: json['plantingDate'] != null ? DateTime.tryParse(json['plantingDate'].toString()) : null,
      expectedHarvestDate: json['expectedHarvestDate'] != null ? DateTime.tryParse(json['expectedHarvestDate'].toString()) : null,
      actualHarvestDate: json['actualHarvestDate'] != null ? DateTime.tryParse(json['actualHarvestDate'].toString()) : null,
      status: json['status'] as String? ?? 'ACTIVE',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fieldId': fieldId,
      'cropType': cropType,
      'variety': variety,
      'plantingDate': plantingDate?.toIso8601String(),
      'expectedHarvestDate': expectedHarvestDate?.toIso8601String(),
      'actualHarvestDate': actualHarvestDate?.toIso8601String(),
      'status': status,
    };
  }
}

class FarmActivityModel {
  final String id;
  final String cropCycleId;
  final String fieldId;
  final String activityType;
  final DateTime activityTimestamp;
  final String? quantity;
  final String? unit;
  final String? notes;
  final int? syncVersion;

  const FarmActivityModel({
    required this.id,
    required this.cropCycleId,
    required this.fieldId,
    required this.activityType,
    required this.activityTimestamp,
    this.quantity,
    this.unit,
    this.notes,
    this.syncVersion,
  });

  factory FarmActivityModel.fromJson(Map<String, dynamic> json) {
    return FarmActivityModel(
      id: json['id']?.toString() ?? '',
      cropCycleId: json['cropCycleId']?.toString() ?? '',
      fieldId: json['fieldId']?.toString() ?? '',
      activityType: json['activityType'] as String? ?? 'OTHER',
      activityTimestamp: json['activityTimestamp'] != null
          ? DateTime.tryParse(json['activityTimestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
      quantity: json['quantity']?.toString(),
      unit: json['unit'] as String?,
      notes: json['notes'] as String?,
      syncVersion: (json['syncVersion'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cropCycleId': cropCycleId,
      'fieldId': fieldId,
      'activityType': activityType,
      'activityTimestamp': activityTimestamp.toIso8601String(),
      'quantity': quantity,
      'unit': unit,
      'notes': notes,
      'syncVersion': syncVersion,
    };
  }
}
