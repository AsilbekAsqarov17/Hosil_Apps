/// Domain models for agricultural equipment and leasing in Hosil Logistika.
/// Conforms to docs/04_domain_model.md §4.5 (Table 31), PRD LEASE-001 - LEASE-005, and DEC-013.

class EquipmentListingModel {
  final String id;
  final String ownerUserId;
  final String category;
  final String title;
  final String modelName;
  final String manufacturer;
  final int? yearOfManufacture;
  final String condition;
  final String? description;
  final String? specifications;
  final String region;
  final String district;
  final String? imageUrls;
  final double? dailyRate;
  final double monthlyRate;
  final double marketValue;
  final String currency;
  final double minDownPaymentPercent;
  final int minTermMonths;
  final int maxTermMonths;
  final String availabilityStatus;
  final String publicationStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const EquipmentListingModel({
    required this.id,
    required this.ownerUserId,
    required this.category,
    required this.title,
    required this.modelName,
    required this.manufacturer,
    this.yearOfManufacture,
    required this.condition,
    this.description,
    this.specifications,
    required this.region,
    required this.district,
    this.imageUrls,
    this.dailyRate,
    required this.monthlyRate,
    required this.marketValue,
    this.currency = 'UZS',
    this.minDownPaymentPercent = 20.0,
    this.minTermMonths = 12,
    this.maxTermMonths = 36,
    this.availabilityStatus = 'AVAILABLE',
    this.publicationStatus = 'PUBLISHED',
    this.createdAt,
    this.updatedAt,
  });

  bool get isAvailable => availabilityStatus == 'AVAILABLE';
  bool get isReserved => availabilityStatus == 'RESERVED';
  bool get isLeased => availabilityStatus == 'LEASED';

  String get formattedMarketValue {
    final millions = marketValue / 1000000;
    return '${millions.toStringAsFixed(1)} mln $currency';
  }

  String get formattedMonthlyRate {
    final millions = monthlyRate / 1000000;
    return '${millions.toStringAsFixed(2)} mln $currency/oy';
  }

  factory EquipmentListingModel.fromJson(Map<String, dynamic> json) {
    return EquipmentListingModel(
      id: json['id'] as String,
      ownerUserId: json['ownerUserId'] as String,
      category: json['category'] as String? ?? 'OTHER',
      title: json['title'] as String? ?? '',
      modelName: json['modelName'] as String? ?? '',
      manufacturer: json['manufacturer'] as String? ?? '',
      yearOfManufacture: json['yearOfManufacture'] as int?,
      condition: json['condition'] as String? ?? 'GOOD',
      description: json['description'] as String?,
      specifications: json['specifications'] as String?,
      region: json['region'] as String? ?? '',
      district: json['district'] as String? ?? '',
      imageUrls: json['imageUrls'] as String?,
      dailyRate: (json['dailyRate'] as num?)?.toDouble(),
      monthlyRate: (json['monthlyRate'] as num?)?.toDouble() ?? 0.0,
      marketValue: (json['marketValue'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'UZS',
      minDownPaymentPercent: (json['minDownPaymentPercent'] as num?)?.toDouble() ?? 20.0,
      minTermMonths: json['minTermMonths'] as int? ?? 12,
      maxTermMonths: json['maxTermMonths'] as int? ?? 36,
      availabilityStatus: json['availabilityStatus'] as String? ?? 'AVAILABLE',
      publicationStatus: json['publicationStatus'] as String? ?? 'PUBLISHED',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ownerUserId': ownerUserId,
    'category': category,
    'title': title,
    'modelName': modelName,
    'manufacturer': manufacturer,
    'yearOfManufacture': yearOfManufacture,
    'condition': condition,
    'description': description,
    'specifications': specifications,
    'region': region,
    'district': district,
    'imageUrls': imageUrls,
    'dailyRate': dailyRate,
    'monthlyRate': monthlyRate,
    'marketValue': marketValue,
    'currency': currency,
    'minDownPaymentPercent': minDownPaymentPercent,
    'minTermMonths': minTermMonths,
    'maxTermMonths': maxTermMonths,
    'availabilityStatus': availabilityStatus,
    'publicationStatus': publicationStatus,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };
}

class LeasingApplicationModel {
  final String id;
  final String applicationNumber;
  final String applicantUserId;
  final String equipmentId;
  final String? farmId;
  final String applicantBusinessType;
  final String applicantName;
  final String applicantPhone;
  final int desiredTermMonths;
  final double proposedDownPayment;
  final double estimatedEquipmentCost;
  final String currency;
  final String? intendedUseNotes;
  final String status;
  final String? partnerBankCode;
  final String? partnerApplicationRef;
  final double? approvedPrincipal;
  final int? approvedTermMonths;
  final double? approvedDownPayment;
  final double? approvedMonthlyInstallment;
  final String? rejectionReason;
  final String? reviewNotes;
  final bool isSimulated;
  final String? disclaimer;
  final String? idempotencyKey;
  final DateTime? submittedAt;
  final DateTime? reviewedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const LeasingApplicationModel({
    required this.id,
    required this.applicationNumber,
    required this.applicantUserId,
    required this.equipmentId,
    this.farmId,
    required this.applicantBusinessType,
    required this.applicantName,
    required this.applicantPhone,
    required this.desiredTermMonths,
    required this.proposedDownPayment,
    required this.estimatedEquipmentCost,
    this.currency = 'UZS',
    this.intendedUseNotes,
    required this.status,
    this.partnerBankCode,
    this.partnerApplicationRef,
    this.approvedPrincipal,
    this.approvedTermMonths,
    this.approvedDownPayment,
    this.approvedMonthlyInstallment,
    this.rejectionReason,
    this.reviewNotes,
    this.isSimulated = true,
    this.disclaimer,
    this.idempotencyKey,
    this.submittedAt,
    this.reviewedAt,
    this.createdAt,
    this.updatedAt,
  });

  bool get isDraft => status == 'DRAFT';
  bool get isSubmitted => status == 'SUBMITTED';
  bool get isUnderReview => status == 'UNDER_REVIEW';
  bool get isApproved => status == 'APPROVED';
  bool get isContractPending => status == 'CONTRACT_PENDING';
  bool get isContractSigned => status == 'CONTRACT_SIGNED';
  bool get isRejected => status == 'REJECTED';
  bool get isWithdrawn => status == 'WITHDRAWN';

  String get statusDisplayUz {
    switch (status) {
      case 'DRAFT': return 'Qoralama';
      case 'SUBMITTED': return 'Yuborilgan';
      case 'UNDER_REVIEW': return 'Koʻrib chiqilmoqda';
      case 'ADDITIONAL_INFO_REQUESTED': return 'Qoʻshimcha maʼlumot kutilmoqda';
      case 'APPROVED': return 'Maʼqullandi';
      case 'CONTRACT_PENDING': return 'Shartnoma kutilmoqda';
      case 'CONTRACT_SIGNED': return 'Shartnoma imzolandi';
      case 'REJECTED': return 'Rad etildi';
      case 'WITHDRAWN': return 'Qaytarib olindi';
      default: return status;
    }
  }

  factory LeasingApplicationModel.fromJson(Map<String, dynamic> json) {
    return LeasingApplicationModel(
      id: json['id'] as String,
      applicationNumber: json['applicationNumber'] as String? ?? '',
      applicantUserId: json['applicantUserId'] as String,
      equipmentId: json['equipmentId'] as String,
      farmId: json['farmId'] as String?,
      applicantBusinessType: json['applicantBusinessType'] as String? ?? 'FERMER',
      applicantName: json['applicantName'] as String? ?? '',
      applicantPhone: json['applicantPhone'] as String? ?? '',
      desiredTermMonths: json['desiredTermMonths'] as int? ?? 12,
      proposedDownPayment: (json['proposedDownPayment'] as num?)?.toDouble() ?? 0.0,
      estimatedEquipmentCost: (json['estimatedEquipmentCost'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'UZS',
      intendedUseNotes: json['intendedUseNotes'] as String?,
      status: json['status'] as String? ?? 'DRAFT',
      partnerBankCode: json['partnerBankCode'] as String?,
      partnerApplicationRef: json['partnerApplicationRef'] as String?,
      approvedPrincipal: (json['approvedPrincipal'] as num?)?.toDouble(),
      approvedTermMonths: json['approvedTermMonths'] as int?,
      approvedDownPayment: (json['approvedDownPayment'] as num?)?.toDouble(),
      approvedMonthlyInstallment: (json['approvedMonthlyInstallment'] as num?)?.toDouble(),
      rejectionReason: json['rejectionReason'] as String?,
      reviewNotes: json['reviewNotes'] as String?,
      isSimulated: json['isSimulated'] as bool? ?? true,
      disclaimer: json['disclaimer'] as String?,
      idempotencyKey: json['idempotencyKey'] as String?,
      submittedAt: json['submittedAt'] != null ? DateTime.tryParse(json['submittedAt'] as String) : null,
      reviewedAt: json['reviewedAt'] != null ? DateTime.tryParse(json['reviewedAt'] as String) : null,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'applicationNumber': applicationNumber,
    'applicantUserId': applicantUserId,
    'equipmentId': equipmentId,
    'farmId': farmId,
    'applicantBusinessType': applicantBusinessType,
    'applicantName': applicantName,
    'applicantPhone': applicantPhone,
    'desiredTermMonths': desiredTermMonths,
    'proposedDownPayment': proposedDownPayment,
    'estimatedEquipmentCost': estimatedEquipmentCost,
    'currency': currency,
    'intendedUseNotes': intendedUseNotes,
    'status': status,
    'partnerBankCode': partnerBankCode,
    'partnerApplicationRef': partnerApplicationRef,
    'approvedPrincipal': approvedPrincipal,
    'approvedTermMonths': approvedTermMonths,
    'approvedDownPayment': approvedDownPayment,
    'approvedMonthlyInstallment': approvedMonthlyInstallment,
    'rejectionReason': rejectionReason,
    'reviewNotes': reviewNotes,
    'isSimulated': isSimulated,
    'disclaimer': disclaimer,
    'idempotencyKey': idempotencyKey,
    'submittedAt': submittedAt?.toIso8601String(),
    'reviewedAt': reviewedAt?.toIso8601String(),
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };
}

class LeasingContractModel {
  final String id;
  final String contractNumber;
  final String applicationId;
  final String equipmentId;
  final String lesseeUserId;
  final String lessorUserId;
  final String partnerBankCode;
  final double approvedPrincipal;
  final double approvedDownPayment;
  final double annualInterestRate;
  final int termMonths;
  final double monthlyInstallment;
  final double totalRepayment;
  final String currency;
  final String startDate;
  final String endDate;
  final String status;
  final DateTime? signedAt;
  final bool isSimulated;
  final String? disclaimer;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const LeasingContractModel({
    required this.id,
    required this.contractNumber,
    required this.applicationId,
    required this.equipmentId,
    required this.lesseeUserId,
    required this.lessorUserId,
    required this.partnerBankCode,
    required this.approvedPrincipal,
    required this.approvedDownPayment,
    required this.annualInterestRate,
    required this.termMonths,
    required this.monthlyInstallment,
    required this.totalRepayment,
    this.currency = 'UZS',
    required this.startDate,
    required this.endDate,
    required this.status,
    this.signedAt,
    this.isSimulated = true,
    this.disclaimer,
    this.createdAt,
    this.updatedAt,
  });

  bool get isPendingSignature => status == 'PENDING_SIGNATURE';
  bool get isActive => status == 'ACTIVE';

  String get statusDisplayUz {
    switch (status) {
      case 'PENDING_SIGNATURE': return 'Imzo kutilmoqda';
      case 'ACTIVE': return 'Amalda';
      case 'COMPLETED': return 'Yakunlangan';
      case 'TERMINATED': return 'Bekor qilingan';
      default: return status;
    }
  }

  factory LeasingContractModel.fromJson(Map<String, dynamic> json) {
    return LeasingContractModel(
      id: json['id'] as String,
      contractNumber: json['contractNumber'] as String? ?? '',
      applicationId: json['applicationId'] as String,
      equipmentId: json['equipmentId'] as String,
      lesseeUserId: json['lesseeUserId'] as String,
      lessorUserId: json['lessorUserId'] as String,
      partnerBankCode: json['partnerBankCode'] as String? ?? '',
      approvedPrincipal: (json['approvedPrincipal'] as num?)?.toDouble() ?? 0.0,
      approvedDownPayment: (json['approvedDownPayment'] as num?)?.toDouble() ?? 0.0,
      annualInterestRate: (json['annualInterestRate'] as num?)?.toDouble() ?? 0.18,
      termMonths: json['termMonths'] as int? ?? 12,
      monthlyInstallment: (json['monthlyInstallment'] as num?)?.toDouble() ?? 0.0,
      totalRepayment: (json['totalRepayment'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'UZS',
      startDate: json['startDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      status: json['status'] as String? ?? 'PENDING_SIGNATURE',
      signedAt: json['signedAt'] != null ? DateTime.tryParse(json['signedAt'] as String) : null,
      isSimulated: json['isSimulated'] as bool? ?? true,
      disclaimer: json['disclaimer'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'contractNumber': contractNumber,
    'applicationId': applicationId,
    'equipmentId': equipmentId,
    'lesseeUserId': lesseeUserId,
    'lessorUserId': lessorUserId,
    'partnerBankCode': partnerBankCode,
    'approvedPrincipal': approvedPrincipal,
    'approvedDownPayment': approvedDownPayment,
    'annualInterestRate': annualInterestRate,
    'termMonths': termMonths,
    'monthlyInstallment': monthlyInstallment,
    'totalRepayment': totalRepayment,
    'currency': currency,
    'startDate': startDate,
    'endDate': endDate,
    'status': status,
    'signedAt': signedAt?.toIso8601String(),
    'isSimulated': isSimulated,
    'disclaimer': disclaimer,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };
}

class RepaymentScheduleItemModel {
  final String id;
  final String contractId;
  final int installmentNumber;
  final String dueDate;
  final double principalAmount;
  final double interestAmount;
  final double totalInstallment;
  final String currency;
  final String status;
  final DateTime? paidAt;
  final String? paymentReference;

  const RepaymentScheduleItemModel({
    required this.id,
    required this.contractId,
    required this.installmentNumber,
    required this.dueDate,
    required this.principalAmount,
    required this.interestAmount,
    required this.totalInstallment,
    this.currency = 'UZS',
    required this.status,
    this.paidAt,
    this.paymentReference,
  });

  bool get isPaid => status == 'PAID';
  bool get isPending => status == 'PENDING';
  bool get isOverdue => status == 'OVERDUE';

  factory RepaymentScheduleItemModel.fromJson(Map<String, dynamic> json) {
    return RepaymentScheduleItemModel(
      id: json['id'] as String,
      contractId: json['contractId'] as String,
      installmentNumber: json['installmentNumber'] as int? ?? 1,
      dueDate: json['dueDate'] as String? ?? '',
      principalAmount: (json['principalAmount'] as num?)?.toDouble() ?? 0.0,
      interestAmount: (json['interestAmount'] as num?)?.toDouble() ?? 0.0,
      totalInstallment: (json['totalInstallment'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'UZS',
      status: json['status'] as String? ?? 'PENDING',
      paidAt: json['paidAt'] != null ? DateTime.tryParse(json['paidAt'] as String) : null,
      paymentReference: json['paymentReference'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'contractId': contractId,
    'installmentNumber': installmentNumber,
    'dueDate': dueDate,
    'principalAmount': principalAmount,
    'interestAmount': interestAmount,
    'totalInstallment': totalInstallment,
    'currency': currency,
    'status': status,
    'paidAt': paidAt?.toIso8601String(),
    'paymentReference': paymentReference,
  };
}
