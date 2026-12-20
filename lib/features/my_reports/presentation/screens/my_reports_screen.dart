import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/segmented_toggle.dart';
import '../../../../core/widgets/tab_page_header.dart';
import '../../../home/data/models/report_item.dart';
import '../../../home/presentation/controllers/home_controller.dart';
import '../../../item_details/presentation/screens/item_details_screen.dart';
import '../../data/models/item_claim.dart';
import '../../../review/data/review_repository.dart';
import '../../../review/presentation/claims_review_screen.dart';
import '../controllers/my_reports_controller.dart';
import '../widgets/claim_tile.dart';
import '../widgets/my_report_tile.dart';

/// "My Reports & Claims" tab: the user's own LOST/FOUND reports and the
/// ownership claims they filed on other people's FOUND items.
class MyReportsScreen extends StatefulWidget {
  /// Called from the empty state so the parent can open the report flow.
  final VoidCallback? onCreateReport;

  const MyReportsScreen({super.key, this.onCreateReport});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  int _tab = 0; // 0 = reports, 1 = claims

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<MyReportsController>();
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ColoredBox(
      color: AppColors.surface,
      child: Column(
        children: [
          const TabPageHeader(
            title: 'My Activity',
            subtitle: 'Track your reports and ownership claims',
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.load,
              color: AppColors.primary,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _SummaryRow(controller: controller),
                          const SizedBox(height: 20),
                          SegmentedToggle(
                            labels: [
                              'My Reports (${controller.reports.length})',
                              'My Claims (${controller.claims.length})',
                            ],
                            selectedIndex: _tab,
                            onChanged: (i) => setState(() => _tab = i),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ..._buildList(controller, bottomInset),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildList(MyReportsController controller, double bottomInset) {
    if (!controller.hasLoaded &&
        controller.error != null &&
        !controller.isLoading) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyState(
            icon: Icons.cloud_off_rounded,
            title: "Couldn't load your activity",
            message: controller.error!,
            actionLabel: 'Try again',
            onAction: controller.load,
          ),
        ),
      ];
    }
    if (!controller.hasLoaded) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ),
      ];
    }

    final padding = EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 24);

    if (_tab == 0) {
      if (controller.reports.isEmpty) {
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No reports yet',
              message: 'Lost something or found an item on campus? Post a report and it will show up here.',
              actionLabel: widget.onCreateReport != null ? 'Report Item' : null,
              onAction: widget.onCreateReport,
            ),
          ),
        ];
      }
      return [
        SliverPadding(
          padding: padding,
          sliver: SliverList.separated(
            itemCount: controller.reports.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final report = controller.reports[i];
              return MyReportTile(
                report: report,
                onTap: () => _openDetails(report),
                onAction: (action) => _onReportAction(action, report),
                canReviewClaims: context.read<ReviewRepository?>() != null,
              );
            },
          ),
        ),
      ];
    }

    if (controller.claims.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyState(
            icon: Icons.verified_user_outlined,
            title: 'No claims yet',
            message: 'When you spot your item in the feed, tap "This is mine" to file a claim. You can follow its review here.',
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: padding,
        sliver: SliverList.separated(
          itemCount: controller.claims.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final claim = controller.claims[i];
            return ClaimTile(
              claim: claim,
              onTap: () => _openDetails(claim.item),
              onWithdraw: () => _withdrawClaim(claim),
            );
          },
        ),
      ),
    ];
  }

  Future<void> _openDetails(ReportItem item) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ItemDetailsScreen(item: item)));
    if (mounted) context.read<MyReportsController>().load();
  }

  Future<void> _onReportAction(MyReportAction action, ReportItem report) async {
    final controller = context.read<MyReportsController>();
    switch (action) {
      case MyReportAction.view:
        await _openDetails(report);
      case MyReportAction.reviewClaims:
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ClaimsReviewScreen(report: report),
          ),
        );
        if (mounted) controller.load();
      case MyReportAction.markResolved:
        final ok = await controller.markResolved(report);
        _afterChange(
          ok,
          ok
              ? 'Marked as resolved'
              : (controller.lastActionError ?? 'Could not update report'),
        );
      case MyReportAction.delete:
        final confirmed = await _confirm(
          title: 'Delete this report?',
          message:
              '"${report.title}" will be removed from the campus feed. This cannot be undone.',
          confirmLabel: 'Delete',
        );
        if (!confirmed) return;
        final ok = await controller.deleteReport(report);
        _afterChange(
          ok,
          ok
              ? 'Report deleted'
              : (controller.lastActionError ?? 'Could not delete report'),
        );
    }
  }

  Future<void> _withdrawClaim(ItemClaim claim) async {
    final confirmed = await _confirm(
      title: 'Withdraw claim?',
      message:
          'Your claim on "${claim.item.title}" will be cancelled. You can file a new one later.',
      confirmLabel: 'Withdraw',
    );
    if (!confirmed || !mounted) return;
    final controller = context.read<MyReportsController>();
    final ok = await controller.withdrawClaim(claim);
    _afterChange(
      ok,
      ok
          ? 'Claim withdrawn'
          : (controller.lastActionError ?? 'Could not withdraw claim'),
    );
  }

  /// Shows feedback and refreshes the public feed so it reflects the change.
  void _afterChange(bool ok, String message) {
    if (!mounted) return;
    if (ok) context.read<HomeController>().refresh();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.radiusXl),
        title: Text(title, style: AppTypography.headlineSmall),
        content: Text(message, style: AppTypography.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
            ),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

class _SummaryRow extends StatelessWidget {
  final MyReportsController controller;

  const _SummaryRow({required this.controller});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatTile(
              icon: Icons.campaign_outlined,
              color: AppColors.lostAccent,
              background: AppColors.lostContainer,
              value: controller.activeReportCount,
              label: 'Active reports',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatTile(
              icon: Icons.hourglass_top_rounded,
              color: AppColors.primary,
              background: AppColors.primaryContainer,
              value: controller.pendingClaimCount,
              label: 'Open claims',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatTile(
              icon: Icons.task_alt_rounded,
              color: AppColors.foundAccent,
              background: AppColors.foundContainer,
              value: controller.resolvedCount,
              label: 'Resolved',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final int value;
  final String label;

  const _StatTile({
    required this.icon,
    required this.color,
    required this.background,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadii.radiusXl,
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: background,
              borderRadius: AppRadii.radiusMd,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 10),
          Text('$value', style: AppTypography.headlineLarge),
          Text(label, style: AppTypography.bodySmall),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 120),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 32, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Text(title, style: AppTypography.headlineSmall),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(0, 48),
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(
                actionLabel!,
                style: AppTypography.labelLarge.copyWith(color: Colors.white),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
