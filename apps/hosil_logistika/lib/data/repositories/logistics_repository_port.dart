/// Repository interface for freight shipments and carrier quotes on Hosil Logistika.
/// Matches backend endpoints under /api/v1/logistics/.
abstract class LogisticsRepositoryPort {
  /// Fetches shipment requests created by the current user.
  Future<List<Map<String, dynamic>>> getMyShipmentRequests();

  /// Fetches available freight loads for verified carriers.
  Future<List<Map<String, dynamic>>> getAvailableLoads({String? originRegion, String? destinationRegion});

  /// Submits a carrier quote for a shipment request.
  Future<void> submitQuote({
    required String shipmentId,
    required double price,
    required String currency,
  });
}

/// Baseline development implementation returning zero-state until live logistics module is wired.
class BaselineLogisticsRepository implements LogisticsRepositoryPort {
  @override
  Future<List<Map<String, dynamic>>> getMyShipmentRequests() async => const [];

  @override
  Future<List<Map<String, dynamic>>> getAvailableLoads({String? originRegion, String? destinationRegion}) async => const [];

  @override
  Future<void> submitQuote({
    required String shipmentId,
    required double price,
    required String currency,
  }) async {}
}
