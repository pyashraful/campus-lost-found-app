import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../home/data/models/report_item.dart';

class ItemHeroPreview extends StatelessWidget {
  final ReportItem item;

  const ItemHeroPreview({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final isFound = item.type == ItemReportType.found;
    final badgeContainerColor = isFound ? AppColors.foundContainer : AppColors.lostContainer;
    final badgeAccentColor = isFound ? AppColors.foundAccent : AppColors.lostAccent;
    final badgeIcon = isFound ? Icons.check_circle_rounded : Icons.error_rounded;
    final badgeLabel = isFound ? 'FOUND' : 'LOST';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: AppRadii.radiusXl,
        border: Border.all(
          color: AppColors.outlineVariant,
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: AppRadii.radiusXl,
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Hero Image
              Hero(
                tag: 'hero_item_${item.id}',
                child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: item.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.surfaceContainerLow,
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => _buildFallback(),
                      )
                    : _buildFallback(),
              ),

              // Top Left Badge: FOUND / LOST
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeContainerColor.withValues(alpha: 0.95),
                    borderRadius: AppRadii.radiusPill,
                    border: Border.all(
                      color: badgeAccentColor.withValues(alpha: 0.25),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        badgeIcon,
                        size: 15,
                        color: badgeAccentColor,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        badgeLabel,
                        style: AppTypography.labelSmall.copyWith(
                          color: badgeAccentColor,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Top Right Status Badge: Open / Matched / Resolved
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard.withValues(alpha: 0.95),
                    borderRadius: AppRadii.radiusPill,
                    border: Border.all(
                      color: AppColors.outlineVariant,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _statusDotColor(item.status),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _statusText(item.status),
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _statusDotColor(ItemReportStatus status) {
    switch (status) {
      case ItemReportStatus.open:
        return AppColors.foundAccent;
      case ItemReportStatus.matched:
        return AppColors.primary;
      case ItemReportStatus.resolved:
        return AppColors.success;
      case ItemReportStatus.closed:
        return AppColors.textSecondary;
    }
  }

  String _statusText(ItemReportStatus status) {
    switch (status) {
      case ItemReportStatus.open:
        return 'Open';
      case ItemReportStatus.matched:
        return 'Claim Pending';
      case ItemReportStatus.resolved:
        return 'Resolved';
      case ItemReportStatus.closed:
        return 'Closed';
    }
  }

  Widget _buildFallback() {
    return Container(
      color: AppColors.surfaceContainerLow,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 44,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 6),
            Text(
              'No photo attached',
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
