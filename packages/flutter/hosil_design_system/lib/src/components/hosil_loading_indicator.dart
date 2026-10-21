import 'package:flutter/material.dart';
import '../tokens/hosil_colors.dart';
import '../tokens/hosil_spacing.dart';
import '../tokens/hosil_typography.dart';

/// Standard centered loading indicator with brand color and optional caption.
class HosilLoadingIndicator extends StatelessWidget {
  final String? message;
  final Color? color;

  const HosilLoadingIndicator({
    super.key,
    this.message,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(HosilSpacing.s24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(color ?? HosilColors.greenPrimary),
              strokeWidth: 3.0,
            ),
            if (message != null) ...[
              const SizedBox(height: HosilSpacing.s16),
              Text(
                message!,
                style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
