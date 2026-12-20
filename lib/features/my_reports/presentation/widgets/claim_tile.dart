import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/item_thumbnail.dart';
import '../../data/models/item_claim.dart';

/// An ownership claim with its progress tracker and next step.
class ClaimTile extends StatelessWidget {
  final ItemClaim claim;
  final VoidCallback onTap;
  final VoidCallback onWithdraw;

  const ClaimTile({
    super.key,
    required this.claim,
    required this.onTap,
    required this.onWithdraw,
  });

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
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ItemThumbnail(
                    imageUrl: claim.item.imageUrl,
                    categoryName: claim.item.categoryName,
                    size: 52,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          claim.item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${claim.id} · Submitted '
                          '${AppFormatters.formatRelativeTime(claim.submittedAt).toLowerCase()}',
                          style: AppTypography.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        ClaimStatusChip(status: claim.status),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (claim.status == ClaimStatus.rejected)
                _Notice(
                  icon: Icons.info_outline_rounded,
                  color: AppColors.error,
                  background: const Color(0xFFFFEAEA),
                  title: 'Claim not approved',
                  body:
                      claim.reviewerNote ??
                      'The details you provided did not match this item.',
                )
              else ...[
                _ClaimProgress(step: claim.progressStep),
                if (claim.status == ClaimStatus.approved &&
                    (claim.reviewerNote ?? '').isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _Notice(
                    icon: Icons.storefront_outlined,
                    color: AppColors.onPrimaryContainer,
                    background: AppColors.primaryContainer,
                    title: 'Pickup instructions',
                    body: claim.reviewerNote!,
                  ),
                ] else if (claim.status == ClaimStatus.approved &&
                    claim.handoverLocation != null) ...[
                  const SizedBox(height: 14),
                  _Notice(
                    icon: Icons.storefront_outlined,
                    color: AppColors.onPrimaryContainer,
                    background: AppColors.primaryContainer,
                    title: 'Pick up at ${claim.handoverLocation}',
                    body: claim.handoverTime != null
                        ? '${DateFormat('EEE, MMM d · h:mm a').format(claim.handoverTime!)}'
                              ' · Bring your student ID'
                        : 'Bring your student ID',
                  ),
                ],
                if (claim.status == ClaimStatus.returned &&
                    claim.handoverTime != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Handed over ${AppFormatters.formatDate(claim.handoverTime!)}'
                    '${claim.handoverLocation != null ? ' at ${claim.handoverLocation}' : ''}',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ],
              if (claim.status == ClaimStatus.underReview) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onWithdraw,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                      textStyle: AppTypography.labelLarge,
                    ),
                    icon: const Icon(Icons.undo_rounded, size: 18),
                    label: const Text('Withdraw claim'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ClaimStatusChip extends StatelessWidget {
  final ClaimStatus status;

  const ClaimStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (IconData icon, String label, Color fg, Color bg) = switch (status) {
      ClaimStatus.underReview => (
        Icons.hourglass_top_rounded,
        'Under review',
        AppColors.warning,
        const Color(0xFFFFF4E0),
      ),
      ClaimStatus.approved => (
        Icons.event_available_rounded,
        'Ready for pickup',
        AppColors.primary,
        AppColors.primaryContainer,
      ),
      ClaimStatus.returned => (
        Icons.check_circle_rounded,
        'Returned to you',
        AppColors.success,
        const Color(0xFFE6F4EA),
      ),
      ClaimStatus.rejected => (
        Icons.cancel_outlined,
        'Not approved',
        AppColors.error,
        const Color(0xFFFFEAEA),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadii.radiusMd),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: fg,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Submitted → Under review → Handover → Returned.
class _ClaimProgress extends StatelessWidget {
  final int step;

  const _ClaimProgress({required this.step});

  static const _labels = ['Submitted', 'Review', 'Handover', 'Returned'];

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _labels.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: i == 0 ? const SizedBox() : _line(done: i <= step),
                    ),
                    _dot(index: i),
                    Expanded(
                      child: i == _labels.length - 1
                          ? const SizedBox()
                          : _line(done: i < step),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _labels[i],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    color: i <= step
                        ? AppColors.textPrimary
                        : AppColors.textTertiary,
                    fontWeight: i == step ? FontWeight.w700 : FontWeight.w500,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _line({required bool done}) =>
      Container(height: 2, color: done ? AppColors.primary : AppColors.outline);

  Widget _dot({required int index}) {
    final done = index < step || (index == step && step == _labels.length - 1);
    final current = index == step && !done;

    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? AppColors.primary : AppColors.surfaceCard,
        border: Border.all(
          color: index <= step ? AppColors.primary : AppColors.outline,
          width: current ? 5 : 2,
        ),
      ),
      child: done
          ? const Icon(Icons.check_rounded, size: 11, color: Colors.white)
          : null,
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String body;

  const _Notice({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadii.radiusLg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.labelLarge.copyWith(color: color),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textPrimary.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
