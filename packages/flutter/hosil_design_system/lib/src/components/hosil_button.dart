import 'package:flutter/material.dart';
import '../tokens/hosil_colors.dart';
import '../tokens/hosil_spacing.dart';

enum HosilButtonVariant { primary, outlined, destructive, logistics }

/// Reusable button widget enforcing minimum 48dp touch targets and high-contrast styling.
class HosilButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final HosilButtonVariant variant;
  final Widget? icon;
  final bool isLoading;

  const HosilButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = HosilButtonVariant.primary,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final (bgColor, fgColor, borderSide) = switch (variant) {
      HosilButtonVariant.primary => (HosilColors.greenPrimary, HosilColors.white, BorderSide.none),
      HosilButtonVariant.logistics => (HosilColors.bluePrimary, HosilColors.white, BorderSide.none),
      HosilButtonVariant.destructive => (HosilColors.redAlert, HosilColors.white, BorderSide.none),
      HosilButtonVariant.outlined => (
        HosilColors.white,
        HosilColors.slate800,
        const BorderSide(color: HosilColors.slate300, width: 1.5)
      ),
    };

    return SizedBox(
      height: HosilSpacing.s48,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          minimumSize: const Size(0, HosilSpacing.s48),
          elevation: 0.0,
          side: borderSide,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(HosilSpacing.s8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s16),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20.0,
                height: 20.0,
                child: CircularProgressIndicator(strokeWidth: 2.0, color: Colors.white),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    icon!,
                    const SizedBox(width: HosilSpacing.s8),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                      color: fgColor,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
