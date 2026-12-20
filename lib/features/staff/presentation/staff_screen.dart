import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radii.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../home/presentation/controllers/home_controller.dart';
import '../../review/data/review_repository.dart';
import '../../review/presentation/note_dialog.dart';
import '../data/staff_repository.dart';

/// Moderator / admin console.
///
/// Moderators: overview, pending claims across the campus, report moderation.
/// Admins additionally manage user accounts. The server enforces this too.
class StaffScreen extends StatelessWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.read<AuthController>().user?.isAdmin ?? false;
    final tabs = ['Overview', 'Claims', 'Reports', if (isAdmin) 'Users'];
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          backgroundColor: AppColors.surfaceCard,
          title: Text(
            isAdmin ? 'Admin console' : 'Moderator console',
            style: AppTypography.titleLarge,
          ),
          bottom: TabBar(
            isScrollable: false,
            tabs: [for (final t in tabs) Tab(text: t)],
          ),
        ),
        body: TabBarView(
          children: [
            const _OverviewTab(),
            const _ClaimsTab(),
            const _ReportsTab(),
            if (isAdmin) const _UsersTab(),
          ],
        ),
      ),
    );
  }
}

/// Loads a list once, supports pull-to-refresh, and shows errors/empty text.
mixin _Loader<T extends StatefulWidget, D> on State<T> {
  D? data;
  String? error;

  Future<D> fetch();

  Future<void> reload() async {
    try {
      final d = await fetch();
      if (!mounted) return;
      setState(() {
        data = d;
        error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => error = e.message);
    }
  }

  void toast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.error : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> act(Future<void> Function() action, String done) async {
    try {
      await action();
      if (!mounted) return;
      toast(done);
      if (mounted) context.read<HomeController>().refresh();
      await reload();
    } on ApiException catch (e) {
      if (mounted) toast(e.message, isError: true);
    }
  }

  Widget body({required Widget Function(D data) builder}) {
    final d = data;
    return RefreshIndicator(
      onRefresh: reload,
      child: d != null
          ? builder(d)
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(32),
              children: [
                const SizedBox(height: 60),
                Center(
                  child: error == null
                      ? const CircularProgressIndicator()
                      : Column(
                          children: [
                            Text(error!, textAlign: TextAlign.center),
                            TextButton(
                              onPressed: reload,
                              child: const Text('Try again'),
                            ),
                          ],
                        ),
                ),
              ],
            ),
    );
  }
}

Widget _empty(String text) => ListView(
  physics: const AlwaysScrollableScrollPhysics(),
  padding: const EdgeInsets.all(40),
  children: [
    const SizedBox(height: 40),
    Text(text, textAlign: TextAlign.center, style: AppTypography.bodyMedium),
  ],
);

BoxDecoration get _card => BoxDecoration(
  color: AppColors.surfaceCard,
  borderRadius: AppRadii.radiusXl,
  border: Border.all(color: AppColors.outline),
);

// ── Overview ────────────────────────────────────────────────────────────────
class _OverviewTab extends StatefulWidget {
  const _OverviewTab();

  @override
  State<_OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<_OverviewTab>
    with _Loader<_OverviewTab, StaffStats> {
  @override
  Future<StaffStats> fetch() => context.read<StaffRepository?>()!.stats();

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  Widget build(BuildContext context) => body(
    builder: (s) {
      final cells = <(String, int, IconData, Color)>[
        (
          'Pending claims',
          s.pendingClaims,
          Icons.inbox_rounded,
          AppColors.primary,
        ),
        (
          'Flagged reports',
          s.flaggedReports,
          Icons.flag_rounded,
          AppColors.error,
        ),
        (
          'Open reports',
          s.openReports,
          Icons.campaign_outlined,
          AppColors.lostAccent,
        ),
        (
          'Awaiting handover',
          s.matchedReports,
          Icons.handshake_outlined,
          AppColors.foundAccent,
        ),
        (
          'Resolved',
          s.resolvedReports,
          Icons.task_alt_rounded,
          AppColors.success,
        ),
        (
          'Hidden reports',
          s.hiddenReports,
          Icons.visibility_off_outlined,
          AppColors.textSecondary,
        ),
        ('Users', s.users, Icons.people_outline_rounded, AppColors.primary),
        ('Suspended', s.suspendedUsers, Icons.block_rounded, AppColors.error),
      ];
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final c in cells)
                SizedBox(
                  width: (MediaQuery.sizeOf(context).width - 44) / 2,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: _card,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(c.$3, color: c.$4),
                        const SizedBox(height: 8),
                        Text('${c.$2}', style: AppTypography.headlineLarge),
                        Text(c.$1, style: AppTypography.bodySmall),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Use the Claims tab to review pending ownership claims, and '
            'Reports to hide or restore listings.',
            style: AppTypography.bodySmall,
          ),
        ],
      );
    },
  );
}

// ── Claims queue ────────────────────────────────────────────────────────────
class _ClaimsTab extends StatefulWidget {
  const _ClaimsTab();

  @override
  State<_ClaimsTab> createState() => _ClaimsTabState();
}

class _ClaimsTabState extends State<_ClaimsTab>
    with _Loader<_ClaimsTab, List<StaffClaim>> {
  @override
  Future<List<StaffClaim>> fetch() =>
      context.read<StaffRepository?>()!.pendingClaims();

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> _review(StaffClaim claim, {required bool approve}) async {
    final note = await showNoteDialog(
      context,
      title: approve ? 'Approve ${claim.claimantName}?' : 'Decline this claim?',
      message: approve
          ? 'Tell the claimant where to collect the item.'
          : 'Optionally give a reason.',
      hint: approve ? 'e.g. Security desk, 9–5' : 'e.g. Details do not match',
      confirmLabel: approve ? 'Approve' : 'Decline',
      destructive: !approve,
    );
    if (note == null || !mounted) return;
    await act(
      () => context.read<ReviewRepository?>()!.reviewClaim(
        claim.id,
        approve: approve,
        note: note,
      ),
      approve ? 'Claim approved' : 'Claim declined',
    );
  }

  @override
  Widget build(BuildContext context) => body(
    builder: (claims) => claims.isEmpty
        ? _empty('No pending claims. Nice work!')
        : ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: claims.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final c = claims[i];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: _card,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.reportTitle,
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${c.claimantName} · '
                      '${AppFormatters.formatRelativeTime(c.createdAt)}',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Text(c.evidence, style: AppTypography.bodyMedium),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _review(c, approve: false),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.error,
                            ),
                            child: const Text('Decline'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _review(c, approve: true),
                            child: const Text('Approve'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
  );
}

// ── Reports moderation ──────────────────────────────────────────────────────
class _ReportsTab extends StatefulWidget {
  const _ReportsTab();

  @override
  State<_ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<_ReportsTab>
    with _Loader<_ReportsTab, List<StaffReport>> {
  String? _filter = 'FLAGGED'; // null = all

  @override
  Future<List<StaffReport>> fetch() =>
      context.read<StaffRepository?>()!.reports(moderation: _filter);

  @override
  void initState() {
    super.initState();
    reload();
  }

  void _setFilter(String? f) {
    setState(() {
      _filter = f;
      data = null;
    });
    reload();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Wrap(
            spacing: 8,
            children: [
              for (final f in const [
                ('Flagged', 'FLAGGED'),
                ('Hidden', 'HIDDEN'),
                ('All', null),
              ])
                ChoiceChip(
                  label: Text(f.$1),
                  selected: _filter == f.$2,
                  onSelected: (_) => _setFilter(f.$2),
                ),
            ],
          ),
        ),
        Expanded(
          child: body(
            builder: (reports) => reports.isEmpty
                ? _empty(
                    _filter == 'FLAGGED'
                        ? 'Nothing flagged. Reports other students flag will '
                              'appear here.'
                        : 'No reports here.',
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: reports.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => _reportCard(reports[i]),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _reportCard(StaffReport r) {
    final repo = context.read<StaffRepository?>()!;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            r.title,
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${r.type} · ${r.status} · by ${r.reporterName}'
            '${r.isFlagged ? ' · FLAGGED' : ''}${r.isHidden ? ' · HIDDEN' : ''}',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (!r.isHidden)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => act(
                      () => repo.moderate(r.id, 'HIDDEN'),
                      'Report hidden from the feed',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                    icon: const Icon(Icons.visibility_off_outlined, size: 18),
                    label: const Text('Hide'),
                  ),
                ),
              if (!r.isHidden && (r.isFlagged)) const SizedBox(width: 10),
              if (r.isHidden || r.isFlagged)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => act(
                      () => repo.moderate(r.id, 'APPROVED'),
                      r.isHidden ? 'Report restored' : 'Report cleared',
                    ),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: Text(r.isHidden ? 'Restore' : 'Keep (clear flag)'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Users (admin) ───────────────────────────────────────────────────────────
class _UsersTab extends StatefulWidget {
  const _UsersTab();

  @override
  State<_UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<_UsersTab>
    with _Loader<_UsersTab, List<StaffUser>> {
  final _search = TextEditingController();

  @override
  Future<List<StaffUser>> fetch() =>
      context.read<StaffRepository?>()!.users(query: _search.text);

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _confirmSuspend(StaffUser u) async {
    final suspend = !u.isSuspended;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(suspend ? 'Suspend ${u.name}?' : 'Reactivate ${u.name}?'),
        content: Text(
          suspend
              ? 'They will be signed out and unable to use the app until '
                    'reactivated.'
              : 'They will be able to sign in again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(suspend ? 'Suspend' : 'Reactivate'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await act(
      () => context.read<StaffRepository?>()!.updateUser(
        u.id,
        accountStatus: suspend ? 'SUSPENDED' : 'ACTIVE',
      ),
      suspend ? '${u.name} suspended' : '${u.name} reactivated',
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = context.read<AuthController>().user?.id;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => reload(),
            decoration: const InputDecoration(
              hintText: 'Search by name or email',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
        ),
        Expanded(
          child: body(
            builder: (users) => users.isEmpty
                ? _empty('No users match.')
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: users.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final u = users[i];
                      final self = u.id == me;
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: _card,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    u.name,
                                    style: AppTypography.titleMedium.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(u.email, style: AppTypography.bodySmall),
                                  Text(
                                    '${u.role}${u.isSuspended ? ' · SUSPENDED' : ''}',
                                    style: AppTypography.labelSmall.copyWith(
                                      color: u.isSuspended
                                          ? AppColors.error
                                          : AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!self)
                              PopupMenuButton<String>(
                                onSelected: (v) {
                                  if (v == 'suspend') {
                                    _confirmSuspend(u);
                                  } else {
                                    act(
                                      () => context
                                          .read<StaffRepository?>()!
                                          .updateUser(u.id, role: v),
                                      '${u.name} is now $v',
                                    );
                                  }
                                },
                                itemBuilder: (_) => [
                                  for (final r in const [
                                    'USER',
                                    'MODERATOR',
                                    'ADMIN',
                                  ])
                                    if (r != u.role)
                                      PopupMenuItem(
                                        value: r,
                                        child: Text('Make $r'),
                                      ),
                                  PopupMenuItem(
                                    value: 'suspend',
                                    child: Text(
                                      u.isSuspended ? 'Reactivate' : 'Suspend',
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
