/// Two-sided transaction review and reputation models.
/// Conforms to docs/12_reputation_and_reviews.md, PRD REV-001..REV-010, and DEC-018.

class ReviewResponseModel {
  final String id;
  final String reviewId;
  final String authorId;
  final String responseText;
  final DateTime createdAt;

  const ReviewResponseModel({
    required this.id,
    required this.reviewId,
    required this.authorId,
    required this.responseText,
    required this.createdAt,
  });

  factory ReviewResponseModel.fromJson(Map<String, dynamic> json) {
    return ReviewResponseModel(
      id: json['id'] as String,
      reviewId: json['reviewId'] as String,
      authorId: json['authorId'] as String,
      responseText: json['responseText'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reviewId': reviewId,
      'authorId': authorId,
      'responseText': responseText,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class ReviewModel {
  final String id;
  final String orderId;
  final String? orderItemId;
  final String authorId;
  final String? targetUserId;
  final String? targetListingId;
  final String reviewType;
  final int overallRating;
  final Map<String, int>? dimensionScores;
  final String? commentary;
  final String status;
  final bool counterpartyBlind;
  final DateTime? publishedAt;
  final DateTime createdAt;
  final ReviewResponseModel? rebuttal;

  const ReviewModel({
    required this.id,
    required this.orderId,
    this.orderItemId,
    required this.authorId,
    this.targetUserId,
    this.targetListingId,
    required this.reviewType,
    required this.overallRating,
    this.dimensionScores,
    this.commentary,
    required this.status,
    required this.counterpartyBlind,
    this.publishedAt,
    required this.createdAt,
    this.rebuttal,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    Map<String, int>? dims;
    if (json['dimensionScores'] != null) {
      dims = (json['dimensionScores'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as num).toInt()),
      );
    }

    return ReviewModel(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      orderItemId: json['orderItemId'] as String?,
      authorId: json['authorId'] as String,
      targetUserId: json['targetUserId'] as String?,
      targetListingId: json['targetListingId'] as String?,
      reviewType: json['reviewType'] as String,
      overallRating: (json['overallRating'] as num).toInt(),
      dimensionScores: dims,
      commentary: json['commentary'] as String?,
      status: json['status'] as String,
      counterpartyBlind: json['counterpartyBlind'] as bool? ?? false,
      publishedAt: json['publishedAt'] != null
          ? DateTime.parse(json['publishedAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      rebuttal: json['rebuttal'] != null
          ? ReviewResponseModel.fromJson(json['rebuttal'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'orderItemId': orderItemId,
      'authorId': authorId,
      'targetUserId': targetUserId,
      'targetListingId': targetListingId,
      'reviewType': reviewType,
      'overallRating': overallRating,
      'dimensionScores': dimensionScores,
      'commentary': commentary,
      'status': status,
      'counterpartyBlind': counterpartyBlind,
      'publishedAt': publishedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'rebuttal': rebuttal?.toJson(),
    };
  }
}

class OrderReviewsSummaryModel {
  final String orderId;
  final bool hasBuyerSubmitted;
  final bool hasSellerSubmitted;
  final bool isPublished;
  final List<ReviewModel> reviews;

  const OrderReviewsSummaryModel({
    required this.orderId,
    required this.hasBuyerSubmitted,
    required this.hasSellerSubmitted,
    required this.isPublished,
    required this.reviews,
  });

  factory OrderReviewsSummaryModel.fromJson(Map<String, dynamic> json) {
    final list = (json['reviews'] as List<dynamic>?)
            ?.map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    return OrderReviewsSummaryModel(
      orderId: json['orderId'] as String,
      hasBuyerSubmitted: json['hasBuyerSubmitted'] as bool? ?? false,
      hasSellerSubmitted: json['hasSellerSubmitted'] as bool? ?? false,
      isPublished: json['isPublished'] as bool? ?? false,
      reviews: list,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'hasBuyerSubmitted': hasBuyerSubmitted,
      'hasSellerSubmitted': hasSellerSubmitted,
      'isPublished': isPublished,
      'reviews': reviews.map((e) => e.toJson()).toList(),
    };
  }
}

class UserReputationModel {
  final String userId;
  final String roleContext;
  final double averageRating;
  final int totalReviews;
  final int totalCompletedOrders;
  final Map<String, double>? dimensionAverages;

  const UserReputationModel({
    required this.userId,
    required this.roleContext,
    required this.averageRating,
    required this.totalReviews,
    required this.totalCompletedOrders,
    this.dimensionAverages,
  });

  /// Displays the required side-by-side presentation invariant (§4.1):
  /// "⭐ 4.8 (34 reviews) · 142 completed deals"
  String get displayBadge {
    final ratingStr = averageRating.toStringAsFixed(1);
    final dealsStr = '$totalCompletedOrders ${totalCompletedOrders == 1 ? "bitim" : "bitim"}';
    return '⭐ $ratingStr ($totalReviews ta fikr) · $dealsStr';
  }

  factory UserReputationModel.fromJson(Map<String, dynamic> json) {
    Map<String, double>? dims;
    if (json['dimensionAverages'] != null) {
      dims = (json['dimensionAverages'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      );
    }

    return UserReputationModel(
      userId: json['userId'] as String,
      roleContext: json['roleContext'] as String,
      averageRating: (json['averageRating'] as num).toDouble(),
      totalReviews: (json['totalReviews'] as num).toInt(),
      totalCompletedOrders: (json['totalCompletedOrders'] as num).toInt(),
      dimensionAverages: dims,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'roleContext': roleContext,
      'averageRating': averageRating,
      'totalReviews': totalReviews,
      'totalCompletedOrders': totalCompletedOrders,
      'dimensionAverages': dimensionAverages,
    };
  }
}

class ProductReputationModel {
  final String targetListingId;
  final double averageRating;
  final int totalReviews;
  final Map<String, double>? dimensionAverages;

  const ProductReputationModel({
    required this.targetListingId,
    required this.averageRating,
    required this.totalReviews,
    this.dimensionAverages,
  });

  String get displayBadge {
    final ratingStr = averageRating.toStringAsFixed(1);
    return '⭐ $ratingStr ($totalReviews ta sharh)';
  }

  factory ProductReputationModel.fromJson(Map<String, dynamic> json) {
    Map<String, double>? dims;
    if (json['dimensionAverages'] != null) {
      dims = (json['dimensionAverages'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      );
    }

    return ProductReputationModel(
      targetListingId: json['targetListingId'] as String,
      averageRating: (json['averageRating'] as num).toDouble(),
      totalReviews: (json['totalReviews'] as num).toInt(),
      dimensionAverages: dims,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'targetListingId': targetListingId,
      'averageRating': averageRating,
      'totalReviews': totalReviews,
      'dimensionAverages': dimensionAverages,
    };
  }
}
