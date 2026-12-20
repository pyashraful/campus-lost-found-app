import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/item_thumbnail.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../home/data/models/report_item.dart';

enum MyReportAction { view, reviewClaims, markResolved, delete }

/// One of the signed-in user's own reports, with a manage menu.
class MyReportTile extends StatelessWidget {
  final ReportItem report;
  final VoidCallback onTap;
  final ValueChanged<MyReportAction> onAction;

  /// FOUND reports can receive claims, but only when the server is in use.
  final bool canReviewClaims;

  const MyReportTile({
    super.key,
    required this.report,
    required this.onTap,
    required this.onAction,
    this.canReviewClaims = false,
  });

  bool get _isActive =>
      report.status == ItemReportStatus.open ||
      report.status == ItemReportStatus.matched;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadii.radiusXl,
        side: BorderSide(color: AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Opacity(
                opacity: _isActive ? 1 : 0.6,
                child: ItemThumbnail(
                  imageUrl: report.imageUrl,
                  categoryName: report.categoryName,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        TypeTag(type: report.type),
                        ItemStatusChip(status: report.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      report.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.place_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '${report.locationName} · '
                            '${AppFormatters.formatRelativeTime(report.eventDate)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<MyReportAction>(
                tooltip: 'Manage report',
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textSecondary,
                ),
                color: AppColors.surfaceCard,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadii.radiusLg,
                ),
                onSelected: onAction,
                itemBuilder: (context) => [
                  _menuItem(
                    MyReportAction.view,
                    Icons.visibility_outlined,
                    'View details',
                  ),
                  if (canReviewClaims &&
                      report.type == ItemReportType.found &&
                      (report.status == ItemReportStatus.open ||
                          report.status == ItemReportStatus.matched ||
                          report.status == ItemReportStatus.resolved))
                    _menuItem(
                      MyReportAction.reviewClaims,
                      Icons.inbox_rounded,
                      'Review claims',
                    ),
                  if (_isActive)
                    _menuItem(
                      MyReportAction.markResolved,
                      Icons.task_alt_rounded,
                      report.type == ItemReportType.lost
                          ? 'I got it back'
                          : 'Returned to owner',
                    ),
                  _menuItem(
                    MyReportAction.delete,
                    Icons.delete_outline_rounded,
                    'Delete report',
                    color: AppColors.error,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  PopupMenuItem<MyReportAction> _menuItem(
    MyReportAction value,
    IconData icon,
    String label, {
    Color color = AppColors.textPrimary,
  }) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Text(label, style: AppTypography.bodyMedium.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// Small tinted LOST / FOUND tag (icon + label, never colour alone).
class TypeTag extends StatelessWidget {
  final ItemReportType type;

  const TypeTag({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final isLost = type == ItemReportType.lost;
    final color = isLost ? AppColors.lostAccent : AppColors.foundAccent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isLost ? AppColors.lostContainer : AppColors.foundContainer,
        borderRadius: AppRadii.radiusMd,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLost ? Icons.error_outline_rounded : Icons.check_circle_outline,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            isLost ? 'LOST' : 'FOUND',
            style: AppTypography.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
