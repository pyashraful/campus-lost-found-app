import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/tab_page_header.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../staff/data/staff_repository.dart';
import '../../../staff/presentation/staff_screen.dart';
import '../../../auth/presentation/screens/auth_screen.dart';
import '../../../my_reports/presentation/controllers/my_reports_controller.dart';
import '../../data/models/user_profile.dart';
import '../controllers/profile_controller.dart';
import 'info_screen.dart';
import '../../../review/data/review_repository.dart';
import '../../../../core/constants/app_info.dart';
import '../widgets/edit_contact_sheet.dart';

/// True when signed in to the real server (device-only settings are hidden:
/// the server does not store them, so they would change nothing).
bool _isLive(BuildContext context) => context.read<ReviewRepository?>() != null;

void _open(BuildContext context, Widget page) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));

class ProfileScreen extends StatelessWidget {
  /// Switches the bottom navigation to the My Reports tab.
  final VoidCallback? onOpenMyReports;

  const ProfileScreen({super.key, this.onOpenMyReports});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileController>().profile;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ColoredBox(
      color: AppColors.surface,
      child: Column(
        children: [
          const TabPageHeader(title: 'Profile'),
          Expanded(
            child: profile == null
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : ListView(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 24),
                    children: [
                      _IdentityCard(
                        profile: profile,
                        onOpenMyReports: onOpenMyReports,
                      ),
                      const SizedBox(height: 24),
                      _AccountSection(
                        profile: profile,
                        showPhone: !_isLive(context),
                      ),
                      const SizedBox(height: 24),
                      if (!_isLive(context)) ...[
                        _NotificationSection(profile: profile),
                        const SizedBox(height: 24),
                      ],
                      const _SupportSection(),
                      const SizedBox(height: 24),
                      const _StaffSection(),
                      const _ServerSection(),
                      const _LogOutButton(),
                      const SizedBox(height: 16),
                      Text(
                        'Campus Reconnect · v$kAppVersion',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textTertiary,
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

// ── Identity ────────────────────────────────────────────────────────────────

class _IdentityCard extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback? onOpenMyReports;

  const _IdentityCard({required this.profile, this.onOpenMyReports});

  @override
  Widget build(BuildContext context) {
    final activity = context.watch<MyReportsController>();

    return _Card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppAvatar(imageUrl: profile.avatarUrl, size: 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            profile.name,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.headlineMedium.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (profile.isVerified) ...[
                          const SizedBox(width: 6),
                          const Tooltip(
                            message: 'Verified campus member',
                            child: Icon(
                              Icons.verified_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${profile.role} · ${profile.department}',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    _RoleChip(label: profile.role),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.outlineVariant),
          const SizedBox(height: 4),
          IntrinsicHeight(
            child: Row(
              children: [
                _Stat(
                  value: activity.reports.length,
                  label: 'Reports',
                  onTap: onOpenMyReports,
                ),
                const VerticalDivider(
                  width: 1,
                  indent: 10,
                  endIndent: 10,
                  color: AppColors.outlineVariant,
                ),
                _Stat(
                  value: activity.claims.length,
                  label: 'Claims',
                  onTap: onOpenMyReports,
                ),
                const VerticalDivider(
                  width: 1,
                  indent: 10,
                  endIndent: 10,
                  color: AppColors.outlineVariant,
                ),
                _Stat(value: activity.resolvedCount, label: 'Resolved'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String label;

  const _RoleChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: const BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: AppRadii.radiusMd,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.school_outlined,
            size: 13,
            color: AppColors.onPrimaryContainer,
          ),
          const SizedBox(width: 4),
          Text(
            'Campus $label',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final int value;
  final String label;
  final VoidCallback? onTap;

  const _Stat({required this.value, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.radiusLg,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Text('$value', style: AppTypography.headlineMedium),
              Text(label, style: AppTypography.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sections ────────────────────────────────────────────────────────────────

class _AccountSection extends StatelessWidget {
  final UserProfile profile;

  final bool showPhone;

  const _AccountSection({required this.profile, required this.showPhone});

  @override
  Widget build(BuildContext context) {
    final hasPhone = profile.phone != null && profile.phone!.isNotEmpty;

    return _Section(
      title: 'Account',
      children: [
        _Tile(
          icon: Icons.mail_outline_rounded,
          title: 'Campus email',
          subtitle: profile.email,
          trailing: profile.isVerified
              ? const _TrailingBadge(
                  label: 'Verified',
                  color: AppColors.success,
                )
              : null,
        ),
        _Tile(
          icon: Icons.badge_outlined,
          title: 'Student ID',
          subtitle: profile.studentId,
        ),
        if (showPhone)
          _Tile(
            icon: Icons.phone_outlined,
            title: 'Phone',
            subtitle: hasPhone
                ? '${profile.phone}${profile.sharePhoneWithClaimants ? ' · shared with claimants' : ' · private'}'
                : 'Not added',
            trailing: const Icon(
              Icons.edit_outlined,
              size: 20,
              color: AppColors.textSecondary,
            ),
            onTap: () => _editContact(context, profile),
          ),
        _Tile(
          icon: Icons.calendar_today_outlined,
          title: 'Member since',
          subtitle: DateFormat('MMMM yyyy').format(profile.memberSince),
        ),
      ],
    );
  }

  Future<void> _editContact(BuildContext context, UserProfile profile) async {
    final updated = await showEditContactSheet(context, profile);
    if (updated == null || !context.mounted) return;
    final ok = await context.read<ProfileController>().update((_) => updated);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok ? 'Contact details saved' : 'Could not save changes',
          ),
        ),
      );
  }
}

class _NotificationSection extends StatelessWidget {
  final UserProfile profile;

  const _NotificationSection({required this.profile});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<ProfileController>();

    return _Section(
      title: 'Notifications & privacy',
      children: [
        _SwitchTile(
          icon: Icons.notifications_active_outlined,
          title: 'Match alerts',
          subtitle: 'When a found item looks like something you reported lost',
          value: profile.matchAlerts,
          onChanged: (v) =>
              controller.update((p) => p.copyWith(matchAlerts: v)),
        ),
        _SwitchTile(
          icon: Icons.fact_check_outlined,
          title: 'Claim updates',
          subtitle: 'Review results and handover reminders',
          value: profile.claimUpdates,
          onChanged: (v) =>
              controller.update((p) => p.copyWith(claimUpdates: v)),
        ),
        _SwitchTile(
          icon: Icons.person_search_outlined,
          title: 'Show my name on reports',
          subtitle: 'Off shows "Campus Member" instead',
          value: profile.showNameOnReports,
          onChanged: (v) =>
              controller.update((p) => p.copyWith(showNameOnReports: v)),
        ),
      ],
    );
  }
}

class _SupportSection extends StatelessWidget {
  const _SupportSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Support',
      children: [
        _Tile(
          icon: Icons.help_outline_rounded,
          title: 'Help & FAQ',
          trailing: const _Chevron(),
          onTap: () => _open(
            context,
            const InfoScreen(
              title: 'Help & FAQ',
              intro: 'Quick answers about reporting, claiming and getting items back.',
              sections: helpSections,
            ),
          ),
        ),
        _Tile(
          icon: Icons.shield_outlined,
          title: 'Privacy & data',
          trailing: const _Chevron(),
          onTap: () => _open(
            context,
            const InfoScreen(
              title: 'Privacy & data',
              intro: 'What the app keeps and who can see it.',
              sections: privacySections,
            ),
          ),
        ),
        _Tile(
          icon: Icons.info_outline_rounded,
          title: 'About Campus Reconnect',
          trailing: const _Chevron(),
          onTap: () => showAboutDialog(
            context: context,
            applicationName: 'Campus Reconnect',
            applicationVersion: kAppVersion,
            applicationLegalese: 'Official campus lost & found network',
          ),
        ),
      ],
    );
  }
}

/// Shows whether the app can reach the backend, so "is it really connected?"
/// has a visible answer. Hidden in the offline demo (no server involved).
class _ServerSection extends StatefulWidget {
  const _ServerSection();

  @override
  State<_ServerSection> createState() => _ServerSectionState();
}

class _ServerSectionState extends State<_ServerSection> {
  ApiClient? _api;
  Future<bool>? _check;

  @override
  void initState() {
    super.initState();
    try {
      _api = context.read<ApiClient>();
    } catch (_) {
      _api = null;
    }
    _recheck();
  }

  void _recheck() {
    final api = _api;
    if (api == null) return;
    setState(() {
      _check = api
          .get('/health')
          .then((json) => json is Map && json['status'] == 'ok')
          .catchError((_) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final api = _api;
    if (api == null) return const SizedBox.shrink();
    final host = Uri.parse(api.baseUrl).host;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: _Section(
        title: 'Server',
        children: [
          FutureBuilder<bool>(
            future: _check,
            builder: (context, snapshot) {
              final done = snapshot.connectionState == ConnectionState.done;
              final ok = done && snapshot.data == true;
              return _Tile(
                icon: ok ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                title: !done
                    ? 'Checking connection…'
                    : ok
                    ? 'Connected to server'
                    : 'Cannot reach server',
                subtitle: host,
                trailing: const Icon(Icons.refresh_rounded, size: 20),
                onTap: _recheck,
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Entry to the moderator/admin console; only shown to staff accounts.
class _StaffSection extends StatelessWidget {
  const _StaffSection();

  @override
  Widget build(BuildContext context) {
    AuthController? auth;
    try {
      auth = context.watch<AuthController>();
    } catch (_) {
      return const SizedBox.shrink();
    }
    final user = auth.user;
    if (user == null ||
        !user.isStaff ||
        context.read<StaffRepository?>() == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: _Section(
        title: user.isAdmin ? 'Administration' : 'Moderation',
        children: [
          _Tile(
            icon: Icons.admin_panel_settings_outlined,
            title: user.isAdmin ? 'Admin console' : 'Moderator console',
            subtitle: user.isAdmin
                ? 'Claims, reports and user accounts'
                : 'Claims and reported listings',
            trailing: const _Chevron(),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const StaffScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogOutButton extends StatelessWidget {
  const _LogOutButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: FilledButton.icon(
        onPressed: () => _logOut(context),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFFFEAEA),
          foregroundColor: AppColors.error,
          shape: const StadiumBorder(),
        ),
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: Text(
          'Log out',
          style: AppTypography.labelLarge.copyWith(color: AppColors.error),
        ),
      ),
    );
  }

  Future<void> _logOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.radiusXl),
        title: Text('Log out?', style: AppTypography.headlineSmall),
        content: Text(
          'You\'ll need your campus email and password to sign back in.',
          style: AppTypography.bodyMedium,
        ),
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
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    AuthController? auth;
    try {
      auth = context.read<AuthController>();
    } on ProviderNotFoundException {
      auth = null; // offline demo mode has no real session
    }
    if (auth != null) {
      // The auth gate shows the login screen once the session ends.
      await auth.logout();
      return;
    }
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (_) => false,
    );
  }
}

// ── Building blocks ─────────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _Card({required this.child, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadii.radiusXl,
        border: Border.all(color: AppColors.outline),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: AppTypography.labelSmall.copyWith(
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        _Card(
          child: ClipRRect(
            borderRadius: AppRadii.radiusXl,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 64,
                      color: AppColors.outlineVariant,
                    ),
                  children[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              _TileIcon(icon: icon),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.labelLarge),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: AppTypography.bodySmall),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          child: Row(
            children: [
              _TileIcon(icon: icon),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.labelLarge),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTypography.bodySmall),
                  ],
                ),
              ),
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeTrackColor: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TileIcon extends StatelessWidget {
  final IconData icon;

  const _TileIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: AppRadii.radiusMd,
      ),
      child: Icon(icon, size: 20, color: AppColors.textPrimary),
    );
  }
}

class _TrailingBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _TrailingBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check_circle_rounded, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.labelSmall.copyWith(color: color)),
      ],
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.chevron_right_rounded,
      color: AppColors.textSecondary,
    );
  }
}
