import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/status_pill.dart';

const List<String> kCampusLocations = [
  'Academic Building 2 - Lecture Hall A',
  'Academic Building 1 - Computer Labs',
  'Main Library - 2nd Floor Study Cubicles',
  'Student Center & Dining Hall',
  'Science & Engineering Complex',
  'Sports Arena & Gymnasium',
  'Central Campus Quad / Green',
  'Campus Security Office Desk',
];

class ReportLocationPicker extends StatelessWidget {
  final String selectedLocation;
  final TextEditingController detailLocationController;
  final ItemReportType reportType;
  final ValueChanged<String> onLocationSelected;

  const ReportLocationPicker({
    super.key,
    required this.selectedLocation,
    required this.detailLocationController,
    required this.reportType,
    required this.onLocationSelected,
  });

  void _openLocationSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.85,
          expand: false,
          builder: (context, scrollController) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.outline,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      reportType == ItemReportType.lost
                          ? 'Where did you lose it?'
                          : 'Where did you find it?',
                      style: AppTypography.titleLarge.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose a campus building or key location',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.separated(
                        controller: scrollController,
                        itemCount: kCampusLocations.length,
                        separatorBuilder: (_, _) => const Divider(
                          height: 1,
                          color: AppColors.outlineVariant,
                        ),
                        itemBuilder: (context, index) {
                          final loc = kCampusLocations[index];
                          final isSelected = loc == selectedLocation;

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? (reportType == ItemReportType.lost
                                          ? AppColors.lostContainer
                                          : AppColors.foundContainer)
                                    : AppColors.surfaceContainerLow,
                                borderRadius: AppRadii.radiusMd,
                              ),
                              child: Icon(
                                Icons.location_on_rounded,
                                size: 20,
                                color: isSelected
                                    ? (reportType == ItemReportType.lost
                                          ? AppColors.lostAccent
                                          : AppColors.foundAccent)
                                    : AppColors.textSecondary,
                              ),
                            ),
                            title: Text(
                              loc,
                              style: AppTypography.bodyMedium.copyWith(
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            trailing: isSelected
                                ? Icon(
                                    Icons.check_circle_rounded,
                                    color: reportType == ItemReportType.lost
                                        ? AppColors.lostAccent
                                        : AppColors.foundAccent,
                                    size: 20,
                                  )
                                : null,
                            onTap: () {
                              onLocationSelected(loc);
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = reportType == ItemReportType.lost
        ? AppColors.lostAccent
        : AppColors.foundAccent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              reportType == ItemReportType.lost
                  ? 'Campus Location Lost'
                  : 'Campus Location Found',
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '*',
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.lostAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => _openLocationSheet(context),
          borderRadius: AppRadii.radiusLg,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: AppRadii.radiusLg,
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Icon(Icons.location_on_rounded, size: 20, color: accentColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    selectedLocation,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.search_rounded,
                  color: AppColors.textTertiary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        // Precise location detail input (e.g. Near podium, rows 1-4)
        TextFormField(
          controller: detailLocationController,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            isDense: true,
            hintText: 'e.g. Near podium, rows 1-4 (Optional detail)',
            hintStyle: AppTypography.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            filled: true,
            fillColor: AppColors.surfaceContainerLow,
            border: OutlineInputBorder(
              borderRadius: AppRadii.radiusMd,
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
