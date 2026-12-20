import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radii.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/tab_page_header.dart';
import '../../home/data/repositories/home_repository.dart';
import '../../item_details/presentation/screens/item_details_screen.dart';
import '../../review/presentation/claims_review_screen.dart';
import '../data/notifications_repository.dart';
import 'notifications_controller.dart';

/// "Alerts" tab: claim activity on the user's reports and claims.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  Future<void> _open(BuildContext context, AppNotification n) async {
    final controller = context.read<NotificationsController>();
    controller.markRead(n);
    final id = n.reportId;
    if (id == null) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final item = await context.read<HomeRepository>().getItemById(id);
    if (item == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('This report is no longer available.')),
      );
      return;
    }
    // A new claim is for the finder to review; everything else is about the
    // item the user claimed or reported.
    final review = n.type == 'CLAIM_SUBMITTED';
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => review
            ? ClaimsReviewScreen(report: item)
            : ItemDetailsScreen(item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<NotificationsController>();
    return ColoredBox(
      color: AppColors.surface,
      child: Column(
        children: [
          TabPageHeader(
            title: 'Alerts',
            subtitle: 'Claims and handovers',
            trailing: c.unread > 0
                ? TextButton(
                    onPressed: c.markAllRead,
                    child: const Text('Mark all read'),
                  )
                : null,
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: c.load,
              child: _body(context, c),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, NotificationsController c) {
    if (!c.isAvailable) {
      return _empty(
        Icons.cloud_off_rounded,
        'Alerts need the server',
        'Sign in to the live app to receive claim and handover alerts.',
      );
    }
    if (!c.hasLoaded && c.error != null) {
      return _empty(Icons.cloud_off_rounded, "Couldn't load alerts", c.error!);
    }
    if (!c.hasLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (c.items.isEmpty) {
      return _empty(
        Icons.notifications_none_rounded,
        'No alerts yet',
        'You will be told when someone claims your found item, or when your '
            'claim is approved.',
      );
    }
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottom + 24),
      itemCount: c.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final n = c.items[i];
        return _NotificationTile(
          notification: n,
          onTap: () => _open(context, n),
        );
      },
    );
  }

  // Scrollable so pull-to-refresh also works on empty states.
  Widget _empty(IconData icon, String title, String message) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(32, 80, 32, 32),
    children: [
      Icon(icon, size: 40, color: AppColors.textSecondary),
      const SizedBox(height: 14),
      Text(
        title,
        textAlign: TextAlign.center,
        style: AppTypography.headlineSmall,
      ),
      const SizedBox(height: 6),
      Text(
        message,
        textAlign: TextAlign.center,
        style: AppTypography.bodyMedium,
      ),
    ],
  );
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final (icon, color) = switch (n.type) {
      'CLAIM_SUBMITTED' => (Icons.inbox_rounded, AppColors.primary),
      'CLAIM_APPROVED' => (Icons.check_circle_rounded, AppColors.success),
      'CLAIM_REJECTED' => (Icons.cancel_rounded, AppColors.error),
      'ITEM_FOUND_NOTICE' => (Icons.search_rounded, AppColors.primary),
      _ => (Icons.task_alt_rounded, AppColors.foundAccent),
    };
    return Semantics(
      button: true,
      container: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.radiusXl,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: n.isRead
                ? AppColors.surfaceCard
                : AppColors.primaryContainer.withValues(alpha: 0.5),
            borderRadius: AppRadii.radiusXl,
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.message,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: n.isRead
                            ? FontWeight.w400
                            : FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppFormatters.formatRelativeTime(n.createdAt),
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
