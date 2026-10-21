import 'package:flutter/material.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../tokens/hosil_colors.dart';
import '../tokens/hosil_spacing.dart';

/// Status indicator pill for sync queues, operational statuses, and badges.
/// Direct implementation of docs/design/01_shared_design_system.md §6.
class HosilStatusPill extends StatelessWidget {
  final String label;
  final SyncStatus? syncStatus;
  final VoidCallback? onTap;

  const HosilStatusPill({
    super.key,
    required this.label,
    this.syncStatus,
    this.onTap,
  });

  factory HosilStatusPill.fromSyncStatus(SyncStatus status, {int queuedCount = 0, VoidCallback? onTap}) {
    final label = switch (status) {
      SyncStatus.synced => 'Sinxronlangan',
      SyncStatus.pending => 'Oflayn ($queuedCount ta navbatda)',
      SyncStatus.syncing => 'Sinxronlanmoqda...',
      SyncStatus.conflict => 'Ziddiyat mavjud',
      SyncStatus.offline => 'Oflayn rejim',
    };
    return HosilStatusPill(
      label: label,
      syncStatus: status,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final (bgColor, borderColor, textColor, dotColor) = switch (syncStatus) {
      SyncStatus.synced => (
        HosilColors.greenSurface,
        const Color(0xFFC2E6C6),
        HosilColors.greenDark,
        HosilColors.greenPrimary
      ),
      SyncStatus.pending || SyncStatus.offline => (
        HosilColors.amberSurface,
        const Color(0xFFFDE68A),
        HosilColors.amberDark,
        HosilColors.amberWarning
      ),
      SyncStatus.syncing => (
        HosilColors.blueSurface,
        const Color(0xFFBAE6FD),
        HosilColors.blueDark,
        HosilColors.bluePrimary
      ),
      SyncStatus.conflict => (
        HosilColors.redSurface,
        const Color(0xFFFCA5A5),
        HosilColors.redDark,
        HosilColors.redAlert
      ),
      null => (
        HosilColors.slate100,
        HosilColors.slate300,
        HosilColors.slate700,
        HosilColors.slate500
      ),
    };

    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s8, vertical: HosilSpacing.s4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(HosilSpacing.s12),
        border: Border.all(color: borderColor, width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8.0,
            height: 8.0,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: HosilSpacing.s8),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.0,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: content,
      );
    }

    return content;
  }
}
