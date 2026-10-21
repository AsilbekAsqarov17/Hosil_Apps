import 'package:flutter/material.dart';
import '../tokens/hosil_colors.dart';
import '../tokens/hosil_spacing.dart';
import '../tokens/hosil_typography.dart';
import 'hosil_button.dart';

/// Reusable empty state view for feeds, catalogs, and search results.
class HosilEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  const HosilEmptyState({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s24, vertical: HosilSpacing.s32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: HosilColors.slate100,
                shape: BoxShape.circle,
                border: Border.all(color: HosilColors.slate200, width: 1.5),
              ),
              child: Icon(icon, size: 36, color: HosilColors.slate500),
            ),
            const SizedBox(height: HosilSpacing.s16),
            Text(
              title,
              style: HosilTypography.titleMedium.copyWith(color: HosilColors.slate900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: HosilSpacing.s8),
            Text(
              description,
              style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: HosilSpacing.s24),
              HosilButton(
                label: actionLabel!,
                variant: HosilButtonVariant.outlined,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
