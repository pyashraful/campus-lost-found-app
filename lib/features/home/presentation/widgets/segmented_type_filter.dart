import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/status_pill.dart';

class SegmentedTypeFilter extends StatelessWidget {
  final ItemReportType? selectedType;
  final ValueChanged<ItemReportType?> onTypeSelected;
  final Map<String, int> counts;

  const SegmentedTypeFilter({
    super.key,
    required this.selectedType,
    required this.onTypeSelected,
    required this.counts,
  });

  @override
  Widget build(BuildContext context) {
    final allCount = counts['all'] ?? 28;
    final lostCount = counts['lost'] ?? 12;
    final foundCount = counts['found'] ?? 16;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: AppRadii.radiusLg,
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              title: 'All ($allCount)',
              isSelected: selectedType == null,
              onTap: () => onTypeSelected(null),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _TabButton(
              title: 'Lost ($lostCount)',
              isSelected: selectedType == ItemReportType.lost,
              onTap: () => onTypeSelected(ItemReportType.lost),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _TabButton(
              title: 'Found ($foundCount)',
              isSelected: selectedType == ItemReportType.found,
              onTap: () => onTypeSelected(ItemReportType.found),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surfaceCard : Colors.transparent,
          borderRadius: AppRadii.radiusMd,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          title,
          style: AppTypography.labelMedium.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
