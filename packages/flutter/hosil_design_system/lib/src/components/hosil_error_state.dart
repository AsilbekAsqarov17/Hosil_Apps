import 'package:flutter/material.dart';
import '../tokens/hosil_colors.dart';
import '../tokens/hosil_spacing.dart';
import '../tokens/hosil_typography.dart';
import 'hosil_button.dart';

/// Reusable error state view with user-friendly error message and retry action.
class HosilErrorState extends StatelessWidget {
  final String title;
  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;
  final bool isNetworkError;

  const HosilErrorState({
    super.key,
    this.title = 'Xatolik yuz berdi',
    required this.message,
    this.retryLabel = 'Qayta urinish',
    this.onRetry,
    this.isNetworkError = false,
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
                color: isNetworkError ? HosilColors.amberSurface : HosilColors.redSurface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isNetworkError ? const Color(0xFFFDE68A) : const Color(0xFFFCA5A5),
                  width: 1.5,
                ),
              ),
              child: Icon(
                isNetworkError ? Icons.wifi_off_outlined : Icons.error_outline,
                size: 36,
                color: isNetworkError ? HosilColors.amberDark : HosilColors.redAlert,
              ),
            ),
            const SizedBox(height: HosilSpacing.s16),
            Text(
              title,
              style: HosilTypography.titleMedium.copyWith(color: HosilColors.slate900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: HosilSpacing.s8),
            Text(
              message,
              style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: HosilSpacing.s24),
              HosilButton(
                label: retryLabel,
                variant: HosilButtonVariant.outlined,
                icon: const Icon(Icons.refresh, size: 18),
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
