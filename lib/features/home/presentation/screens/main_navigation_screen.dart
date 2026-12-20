import 'package:flutter/material.dart';

import '../../../notifications/presentation/notifications_controller.dart';
import '../../../notifications/presentation/notifications_screen.dart';

import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../create_report/presentation/screens/create_report_screen.dart';
import '../../../my_reports/presentation/controllers/my_reports_controller.dart';
import '../../../my_reports/presentation/screens/my_reports_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../controllers/home_controller.dart';
import '../widgets/home_top_bar.dart';
import 'home_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final HomeController? homeController;

  const MainNavigationScreen({super.key, this.homeController});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<NotificationsController>().unread;
    return Scaffold(
      extendBody: true,
      appBar: _currentIndex == 0
          ? HomeTopBar(
              onNotificationTap: () => _selectTab(2),
              onProfileTap: () => _selectTab(3),
            )
          : null,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(controller: widget.homeController),
          MyReportsScreen(onCreateReport: () => _showReportItemFlow(context)),
          const NotificationsScreen(),
          ProfileScreen(onOpenMyReports: () => _selectTab(1)),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                _showReportItemFlow(context);
              },
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              shape: const StadiumBorder(),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(
                'Report Item',
                style: AppTypography.labelMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          border: Border(
            top: BorderSide(
              color: AppColors.outline.withValues(alpha: 0.6),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              offset: const Offset(0, -2),
              blurRadius: 8,
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _selectTab,
            backgroundColor: AppColors.surfaceCard,
            elevation: 0,
            indicatorColor: AppColors.primaryContainer,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.grid_view_outlined),
                selectedIcon: Icon(
                  Icons.grid_view_rounded,
                  color: AppColors.primary,
                ),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(
                  Icons.inventory_2_rounded,
                  color: AppColors.primary,
                ),
                label: 'My Reports',
              ),
              NavigationDestination(
                icon: _AlertsIcon(
                  icon: Icons.notifications_none_rounded,
                  unread: unread,
                ),
                selectedIcon: _AlertsIcon(
                  icon: Icons.notifications_rounded,
                  color: AppColors.primary,
                  unread: unread,
                ),
                label: 'Alerts',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                ),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectTab(int index) {
    // Reports/claims may have changed elsewhere (new report, new claim), so
    // refresh when opening a tab that shows them.
    if ((index == 1 || index == 3) && index != _currentIndex) {
      context.read<MyReportsController>().load();
    }
    if (index == 2 && index != _currentIndex) {
      context.read<NotificationsController>().load(quiet: true);
    }
    setState(() => _currentIndex = index);
  }

  void _showReportItemFlow(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadii.radiusTopSheet,
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.outline,
                      borderRadius: AppRadii.radiusPill,
                    ),
                  ),
                ),
                Text(
                  'Create Report',
                  style: AppTypography.headlineMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'What would you like to report today?',
                  style: AppTypography.bodyMedium,
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.lostContainer,
                      borderRadius: AppRadii.radiusMd,
                    ),
                    child: const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.lostAccent,
                    ),
                  ),
                  title: Text(
                    'I Lost an Item',
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'Publish a missing item so the campus community can help find it.',
                    style: AppTypography.bodySmall,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreateReportScreen(
                          initialType: ItemReportType.lost,
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 20, color: AppColors.outlineVariant),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.foundContainer,
                      borderRadius: AppRadii.radiusMd,
                    ),
                    child: const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppColors.foundAccent,
                    ),
                  ),
                  title: Text(
                    'I Found an Item',
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'Hand over or list an item you recovered to return it safely to its owner.',
                    style: AppTypography.bodySmall,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreateReportScreen(
                          initialType: ItemReportType.found,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Bell icon with a real unread count (hidden when there is nothing new).
class _AlertsIcon extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final int unread;

  const _AlertsIcon({required this.icon, required this.unread, this.color});

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: unread > 0,
      label: Text(unread > 99 ? '99+' : '$unread'),
      backgroundColor: AppColors.lostAccent,
      child: Icon(icon, color: color),
    );
  }
}
