/// Model representing an active commercial seller offer for a catalog product.
/// Matches uz.hosil.platform.marketplace.web.PublicSellerOfferDto.
class PublicSellerOffer {
  final String id;
  final String sellerId;
  final String? sellerCompanyName;
  final String? sellerRegion;
  final String? sellerDistrict;
  final double price;
  final String currency;
  final String unitCode;
  final double availableQuantity;
  final double? minOrderQuantity;
  final double? orderStepQuantity;

  const PublicSellerOffer({
    required this.id,
    required this.sellerId,
    this.sellerCompanyName,
    this.sellerRegion,
    this.sellerDistrict,
    required this.price,
    required this.currency,
    required this.unitCode,
    required this.availableQuantity,
    this.minOrderQuantity,
    this.orderStepQuantity,
  });

  factory PublicSellerOffer.fromJson(Map<String, dynamic> json) {
    return PublicSellerOffer(
      id: json['id'] as String,
      sellerId: json['sellerId'] as String,
      sellerCompanyName: json['sellerCompanyName'] as String?,
      sellerRegion: json['sellerRegion'] as String?,
      sellerDistrict: json['sellerDistrict'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'UZS',
      unitCode: json['unitCode'] as String? ?? 'PIECE',
      availableQuantity: (json['availableQuantity'] as num?)?.toDouble() ?? 0.0,
      minOrderQuantity: (json['minOrderQuantity'] as num?)?.toDouble(),
      orderStepQuantity: (json['orderStepQuantity'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sellerId': sellerId,
      'sellerCompanyName': sellerCompanyName,
      'sellerRegion': sellerRegion,
      'sellerDistrict': sellerDistrict,
      'price': price,
      'currency': currency,
      'unitCode': unitCode,
      'availableQuantity': availableQuantity,
      'minOrderQuantity': minOrderQuantity,
      'orderStepQuantity': orderStepQuantity,
    };
  }

  String get locationDescription {
    if (sellerRegion != null && sellerDistrict != null) {
      return '$sellerRegion, $sellerDistrict';
    }
    return sellerRegion ?? sellerDistrict ?? 'Oʻzbekiston';
  }
}
