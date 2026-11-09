import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/status_pill.dart';

class ReportTypeSelector extends StatelessWidget {
  final ItemReportType selectedType;
  final ValueChanged<ItemReportType> onTypeChanged;

  const ReportTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isLost = selectedType == ItemReportType.lost;
    final isFound = selectedType == ItemReportType.found;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'WHAT ARE YOU REPORTING?',
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        // IntrinsicHeight + stretch makes both cards match the taller one,
        // even when their text wraps onto a different number of lines.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Lost Card Option
              Expanded(
                child: _TypeCard(
                  isSelected: isLost,
                  accentColor: AppColors.lostAccent,
                  activeBgColor: AppColors.lostContainer.withValues(alpha: 0.5),
                  icon: Icons.search_rounded,
                  iconBgColor: AppColors.lostContainer,
                  title: 'I Lost Something',
                  subtitle: 'Item you misplaced',
                  onTap: () => onTypeChanged(ItemReportType.lost),
                ),
              ),
              const SizedBox(width: 12),
              // Found Card Option
              Expanded(
                child: _TypeCard(
                  isSelected: isFound,
                  accentColor: AppColors.foundAccent,
                  activeBgColor: AppColors.foundContainer.withValues(
                    alpha: 0.5,
                  ),
                  icon: Icons.pan_tool_outlined,
                  iconBgColor: AppColors.foundContainer,
                  title: 'I Found Something',
                  subtitle: 'Discovered on campus',
                  onTap: () => onTypeChanged(ItemReportType.found),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TypeCard extends StatelessWidget {
  final bool isSelected;
  final Color accentColor;
  final Color activeBgColor;
  final IconData icon;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _TypeCard({
    required this.isSelected,
    required this.accentColor,
    required this.activeBgColor,
    required this.icon,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.radiusLg,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isSelected ? activeBgColor : AppColors.surfaceCard,
            borderRadius: AppRadii.radiusLg,
            border: Border.all(
              color: isSelected ? accentColor : AppColors.outline,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      borderRadius: AppRadii.radiusMd,
                    ),
                    child: Icon(icon, size: 20, color: accentColor),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              if (isSelected)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: accentColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
