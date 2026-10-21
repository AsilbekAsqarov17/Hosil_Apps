/// Client-side models for Hosil Logistika freight and carriers.
/// Matches uz.hosil.platform.logistics.web DTOs.
class ShipmentRequestModel {
  final String id;
  final String requestNumber;
  final String? orderId;
  final String? harvestBatchId;
  final String cargoDescription;
  final double cargoWeightKg;
  final String originRegion;
  final String originDistrict;
  final String destinationRegion;
  final String destinationDistrict;
  final DateTime? pickupWindowStart;
  final DateTime? pickupWindowEnd;
  final String status;
  final String? assignedCarrierUserId;
  final DateTime? createdAt;

  const ShipmentRequestModel({
    required this.id,
    required this.requestNumber,
    this.orderId,
    this.harvestBatchId,
    required this.cargoDescription,
    required this.cargoWeightKg,
    required this.originRegion,
    required this.originDistrict,
    required this.destinationRegion,
    required this.destinationDistrict,
    this.pickupWindowStart,
    this.pickupWindowEnd,
    required this.status,
    this.assignedCarrierUserId,
    this.createdAt,
  });

  factory ShipmentRequestModel.fromJson(Map<String, dynamic> json) {
    return ShipmentRequestModel(
      id: json['id']?.toString() ?? '',
      requestNumber: json['requestNumber'] as String? ?? '',
      orderId: json['orderId']?.toString(),
      harvestBatchId: json['harvestBatchId']?.toString(),
      cargoDescription: json['cargoDescription'] as String? ?? '',
      cargoWeightKg: (json['cargoWeightKg'] as num?)?.toDouble() ?? 0.0,
      originRegion: json['originRegion'] as String? ?? '',
      originDistrict: json['originDistrict'] as String? ?? '',
      destinationRegion: json['destinationRegion'] as String? ?? '',
      destinationDistrict: json['destinationDistrict'] as String? ?? '',
      pickupWindowStart: json['pickupWindowStart'] != null ? DateTime.tryParse(json['pickupWindowStart'].toString()) : null,
      pickupWindowEnd: json['pickupWindowEnd'] != null ? DateTime.tryParse(json['pickupWindowEnd'].toString()) : null,
      status: json['status'] as String? ?? 'REQUESTED',
      assignedCarrierUserId: json['assignedCarrierUserId']?.toString(),
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requestNumber': requestNumber,
      'orderId': orderId,
      'harvestBatchId': harvestBatchId,
      'cargoDescription': cargoDescription,
      'cargoWeightKg': cargoWeightKg,
      'originRegion': originRegion,
      'originDistrict': originDistrict,
      'destinationRegion': destinationRegion,
      'destinationDistrict': destinationDistrict,
      'pickupWindowStart': pickupWindowStart?.toIso8601String(),
      'pickupWindowEnd': pickupWindowEnd?.toIso8601String(),
      'status': status,
      'assignedCarrierUserId': assignedCarrierUserId,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}

class CarrierProfileModel {
  final String id;
  final String userId;
  final String? companyName;
  final String? licenseNumber;
  final String verificationStatus;
  final DateTime? verifiedAt;

  const CarrierProfileModel({
    required this.id,
    required this.userId,
    this.companyName,
    this.licenseNumber,
    required this.verificationStatus,
    this.verifiedAt,
  });

  factory CarrierProfileModel.fromJson(Map<String, dynamic> json) {
    return CarrierProfileModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      companyName: json['companyName'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
      verificationStatus: json['verificationStatus'] as String? ?? 'PENDING',
      verifiedAt: json['verifiedAt'] != null ? DateTime.tryParse(json['verifiedAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'companyName': companyName,
      'licenseNumber': licenseNumber,
      'verificationStatus': verificationStatus,
      'verifiedAt': verifiedAt?.toIso8601String(),
    };
  }
}
