/// Summary model for paginated catalog product discovery.
/// Matches uz.hosil.platform.marketplace.web.CatalogProductSummaryDto.
class CatalogProductSummary {
  final String id;
  final String categoryId;
  final String? categoryNameUz;
  final String? categoryNameRu;
  final String nameUz;
  final String? nameRu;
  final String? brandName;
  final String? activeSubstance;
  final String? defaultUnitCode;
  final int activeOffersCount;
  final double? minPrice;
  final double? maxPrice;
  final String? currency;

  const CatalogProductSummary({
    required this.id,
    required this.categoryId,
    this.categoryNameUz,
    this.categoryNameRu,
    required this.nameUz,
    this.nameRu,
    this.brandName,
    this.activeSubstance,
    this.defaultUnitCode,
    this.activeOffersCount = 0,
    this.minPrice,
    this.maxPrice,
    this.currency,
  });

  factory CatalogProductSummary.fromJson(Map<String, dynamic> json) {
    return CatalogProductSummary(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      categoryNameUz: json['categoryNameUz'] as String?,
      categoryNameRu: json['categoryNameRu'] as String?,
      nameUz: json['nameUz'] as String? ?? '',
      nameRu: json['nameRu'] as String?,
      brandName: json['brandName'] as String?,
      activeSubstance: json['activeSubstance'] as String?,
      defaultUnitCode: json['defaultUnitCode'] as String?,
      activeOffersCount: (json['activeOffersCount'] as num?)?.toInt() ?? 0,
      minPrice: (json['minPrice'] as num?)?.toDouble(),
      maxPrice: (json['maxPrice'] as num?)?.toDouble(),
      currency: json['currency'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categoryId': categoryId,
      'categoryNameUz': categoryNameUz,
      'categoryNameRu': categoryNameRu,
      'nameUz': nameUz,
      'nameRu': nameRu,
      'brandName': brandName,
      'activeSubstance': activeSubstance,
      'defaultUnitCode': defaultUnitCode,
      'activeOffersCount': activeOffersCount,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'currency': currency,
    };
  }

  String localizedName(String languageCode) {
    return (languageCode == 'ru' && nameRu != null && nameRu!.isNotEmpty) ? nameRu! : nameUz;
  }

  String formatPriceRange() {
    if (minPrice == null && maxPrice == null) {
      return 'Narx belgilanmagan';
    }
    final curr = currency ?? 'UZS';
    if (minPrice != null && maxPrice != null && (minPrice! - maxPrice!).abs() > 0.01) {
      return '${_formatNumber(minPrice!)} – ${_formatNumber(maxPrice!)} $curr';
    }
    final singlePrice = minPrice ?? maxPrice!;
    return '${_formatNumber(singlePrice)} $curr';
  }

  static String _formatNumber(double value) {
    final intPart = value.toInt();
    final str = intPart.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }
}

/// Detailed model for master catalog product details.
/// Matches uz.hosil.platform.marketplace.web.CatalogProductDetailDto.
class CatalogProductDetail {
  final String id;
  final String categoryId;
  final String? categoryCode;
  final String? categoryNameUz;
  final String? categoryNameRu;
  final String nameUz;
  final String? nameRu;
  final String? brandName;
  final String? activeSubstance;
  final String? defaultUnitCode;
  final String? description;
  final bool isActive;
  final int activeOffersCount;
  final double? minPrice;
  final double? maxPrice;
  final String? currency;
  final DateTime? createdAt;

  const CatalogProductDetail({
    required this.id,
    required this.categoryId,
    this.categoryCode,
    this.categoryNameUz,
    this.categoryNameRu,
    required this.nameUz,
    this.nameRu,
    this.brandName,
    this.activeSubstance,
    this.defaultUnitCode,
    this.description,
    this.isActive = true,
    this.activeOffersCount = 0,
    this.minPrice,
    this.maxPrice,
    this.currency,
    this.createdAt,
  });

  factory CatalogProductDetail.fromJson(Map<String, dynamic> json) {
    return CatalogProductDetail(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      categoryCode: json['categoryCode'] as String?,
      categoryNameUz: json['categoryNameUz'] as String?,
      categoryNameRu: json['categoryNameRu'] as String?,
      nameUz: json['nameUz'] as String? ?? '',
      nameRu: json['nameRu'] as String?,
      brandName: json['brandName'] as String?,
      activeSubstance: json['activeSubstance'] as String?,
      defaultUnitCode: json['defaultUnitCode'] as String?,
      description: json['description'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      activeOffersCount: (json['activeOffersCount'] as num?)?.toInt() ?? 0,
      minPrice: (json['minPrice'] as num?)?.toDouble(),
      maxPrice: (json['maxPrice'] as num?)?.toDouble(),
      currency: json['currency'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categoryId': categoryId,
      'categoryCode': categoryCode,
      'categoryNameUz': categoryNameUz,
      'categoryNameRu': categoryNameRu,
      'nameUz': nameUz,
      'nameRu': nameRu,
      'brandName': brandName,
      'activeSubstance': activeSubstance,
      'defaultUnitCode': defaultUnitCode,
      'description': description,
      'isActive': isActive,
      'activeOffersCount': activeOffersCount,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'currency': currency,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  String localizedName(String languageCode) {
    return (languageCode == 'ru' && nameRu != null && nameRu!.isNotEmpty) ? nameRu! : nameUz;
  }
}
