/// Client-side model representing a product category from /api/v1/market/catalog/categories.
class CategoryModel {
  final String id;
  final String? parentId;
  final String code;
  final String uzName;
  final String ruName;
  final int? sortOrder;
  final String? categoryType;
  final bool isActive;

  const CategoryModel({
    required this.id,
    this.parentId,
    required this.code,
    required this.uzName,
    required this.ruName,
    this.sortOrder,
    this.categoryType,
    required this.isActive,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      parentId: json['parentId'] as String?,
      code: json['code'] as String? ?? '',
      uzName: json['uzName'] as String? ?? '',
      ruName: json['ruName'] as String? ?? '',
      sortOrder: json['sortOrder'] as int?,
      categoryType: json['categoryType'] as String?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parentId': parentId,
      'code': code,
      'uzName': uzName,
      'ruName': ruName,
      'sortOrder': sortOrder,
      'categoryType': categoryType,
      'isActive': isActive,
    };
  }

  String localizedName(String languageCode) {
    return languageCode == 'ru' ? ruName : uzName;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
