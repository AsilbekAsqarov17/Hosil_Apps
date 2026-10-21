import 'package:hosil_shared_models/hosil_shared_models.dart';

/// Repository interface for freight shipments and carrier operations on Hosil Logistika.
/// Matches backend contracts under docs/05_api_contract.md §3.4 and OpenAPI openapi-v1.yaml.
abstract class LogisticsRepository {
  Future<List<ShipmentRequestModel>> getMyShipments();
  Future<List<ShipmentRequestModel>> getAvailableLoads({String? originRegion, String? destinationRegion});
  Future<ShipmentRequestModel> createShipment(ShipmentRequestModel request);
  Future<CarrierProfileModel> getCarrierProfile();
  Future<void> submitQuote({
    required String shipmentId,
    required double price,
    required String vehicleInfo,
  });
  Future<void> updateShipmentStatus(String shipmentId, String newStatus);
}

/// Baseline development implementation maintaining session-scoped shipment requests,
/// quotes, and verified carrier profile for physical device evaluation.
class InMemoryLogisticsRepository implements LogisticsRepository {
  final List<ShipmentRequestModel> _shipments = [
    ShipmentRequestModel(
      id: 'shp-001',
      requestNumber: 'SHP-2026-081',
      orderId: 'ord-mkt-401',
      cargoDescription: 'Pomidor hosili (120 dona yogʻoch yashikda)',
      cargoWeightKg: 3500.0,
      originRegion: 'Toshkent viloyati',
      originDistrict: 'Yangiyoʻl tumani',
      destinationRegion: 'Fargʻona viloyati',
      destinationDistrict: 'Qoʻqon shahri',
      pickupWindowStart: DateTime.now().add(const Duration(hours: 4)),
      pickupWindowEnd: DateTime.now().add(const Duration(hours: 12)),
      status: 'QUOTED',
      assignedCarrierUserId: null,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    ShipmentRequestModel(
      id: 'shp-002',
      requestNumber: 'SHP-2026-082',
      orderId: null,
      cargoDescription: 'Mineral oʻgʻit (Ammiakli selitra - 50 qop)',
      cargoWeightKg: 2500.0,
      originRegion: 'Toshkent viloyati',
      originDistrict: 'Chirchiq shahri',
      destinationRegion: 'Samarqand viloyati',
      destinationDistrict: 'Jomboy tumani',
      pickupWindowStart: DateTime.now().add(const Duration(days: 1)),
      pickupWindowEnd: DateTime.now().add(const Duration(days: 1, hours: 8)),
      status: 'PICKUP_ARRANGED',
      assignedCarrierUserId: 'u-carrier-01',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  final CarrierProfileModel _carrierProfile = const CarrierProfileModel(
    id: 'c-profile-001',
    userId: 'u-carrier-01',
    companyName: 'Vodiy Express Logistika MCHJ',
    licenseNumber: 'LIC-UZ-2026-8819',
    verificationStatus: 'VERIFIED',
  );

  @override
  Future<List<ShipmentRequestModel>> getMyShipments() async =>
      List.unmodifiable(_shipments);

  @override
  Future<List<ShipmentRequestModel>> getAvailableLoads({
    String? originRegion,
    String? destinationRegion,
  }) async {
    return _shipments.where((s) {
      if (originRegion != null && originRegion != 'Barchasi' && s.originRegion != originRegion) {
        return false;
      }
      if (destinationRegion != null && destinationRegion != 'Barchasi' && s.destinationRegion != destinationRegion) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<ShipmentRequestModel> createShipment(ShipmentRequestModel request) async {
    _shipments.insert(0, request);
    return request;
  }

  @override
  Future<CarrierProfileModel> getCarrierProfile() async => _carrierProfile;

  @override
  Future<void> submitQuote({
    required String shipmentId,
    required double price,
    required String vehicleInfo,
  }) async {
    // Simulates carrier quote submission
  }

  @override
  Future<void> updateShipmentStatus(String shipmentId, String newStatus) async {
    final idx = _shipments.indexWhere((s) => s.id == shipmentId);
    if (idx != -1) {
      final existing = _shipments[idx];
      _shipments[idx] = ShipmentRequestModel(
        id: existing.id,
        requestNumber: existing.requestNumber,
        orderId: existing.orderId,
        harvestBatchId: existing.harvestBatchId,
        cargoDescription: existing.cargoDescription,
        cargoWeightKg: existing.cargoWeightKg,
        originRegion: existing.originRegion,
        originDistrict: existing.originDistrict,
        destinationRegion: existing.destinationRegion,
        destinationDistrict: existing.destinationDistrict,
        pickupWindowStart: existing.pickupWindowStart,
        pickupWindowEnd: existing.pickupWindowEnd,
        status: newStatus,
        assignedCarrierUserId: existing.assignedCarrierUserId,
        createdAt: existing.createdAt,
      );
    }
  }
}
