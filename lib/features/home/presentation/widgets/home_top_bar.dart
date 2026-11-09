import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';

class HomeTopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const HomeTopBar({super.key, this.onNotificationTap, this.onProfileTap});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.90),
            border: Border(
              bottom: BorderSide(
                color: AppColors.outline.withValues(alpha: 0.5),
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 56,
                child: Row(
                  children: [
                    Text(
                      'Home',
                      style: AppTypography.headlineMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const Spacer(),
                    // Notification Button with unread indicator
                    IconButton(
                      icon: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(
                            Icons.notifications_none_rounded,
                            size: 24,
                            color: AppColors.textSecondary,
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: AppColors.lostAccent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.surface,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      onPressed:
                          onNotificationTap ??
                          () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Notifications (2 new updates)'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                    ),
                    const SizedBox(width: 4),
                    // Profile Avatar
                    AppAvatar(
                      size: 32,
                      imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDGpkgXIt2Xuz8jWz4v3ggk85L3P71HiwHxtOxi-ERBpQJS4zzaRclH26nufBc1eVam-IoBB5Qlu8bwQmWOpOA1Ui-_TYypKKqmt-1hBsSljV4jaUeR5XXiIxJEE2A6Nqmgtdmk4mALFMpKTmFBuQRcjpD0lGBIY1yp6zYS6nEqJBxLAKVsIoUVhul6KGlyBdm_7rcaOli-JUppkvMoJr4j_QrFoxwpmrK4un2_0TyJ2WrlE76kOeQ0',
                      onTap:
                          onProfileTap ??
                          () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Signed in as Alex (Student ID: #21049)',
                                ),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
