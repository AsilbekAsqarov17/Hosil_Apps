import 'package:flutter/material.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';

/// Presentation widget displaying user or product reputation.
/// Conforms to docs/12_reputation_and_reviews.md §4.1 Presentation Invariant:
/// "⭐ 4.8 (34 reviews) · 142 completed deals"
class ReputationBadge extends StatelessWidget {
  final UserReputationModel? userReputation;
  final ProductReputationModel? productReputation;
  final bool compact;

  const ReputationBadge.user({
    super.key,
    required UserReputationModel this.userReputation,
    this.compact = false,
  }) : productReputation = null;

  const ReputationBadge.product({
    super.key,
    required ProductReputationModel this.productReputation,
    this.compact = false,
  }) : userReputation = null;

  @override
  Widget build(BuildContext context) {
    if (userReputation != null) {
      return _buildUserBadge(userReputation!);
    } else if (productReputation != null) {
      return _buildProductBadge(productReputation!);
    }
    return const SizedBox.shrink();
  }

  Widget _buildUserBadge(UserReputationModel rep) {
    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, size: 16, color: Colors.amber),
          const SizedBox(width: 4),
          Text(
            rep.averageRating > 0 ? rep.averageRating.toStringAsFixed(1) : 'Yangi',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(width: 4),
          Text(
            '(${rep.totalReviews})',
            style: const TextStyle(color: HosilColors.slate500, fontSize: 12),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: HosilColors.slate100,
        borderRadius: BorderRadius.circular(HosilSpacing.s8),
        border: Border.all(color: HosilColors.slate200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, size: 18, color: Colors.amber),
          const SizedBox(width: 6),
          Text(
            rep.averageRating > 0 ? rep.averageRating.toStringAsFixed(1) : '—',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          const SizedBox(width: 6),
          Text(
            '(${rep.totalReviews} ta fikr) · ${rep.totalCompletedOrders} bitim',
            style: const TextStyle(color: HosilColors.slate600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildProductBadge(ProductReputationModel rep) {
    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, size: 16, color: Colors.amber),
          const SizedBox(width: 4),
          Text(
            rep.averageRating > 0 ? rep.averageRating.toStringAsFixed(1) : 'Yangi',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(width: 4),
          Text(
            '(${rep.totalReviews})',
            style: const TextStyle(color: HosilColors.slate500, fontSize: 12),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: HosilColors.greenSurface,
        borderRadius: BorderRadius.circular(HosilSpacing.s8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, size: 18, color: Colors.amber),
          const SizedBox(width: 6),
          Text(
            rep.averageRating > 0 ? rep.averageRating.toStringAsFixed(1) : '—',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          const SizedBox(width: 6),
          Text(
            '(${rep.totalReviews} ta sharh)',
            style: const TextStyle(color: HosilColors.slate700, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
