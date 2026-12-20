import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../home/data/models/report_item.dart';
import '../../../home/data/repositories/home_repository.dart';
import '../../../../core/network/api_exception.dart';
import '../../../review/data/review_repository.dart';
import '../../../review/presentation/note_dialog.dart';
import '../../../review/presentation/claims_review_screen.dart';
import '../controllers/item_details_controller.dart';
import '../widgets/item_custody_card.dart';
import '../widgets/item_description_card.dart';
import '../widgets/item_hero_preview.dart';
import '../widgets/item_location_card.dart';
import '../widgets/item_privacy_card.dart';
import 'claim_verification_screen.dart';

class ItemDetailsScreen extends StatelessWidget {
  final ReportItem item;

  const ItemDetailsScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ItemDetailsController>(
      create: (context) => ItemDetailsController(
        repository: context.read<HomeRepository>(),
        initialItem: item,
      ),
      child: const _ItemDetailsView(),
    );
  }
}

class _ItemDetailsView extends StatelessWidget {
  const _ItemDetailsView();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ItemDetailsController>();
    final item = controller.item;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        // Return updated item state if popped
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          backgroundColor: AppColors.surface.withValues(alpha: 0.95),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.textPrimary,
            ),
            tooltip: 'Back',
            onPressed: () => Navigator.pop(context, item),
          ),
          title: Text(
            'Item Details',
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(color: AppColors.outlineVariant, height: 1),
          ),
          actions: [
            // Bookmark / Save Action
            IconButton(
              icon: Icon(
                controller.isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: controller.isBookmarked
                    ? AppColors.primary
                    : AppColors.textPrimary,
              ),
              tooltip: controller.isBookmarked ? 'Saved' : 'Save Item',
              onPressed: () {
                controller.toggleBookmark();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      controller.isBookmarked
                          ? 'Item saved to your list.'
                          : 'Item removed from your list.',
                    ),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),

            // More Options Dropdown Menu
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert_rounded,
                color: AppColors.textPrimary,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.radiusLg,
                side: const BorderSide(color: AppColors.outline),
              ),
              color: AppColors.surfaceCard,
              elevation: 3,
              onSelected: (value) async {
                if (value == 'share') {
                  await controller.shareLink();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Item link copied to clipboard!'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                } else if (value == 'flag') {
                  _showFlagDialog(context, controller);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'share',
                  child: Row(
                    children: [
                      Icon(
                        Icons.share_outlined,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                      SizedBox(width: 10),
                      Text('Share Link'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'flag',
                  child: Row(
                    children: [
                      Icon(
                        Icons.flag_outlined,
                        size: 20,
                        color: AppColors.error,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Flag Report',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            16,
            AppSpacing.screenMargin,
            120, // Clearance for sticky bottom bar
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Hero Photo Preview (4:3)
                  ItemHeroPreview(item: item),
                  const SizedBox(height: 16),

                  // 2. Title & Metadata
                  Text(
                    item.title,
                    style: AppTypography.displaySmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      height: 1.25,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Posted ${AppFormatters.formatRelativeTime(item.postedAt)} · ${item.categoryName} · ID #${item.id}',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Location Card
                  ItemLocationCard(item: item),
                  const SizedBox(height: 12),

                  // 4. Custody & Finder Card
                  ItemCustodyCard(item: item),
                  const SizedBox(height: 12),

                  // 5. Description & Details Section
                  ItemDescriptionCard(item: item),
                  const SizedBox(height: 12),

                  // 6. Ownership Privacy & Verification Card
                  const ItemPrivacyCard(),
                ],
              ),
            ),
          ),
        ),

        // Sticky Bottom Action Bar matching Stitch Design
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceCard.withValues(alpha: 0.96),
            border: Border(
              top: BorderSide(
                color: AppColors.outline.withValues(alpha: 0.8),
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Center(
                heightFactor: 1.0,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: item.isMine
                        ? _ownerButton(context, item)
                        : item.type == ItemReportType.lost
                        ? ElevatedButton.icon(
                            onPressed: () => _sendFoundNotice(context, item),
                            icon: const Icon(Icons.search_rounded, size: 20),
                            label: Text(
                              'I found this item',
                              style: AppTypography.labelLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: const StadiumBorder(),
                            ),
                          )
                        : controller.isClaimed
                        ? ElevatedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Your claim is currently under review by the student finder.',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.check_circle_rounded,
                              size: 20,
                              color: AppColors.foundAccent,
                            ),
                            label: Text(
                              'Claim Submitted • Pending Verification',
                              style: AppTypography.labelLarge.copyWith(
                                color: AppColors.onFoundContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.foundContainer,
                              foregroundColor: AppColors.onFoundContainer,
                              elevation: 0,
                              shape: const StadiumBorder(),
                            ),
                          )
                        : ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ClaimVerificationScreen(
                                    item: item,
                                    controller: controller,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.lock_open_rounded, size: 20),
                            label: Text(
                              'This is mine, claim it',
                              style: AppTypography.labelLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: const StadiumBorder(),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// A finder tells the owner of a LOST report that they have the item.
  Future<void> _sendFoundNotice(BuildContext context, ReportItem item) async {
    final review = context.read<ReviewRepository?>();
    final messenger = ScaffoldMessenger.of(context);
    if (review == null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Connect to the server to message the owner.'),
        ),
      );
      return;
    }
    final note = await showNoteDialog(
      context,
      title: 'Found this item?',
      message:
          'The owner will get an alert with your name and message. Say where '
          'the item is and how to reach you.',
      hint: 'e.g. I left it at the library front desk',
      confirmLabel: 'Notify owner',
    );
    if (note == null) return;
    if (note.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Please add a short message.')),
      );
      return;
    }
    var message = 'The owner has been notified. Thank you!';
    try {
      await review.sendFoundNotice(item.id, note);
    } on ApiException catch (e) {
      message = e.message;
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Owners cannot claim their own report; found-item owners review claims.
  Widget _ownerButton(BuildContext context, ReportItem item) {
    final canReview =
        item.type == ItemReportType.found &&
        context.read<ReviewRepository?>() != null;
    return ElevatedButton.icon(
      onPressed: canReview
          ? () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => ClaimsReviewScreen(report: item),
              ),
            )
          : null,
      icon: Icon(
        canReview ? Icons.inbox_rounded : Icons.person_outline_rounded,
        size: 20,
      ),
      label: Text(
        canReview ? 'Review claims' : 'This is your report',
        style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: const StadiumBorder(),
      ),
    );
  }

  void _showFlagDialog(BuildContext context, ItemDetailsController controller) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.radiusXl),
        title: const Text('Flag Report'),
        content: const Text(
          'Do you want to flag this item report for community moderation? Our campus team reviews all reports within 12 hours.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final review = context.read<ReviewRepository?>();
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(dialogContext);
              var message = 'Item report flagged for moderation review.';
              try {
                await review?.flagReport(controller.item.id);
                controller.flagReport('Flagged by student');
              } on ApiException catch (e) {
                message = e.message;
              }
              messenger.showSnackBar(SnackBar(content: Text(message)));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Flag Report'),
          ),
        ],
      ),
    );
  }
}
