import 'package:hosil_api_client/hosil_api_client.dart';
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

  // Equipment & Leasing Operations (Milestone 9)
  Future<List<EquipmentListingModel>> getEquipmentListings({String? category, String? region});
  Future<EquipmentListingModel?> getEquipmentListing(String id);
  Future<List<LeasingApplicationModel>> getMyLeasingApplications();
  Future<LeasingApplicationModel> submitLeasingApplication(LeasingApplicationModel application);
  Future<LeasingApplicationModel> saveDraftLeasingApplication(LeasingApplicationModel application);
  Future<LeasingApplicationModel> withdrawLeasingApplication(String applicationId, {String? reason});
  Future<LeasingContractModel?> getContractForApplication(String applicationId);
  Future<LeasingContractModel> signContract(String contractId);
  Future<List<RepaymentScheduleItemModel>> getRepaymentSchedule(String contractId);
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

  // =========================================================================
  // Equipment & Leasing In-Memory State
  // =========================================================================

  final List<EquipmentListingModel> _equipment = [
    const EquipmentListingModel(
      id: 'eq-001',
      ownerUserId: 'u-supp-01',
      category: 'TRACTOR',
      title: 'Belarus 82.1 (MTZ)',
      modelName: 'Belarus 82.1',
      manufacturer: 'Minsk Tractor Works',
      yearOfManufacture: 2024,
      condition: 'NEW',
      description: 'Universal 81 ot kuchiga ega gʻildirakli traktor. Barcha turdagi qishloq xoʻjaligi ishlariga moslashtirilgan.',
      specifications: 'Quvvati: 81 ot kuchi | Dvigatel: D-243 dizel | Tortish quvvati: 1.4 | Gʻildiraklar: 4x4',
      region: 'Toshkent viloyati',
      district: 'Chirchiq shahri',
      imageUrls: 'https://cdn.hosil.uz/equipment/belarus-82.jpg',
      dailyRate: 500000.0,
      monthlyRate: 12000000.0,
      marketValue: 240000000.0,
      currency: 'UZS',
      minDownPaymentPercent: 20.0,
      minTermMonths: 12,
      maxTermMonths: 36,
      availabilityStatus: 'AVAILABLE',
      publicationStatus: 'PUBLISHED',
    ),
    const EquipmentListingModel(
      id: 'eq-002',
      ownerUserId: 'u-supp-01',
      category: 'TRACTOR',
      title: 'Lovol 904 Kuchaytirilgan Traktor',
      modelName: 'Lovol TB904',
      manufacturer: 'Lovol Heavy Industry',
      yearOfManufacture: 2024,
      condition: 'NEW',
      description: 'Kuchaytirilgan zamonaviy agrotraktor, 90 ot kuchi. Konditsionerli qulay kabina.',
      specifications: 'Quvvati: 90 ot kuchi | Uzatmalar qutisi: 16F+8R Sinxronizator | Gʻildiraklar: 4x4',
      region: 'Samarqand viloyati',
      district: 'Pastdargʻom tumani',
      imageUrls: 'https://cdn.hosil.uz/equipment/lovol-904.jpg',
      dailyRate: 600000.0,
      monthlyRate: 14500000.0,
      marketValue: 285000000.0,
      currency: 'UZS',
      minDownPaymentPercent: 20.0,
      minTermMonths: 12,
      maxTermMonths: 36,
      availabilityStatus: 'AVAILABLE',
      publicationStatus: 'PUBLISHED',
    ),
    const EquipmentListingModel(
      id: 'eq-003',
      ownerUserId: 'u-supp-02',
      category: 'COMBINE_HARVESTER',
      title: 'Case IH Axial-Flow 4088 Gʻalla Kombayni',
      modelName: 'Axial-Flow 4088',
      manufacturer: 'Case IH',
      yearOfManufacture: 2025,
      condition: 'NEW',
      description: 'Yuqori unumdor rotorli gʻalla kombayni. Don isrofgarchiligini minimallashtiradi.',
      specifications: 'Quvvati: 210 ot kuchi | Bunkeri hajmi: 6000 litr | Jatka kengligi: 5.1 metr',
      region: 'Jizzax viloyati',
      district: 'Doʻstlik tumani',
      imageUrls: 'https://cdn.hosil.uz/equipment/case-4088.jpg',
      dailyRate: 2500000.0,
      monthlyRate: 45000000.0,
      marketValue: 1250000000.0,
      currency: 'UZS',
      minDownPaymentPercent: 25.0,
      minTermMonths: 12,
      maxTermMonths: 48,
      availabilityStatus: 'AVAILABLE',
      publicationStatus: 'PUBLISHED',
    ),
    const EquipmentListingModel(
      id: 'eq-004',
      ownerUserId: 'u-supp-03',
      category: 'REFRIGERATED_TRANSPORT',
      title: 'Isuzu NPR 75L Refrijerator (5t)',
      modelName: 'NPR 75L',
      manufacturer: 'SamAuto (Isuzu)',
      yearOfManufacture: 2024,
      condition: 'NEW',
      description: 'Harorat nazorati oʻrnatilgan termo-izolyatsiyalangan furgon (-20°C gacha). Meva-sabzavot tashish uchun ideal.',
      specifications: 'Yuk koʻtarish quvvati: 5000 kg | Furgon hajmi: 18 m³ | Termo-agregat: Carrier Xarios 350',
      region: 'Toshkent viloyati',
      district: 'Yangiyoʻl tumani',
      imageUrls: 'https://cdn.hosil.uz/equipment/isuzu-npr.jpg',
      dailyRate: 800000.0,
      monthlyRate: 16000000.0,
      marketValue: 320000000.0,
      currency: 'UZS',
      minDownPaymentPercent: 20.0,
      minTermMonths: 12,
      maxTermMonths: 36,
      availabilityStatus: 'AVAILABLE',
      publicationStatus: 'PUBLISHED',
    ),
  ];

  final List<LeasingApplicationModel> _applications = [];
  final List<LeasingContractModel> _contracts = [];
  final Map<String, List<RepaymentScheduleItemModel>> _schedules = {};

  @override
  Future<List<EquipmentListingModel>> getEquipmentListings({String? category, String? region}) async {
    return _equipment.where((e) {
      if (category != null && category.isNotEmpty && category != 'ALL' && e.category != category) {
        return false;
      }
      if (region != null && region.isNotEmpty && region != 'Barchasi' && e.region != region) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<EquipmentListingModel?> getEquipmentListing(String id) async {
    try {
      return _equipment.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<LeasingApplicationModel>> getMyLeasingApplications() async {
    return List.unmodifiable(_applications);
  }

  @override
  Future<LeasingApplicationModel> submitLeasingApplication(LeasingApplicationModel application) async {
    final isApproved = application.proposedDownPayment >= (application.estimatedEquipmentCost * 0.20);
    final approvedPrincipal = application.estimatedEquipmentCost - application.proposedDownPayment;
    final term = application.desiredTermMonths;
    final annualRate = 0.18;
    final totalInterest = approvedPrincipal * annualRate * (term / 12);
    final monthly = (approvedPrincipal + totalInterest) / term;

    final appNumber = 'LAP-2026-${1000 + _applications.length + 1}';
    final saved = LeasingApplicationModel(
      id: application.id.isNotEmpty ? application.id : 'app-${DateTime.now().millisecondsSinceEpoch}',
      applicationNumber: appNumber,
      applicantUserId: application.applicantUserId,
      equipmentId: application.equipmentId,
      farmId: application.farmId,
      applicantBusinessType: application.applicantBusinessType,
      applicantName: application.applicantName,
      applicantPhone: application.applicantPhone,
      desiredTermMonths: application.desiredTermMonths,
      proposedDownPayment: application.proposedDownPayment,
      estimatedEquipmentCost: application.estimatedEquipmentCost,
      currency: application.currency,
      intendedUseNotes: application.intendedUseNotes,
      status: isApproved ? 'APPROVED' : 'REJECTED',
      partnerBankCode: 'MOCK_AGROBANK_SANDBOX',
      partnerApplicationRef: 'SIM-AGRO-${DateTime.now().millisecondsSinceEpoch}',
      approvedPrincipal: isApproved ? approvedPrincipal : null,
      approvedTermMonths: isApproved ? term : null,
      approvedDownPayment: isApproved ? application.proposedDownPayment : null,
      approvedMonthlyInstallment: isApproved ? monthly : null,
      rejectionReason: isApproved ? null : 'Boshlangʻich toʻlov minimal 20% dan kam',
      reviewNotes: isApproved ? 'Avtomatlashtirilgan skorinq natijasida lizing arizasi maʼqullandi' : null,
      isSimulated: true,
      disclaimer: 'Ushbu lizing qarori sinov simulyatsiyasi hisoblanadi (DEC-013).',
      submittedAt: DateTime.now(),
      reviewedAt: DateTime.now(),
      createdAt: DateTime.now(),
    );

    _applications.insert(0, saved);

    if (isApproved) {
      // Auto-prepare draft contract
      final contractId = 'cnt-${saved.id}';
      final contractNumber = 'LCT-2026-${5000 + _contracts.length + 1}';
      final contract = LeasingContractModel(
        id: contractId,
        contractNumber: contractNumber,
        applicationId: saved.id,
        equipmentId: saved.equipmentId,
        lesseeUserId: saved.applicantUserId,
        lessorUserId: 'u-supp-01',
        partnerBankCode: 'MOCK_AGROBANK_SANDBOX',
        approvedPrincipal: approvedPrincipal,
        approvedDownPayment: application.proposedDownPayment,
        annualInterestRate: annualRate,
        termMonths: term,
        monthlyInstallment: monthly,
        totalRepayment: approvedPrincipal + totalInterest,
        currency: saved.currency,
        startDate: DateTime.now().toIso8601String().substring(0, 10),
        endDate: DateTime.now().add(Duration(days: term * 30)).toIso8601String().substring(0, 10),
        status: 'PENDING_SIGNATURE',
        isSimulated: true,
        disclaimer: 'Ushbu shartnoma sinov simulyatsiyasi hisoblanadi (DEC-013).',
        createdAt: DateTime.now(),
      );
      _contracts.add(contract);

      // Generate repayment schedule
      final schedList = <RepaymentScheduleItemModel>[];
      final monthlyPrincipal = approvedPrincipal / term;
      final monthlyInterest = totalInterest / term;
      for (int i = 1; i <= term; i++) {
        schedList.add(RepaymentScheduleItemModel(
          id: 'sch-${saved.id}-$i',
          contractId: contractId,
          installmentNumber: i,
          dueDate: DateTime.now().add(Duration(days: i * 30)).toIso8601String().substring(0, 10),
          principalAmount: monthlyPrincipal,
          interestAmount: monthlyInterest,
          totalInstallment: monthly,
          currency: saved.currency,
          status: 'PENDING',
        ));
      }
      _schedules[contractId] = schedList;
    }

    return saved;
  }

  @override
  Future<LeasingApplicationModel> saveDraftLeasingApplication(LeasingApplicationModel application) async {
    final appNumber = 'LAP-2026-DRAFT-${1000 + _applications.length + 1}';
    final saved = LeasingApplicationModel(
      id: application.id.isNotEmpty ? application.id : 'app-draft-${DateTime.now().millisecondsSinceEpoch}',
      applicationNumber: appNumber,
      applicantUserId: application.applicantUserId,
      equipmentId: application.equipmentId,
      farmId: application.farmId,
      applicantBusinessType: application.applicantBusinessType,
      applicantName: application.applicantName,
      applicantPhone: application.applicantPhone,
      desiredTermMonths: application.desiredTermMonths,
      proposedDownPayment: application.proposedDownPayment,
      estimatedEquipmentCost: application.estimatedEquipmentCost,
      currency: application.currency,
      intendedUseNotes: application.intendedUseNotes,
      status: 'DRAFT',
      isSimulated: true,
      createdAt: DateTime.now(),
    );
    _applications.insert(0, saved);
    return saved;
  }

  @override
  Future<LeasingApplicationModel> withdrawLeasingApplication(String applicationId, {String? reason}) async {
    final idx = _applications.indexWhere((a) => a.id == applicationId);
    if (idx != -1) {
      final existing = _applications[idx];
      final updated = LeasingApplicationModel(
        id: existing.id,
        applicationNumber: existing.applicationNumber,
        applicantUserId: existing.applicantUserId,
        equipmentId: existing.equipmentId,
        farmId: existing.farmId,
        applicantBusinessType: existing.applicantBusinessType,
        applicantName: existing.applicantName,
        applicantPhone: existing.applicantPhone,
        desiredTermMonths: existing.desiredTermMonths,
        proposedDownPayment: existing.proposedDownPayment,
        estimatedEquipmentCost: existing.estimatedEquipmentCost,
        currency: existing.currency,
        intendedUseNotes: existing.intendedUseNotes,
        status: 'WITHDRAWN',
        partnerBankCode: existing.partnerBankCode,
        partnerApplicationRef: existing.partnerApplicationRef,
        approvedPrincipal: existing.approvedPrincipal,
        approvedTermMonths: existing.approvedTermMonths,
        approvedDownPayment: existing.approvedDownPayment,
        approvedMonthlyInstallment: existing.approvedMonthlyInstallment,
        rejectionReason: reason ?? 'Ariza muallifi tomonidan bekor qilindi',
        reviewNotes: existing.reviewNotes,
        isSimulated: existing.isSimulated,
        disclaimer: existing.disclaimer,
        submittedAt: existing.submittedAt,
        reviewedAt: existing.reviewedAt,
        createdAt: existing.createdAt,
        updatedAt: DateTime.now(),
      );
      _applications[idx] = updated;
      return updated;
    }
    throw Exception('Ariza topilmadi');
  }

  @override
  Future<LeasingContractModel?> getContractForApplication(String applicationId) async {
    try {
      return _contracts.firstWhere((c) => c.applicationId == applicationId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<LeasingContractModel> signContract(String contractId) async {
    final idx = _contracts.indexWhere((c) => c.id == contractId);
    if (idx != -1) {
      final existing = _contracts[idx];
      final signed = LeasingContractModel(
        id: existing.id,
        contractNumber: existing.contractNumber,
        applicationId: existing.applicationId,
        equipmentId: existing.equipmentId,
        lesseeUserId: existing.lesseeUserId,
        lessorUserId: existing.lessorUserId,
        partnerBankCode: existing.partnerBankCode,
        approvedPrincipal: existing.approvedPrincipal,
        approvedDownPayment: existing.approvedDownPayment,
        annualInterestRate: existing.annualInterestRate,
        termMonths: existing.termMonths,
        monthlyInstallment: existing.monthlyInstallment,
        totalRepayment: existing.totalRepayment,
        currency: existing.currency,
        startDate: existing.startDate,
        endDate: existing.endDate,
        status: 'ACTIVE',
        signedAt: DateTime.now(),
        isSimulated: existing.isSimulated,
        disclaimer: existing.disclaimer,
        createdAt: existing.createdAt,
        updatedAt: DateTime.now(),
      );
      _contracts[idx] = signed;

      // Update corresponding application status to CONTRACT_SIGNED
      final appIdx = _applications.indexWhere((a) => a.id == existing.applicationId);
      if (appIdx != -1) {
        final existingApp = _applications[appIdx];
        _applications[appIdx] = LeasingApplicationModel(
          id: existingApp.id,
          applicationNumber: existingApp.applicationNumber,
          applicantUserId: existingApp.applicantUserId,
          equipmentId: existingApp.equipmentId,
          farmId: existingApp.farmId,
          applicantBusinessType: existingApp.applicantBusinessType,
          applicantName: existingApp.applicantName,
          applicantPhone: existingApp.applicantPhone,
          desiredTermMonths: existingApp.desiredTermMonths,
          proposedDownPayment: existingApp.proposedDownPayment,
          estimatedEquipmentCost: existingApp.estimatedEquipmentCost,
          currency: existingApp.currency,
          intendedUseNotes: existingApp.intendedUseNotes,
          status: 'CONTRACT_SIGNED',
          partnerBankCode: existingApp.partnerBankCode,
          partnerApplicationRef: existingApp.partnerApplicationRef,
          approvedPrincipal: existingApp.approvedPrincipal,
          approvedTermMonths: existingApp.approvedTermMonths,
          approvedDownPayment: existingApp.approvedDownPayment,
          approvedMonthlyInstallment: existingApp.approvedMonthlyInstallment,
          rejectionReason: existingApp.rejectionReason,
          reviewNotes: existingApp.reviewNotes,
          isSimulated: existingApp.isSimulated,
          disclaimer: existingApp.disclaimer,
          submittedAt: existingApp.submittedAt,
          reviewedAt: existingApp.reviewedAt,
          createdAt: existingApp.createdAt,
          updatedAt: DateTime.now(),
        );
      }

      return signed;
    }
    throw Exception('Shartnoma topilmadi');
  }

  @override
  Future<List<RepaymentScheduleItemModel>> getRepaymentSchedule(String contractId) async {
    return List.unmodifiable(_schedules[contractId] ?? []);
  }
}

/// Production implementation of [LogisticsRepository] backed by [HosilApiClient].
/// Connects to Spring Boot backend equipment and leasing REST endpoints.
/// Maintains an explicit in-memory fallback only for freight shipment and carrier operations
/// that have not yet been migrated to dedicated REST APIs.
/// NEVER silently falls back to mock data when equipment/leasing HTTP requests fail.
class HttpLogisticsRepository implements LogisticsRepository {
  final HosilApiClient _apiClient;
  final LogisticsRepository _fallback;

  HttpLogisticsRepository({
    HosilApiClient? apiClient,
    LogisticsRepository? fallback,
  })  : _apiClient = apiClient ?? HosilApiClient(),
        _fallback = fallback ?? InMemoryLogisticsRepository();

  // ---------------------------------------------------------------------------
  // Equipment & Leasing Operations (100% Server-Backed via HosilApiClient)
  // ---------------------------------------------------------------------------

  @override
  Future<List<EquipmentListingModel>> getEquipmentListings({
    String? category,
    String? region,
  }) async {
    final catParam = (category == null || category.isEmpty || category == 'ALL') ? null : category;
    final regParam = (region == null || region.isEmpty || region == 'Barchasi') ? null : region;
    return await _apiClient.listEquipment(
      category: catParam,
      region: regParam,
    );
  }

  @override
  Future<EquipmentListingModel?> getEquipmentListing(String id) async {
    try {
      return await _apiClient.getEquipment(id);
    } on HosilApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  @override
  Future<List<LeasingApplicationModel>> getMyLeasingApplications() async {
    if (!_apiClient.isAuthenticated) {
      return const [];
    }
    try {
      return await _apiClient.getMyLeasingApplications();
    } on HosilAuthException {
      return const [];
    }
  }

  @override
  Future<LeasingApplicationModel> submitLeasingApplication(LeasingApplicationModel application) async {
    return await _apiClient.submitLeasingApplication(
      equipmentId: application.equipmentId,
      applicantName: application.applicantName,
      applicantPhone: application.applicantPhone,
      desiredTermMonths: application.desiredTermMonths,
      proposedDownPayment: application.proposedDownPayment,
      farmId: application.farmId,
      applicantBusinessType: application.applicantBusinessType,
      intendedUseNotes: application.intendedUseNotes,
      idempotencyKey: application.idempotencyKey,
    );
  }

  @override
  Future<LeasingApplicationModel> saveDraftLeasingApplication(LeasingApplicationModel application) async {
    return await _apiClient.saveDraftLeasingApplication(
      equipmentId: application.equipmentId,
      applicantName: application.applicantName,
      applicantPhone: application.applicantPhone,
      desiredTermMonths: application.desiredTermMonths,
      proposedDownPayment: application.proposedDownPayment,
      farmId: application.farmId,
      applicantBusinessType: application.applicantBusinessType,
      intendedUseNotes: application.intendedUseNotes,
      idempotencyKey: application.idempotencyKey,
    );
  }

  @override
  Future<LeasingApplicationModel> withdrawLeasingApplication(String applicationId, {String? reason}) async {
    return await _apiClient.withdrawLeasingApplication(applicationId, reason: reason);
  }

  @override
  Future<LeasingContractModel?> getContractForApplication(String applicationId) async {
    try {
      return await _apiClient.getLeasingContractByApplication(applicationId);
    } on HosilApiException catch (e) {
      if (e.statusCode == 404) {
        // Contract not yet prepared for this application. Attempt auto-preparation if approved.
        try {
          return await _apiClient.prepareLeasingContract(applicationId);
        } catch (_) {
          return null;
        }
      }
      rethrow;
    }
  }

  @override
  Future<LeasingContractModel> signContract(String contractId) async {
    return await _apiClient.signLeasingContract(contractId);
  }

  @override
  Future<List<RepaymentScheduleItemModel>> getRepaymentSchedule(String contractId) async {
    return await _apiClient.getRepaymentSchedule(contractId);
  }

  // ---------------------------------------------------------------------------
  // Freight Shipments & Carrier Profile (Delegates to local/in-memory provider)
  // ---------------------------------------------------------------------------

  @override
  Future<List<ShipmentRequestModel>> getMyShipments() => _fallback.getMyShipments();

  @override
  Future<List<ShipmentRequestModel>> getAvailableLoads({String? originRegion, String? destinationRegion}) =>
      _fallback.getAvailableLoads(originRegion: originRegion, destinationRegion: destinationRegion);

  @override
  Future<ShipmentRequestModel> createShipment(ShipmentRequestModel request) => _fallback.createShipment(request);

  @override
  Future<CarrierProfileModel> getCarrierProfile() => _fallback.getCarrierProfile();

  @override
  Future<void> submitQuote({
    required String shipmentId,
    required double price,
    required String vehicleInfo,
  }) =>
      _fallback.submitQuote(shipmentId: shipmentId, price: price, vehicleInfo: vehicleInfo);

  @override
  Future<void> updateShipmentStatus(String shipmentId, String newStatus) =>
      _fallback.updateShipmentStatus(shipmentId, newStatus);
}
