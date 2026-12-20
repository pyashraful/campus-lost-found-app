import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radii.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/network/api_exception.dart';
import '../../home/data/models/report_item.dart';
import '../../home/presentation/controllers/home_controller.dart';
import '../data/review_repository.dart';
import 'note_dialog.dart';

/// The finder's view of a FOUND report: who claimed it, their proof, and the
/// approve → pickup note → handover steps.
class ClaimsReviewScreen extends StatefulWidget {
  final ReportItem report;

  const ClaimsReviewScreen({super.key, required this.report});

  @override
  State<ClaimsReviewScreen> createState() => _ClaimsReviewScreenState();
}

class _ClaimsReviewScreenState extends State<ClaimsReviewScreen> {
  late final ReviewRepository _repo = context.read<ReviewRepository?>()!;
  late ItemReportStatus _status = widget.report.status;

  List<ReceivedClaim>? _claims;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final claims = await _repo.claimsFor(widget.report.id);
      if (!mounted) return;
      setState(() {
        _claims = claims;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  void _toast(String message, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? AppColors.error : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      _toast(success);
      context.read<HomeController>().refresh();
      await _load();
    } on ApiException catch (e) {
      if (mounted) _toast(e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _approve(ReceivedClaim claim) async {
    final note = await showNoteDialog(
      context,
      title: 'Approve ${claim.claimantName}?',
      message:
          'Tell them where and when to collect the item. They will see this '
          'in the app. Other pending claims are declined automatically.',
      hint: 'e.g. Library desk, weekdays 9–5. Bring your student ID.',
      confirmLabel: 'Approve',
    );
    if (note == null) return;
    await _run(() async {
      await _repo.reviewClaim(claim.id, approve: true, note: note);
      _status = ItemReportStatus.matched;
    }, 'Claim approved. ${claim.claimantName} has been notified.');
  }

  Future<void> _reject(ReceivedClaim claim) async {
    final note = await showNoteDialog(
      context,
      title: 'Decline this claim?',
      message: 'Optionally say why, so they know what to fix.',
      hint: 'e.g. The colour you described does not match.',
      confirmLabel: 'Decline',
      destructive: true,
    );
    if (note == null) return;
    await _run(
      () => _repo.reviewClaim(claim.id, approve: false, note: note),
      'Claim declined.',
    );
  }

  Future<void> _handover(ReceivedClaim claim) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: Text('Item handed over?', style: AppTypography.headlineSmall),
        content: Text(
          'Confirm only after ${claim.claimantName} has collected the item. '
          'This closes the report as resolved.',
          style: AppTypography.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Not yet'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Yes, handed over'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _run(() async {
      await _repo.handover(widget.report.id, claim.id);
      _status = ItemReportStatus.resolved;
    }, 'Marked as handed over. Thank you for returning it!');
  }

  @override
  Widget build(BuildContext context) {
    final claims = _claims;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceCard,
        title: Text('Claims', style: AppTypography.titleLarge),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              widget.report.title,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Check each person\'s proof carefully. Approve only someone who '
              'describes details only the owner would know.',
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: 16),
            if (_error != null && claims == null)
              _Message(
                icon: Icons.cloud_off_rounded,
                text: _error!,
                action: TextButton(
                  onPressed: _load,
                  child: const Text('Try again'),
                ),
              )
            else if (claims == null)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (claims.isEmpty)
              const _Message(
                icon: Icons.hourglass_empty_rounded,
                text:
                    'No claims yet. You will get a notification when someone '
                    'claims this item.',
              )
            else
              for (final claim in claims) ...[
                _ClaimCard(
                  claim: claim,
                  busy: _busy,
                  canHandover:
                      claim.isApproved && _status == ItemReportStatus.matched,
                  resolved:
                      claim.isApproved && _status == ItemReportStatus.resolved,
                  onApprove: () => _approve(claim),
                  onReject: () => _reject(claim),
                  onHandover: () => _handover(claim),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}

class _ClaimCard extends StatelessWidget {
  final ReceivedClaim claim;
  final bool busy;
  final bool canHandover;
  final bool resolved;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onHandover;

  const _ClaimCard({
    required this.claim,
    required this.busy,
    required this.canHandover,
    required this.resolved,
    required this.onApprove,
    required this.onReject,
    required this.onHandover,
  });

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (claim.status) {
      'PENDING' => ('Needs review', AppColors.primary),
      'APPROVED' => (resolved ? 'Handed over' : 'Approved', AppColors.success),
      'REJECTED' => ('Declined', AppColors.error),
      _ => ('Withdrawn', AppColors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadii.radiusXl,
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  claim.claimantName,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: AppRadii.radiusPill,
                ),
                child: Text(
                  label,
                  style: AppTypography.labelSmall.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text('Their proof', style: AppTypography.labelSmall),
          const SizedBox(height: 4),
          Text(claim.evidence, style: AppTypography.bodyMedium),
          if (claim.note != null && claim.note!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Your note', style: AppTypography.labelSmall),
            const SizedBox(height: 4),
            Text(claim.note!, style: AppTypography.bodyMedium),
          ],
          if (claim.isPending) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: busy ? null : onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                    child: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: busy ? null : onApprove,
                    child: const Text('Approve'),
                  ),
                ),
              ],
            ),
          ],
          if (canHandover) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: busy ? null : onHandover,
                icon: const Icon(Icons.task_alt_rounded, size: 18),
                label: const Text('Mark as handed over'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? action;

  const _Message({required this.icon, required this.text, this.action});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      children: [
        Icon(icon, size: 36, color: AppColors.textSecondary),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium,
        ),
        if (action != null) action!,
      ],
    ),
  );
}
