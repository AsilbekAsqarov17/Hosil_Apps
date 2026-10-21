import 'package:flutter/material.dart';
import '../tokens/hosil_colors.dart';
import '../tokens/hosil_spacing.dart';

/// Standard container card with crisp border and consistent padding.
class HosilCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Border? border;

  const HosilCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final cardContent = Container(
      padding: padding ?? const EdgeInsets.all(HosilSpacing.s16),
      decoration: BoxDecoration(
        color: backgroundColor ?? HosilColors.white,
        borderRadius: BorderRadius.circular(HosilSpacing.s8),
        border: border ?? Border.all(color: HosilColors.slate200, width: 1.0),
      ),
      child: child,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(HosilSpacing.s8),
        child: cardContent,
      );
    }

    return cardContent;
  }
}
