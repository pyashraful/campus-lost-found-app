import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_radii.dart';
import '../constants/app_typography.dart';

enum ItemReportType { lost, found }

enum ItemReportStatus { open, matched, resolved, closed }

/// Type badge (LOST or FOUND) displayed overlaying item images
class ItemTypeBadge extends StatelessWidget {
  final ItemReportType type;

  const ItemTypeBadge({
    super.key,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final isFound = type == ItemReportType.found;
    final bgColor = isFound ? AppColors.foundAccent : AppColors.lostAccent;
    final iconData = isFound ? Icons.check_circle_rounded : Icons.error_rounded;
    final label = isFound ? 'FOUND' : 'LOST';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadii.radiusPill,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            iconData,
            size: 13,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Status chip (Open, Matched, Resolved, Closed)
class ItemStatusChip extends StatelessWidget {
  final ItemReportStatus status;

  const ItemStatusChip({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color textColor;
    String label;

    switch (status) {
      case ItemReportStatus.open:
        bg = AppColors.foundContainer;
        textColor = AppColors.foundAccent;
        label = 'Open';
        break;
      case ItemReportStatus.matched:
        bg = AppColors.primaryContainer;
        textColor = AppColors.primary;
        label = 'Matched';
        break;
      case ItemReportStatus.resolved:
        bg = const Color(0xFFE6F4EA);
        textColor = AppColors.success;
        label = 'Resolved';
        break;
      case ItemReportStatus.closed:
        bg = AppColors.surfaceContainer;
        textColor = AppColors.textSecondary;
        label = 'Closed';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.radiusPill,
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
