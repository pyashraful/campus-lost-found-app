import 'package:flutter/foundation.dart';

import '../../../../core/network/api_exception.dart';
import '../../../home/data/models/report_item.dart';
import '../../../home/data/repositories/home_repository.dart';
import '../../data/models/item_claim.dart';
import '../../data/repositories/claims_repository.dart';

/// Reports the signed-in user posted and claims they filed.
class MyReportsController extends ChangeNotifier {
  final HomeRepository homeRepository;
  final ClaimsRepository claimsRepository;

  MyReportsController({
    required this.homeRepository,
    required this.claimsRepository,
  }) {
    load();
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;

  /// Why the last load failed (null when it succeeded).
  String? get error => _error;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  List<ReportItem> _reports = [];
  List<ReportItem> get reports => _reports;

  List<ItemClaim> _claims = [];
  List<ItemClaim> get claims => _claims;

  int get activeReportCount => _reports
      .where(
        (r) =>
            r.status == ItemReportStatus.open ||
            r.status == ItemReportStatus.matched,
      )
      .length;

  int get pendingClaimCount => _claims
      .where(
        (c) =>
            c.status == ClaimStatus.underReview ||
            c.status == ClaimStatus.approved,
      )
      .length;

  /// Own reports that were resolved plus claims that ended in a handover.
  int get resolvedCount =>
      _reports.where((r) => r.status == ItemReportStatus.resolved).length +
      _claims.where((c) => c.status == ClaimStatus.returned).length;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _reports = await homeRepository.getMyReports();
      _claims = await claimsRepository.getMyClaims();
      _hasLoaded = true;
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Message from the last failed action (resolve / delete / withdraw).
  String? lastActionError;

  Future<bool> _attempt(Future<bool> Function() action) async {
    lastActionError = null;
    try {
      return await action();
    } on ApiException catch (e) {
      lastActionError = e.message;
      return false;
    }
  }

  Future<bool> markResolved(ReportItem report) => _attempt(() async {
    final updated = await homeRepository.updateReportStatus(
      report.id,
      ItemReportStatus.resolved,
    );
    if (updated == null) return false;
    _reports = [for (final r in _reports) r.id == report.id ? updated : r];
    notifyListeners();
    return true;
  });

  Future<bool> deleteReport(ReportItem report) => _attempt(() async {
    final ok = await homeRepository.deleteReport(report.id);
    if (ok) {
      _reports = _reports.where((r) => r.id != report.id).toList();
      notifyListeners();
    }
    return ok;
  });

  Future<bool> withdrawClaim(ItemClaim claim) => _attempt(() async {
    final ok = await claimsRepository.withdrawClaim(claim.id);
    if (ok) {
      _claims = _claims.where((c) => c.id != claim.id).toList();
      notifyListeners();
    }
    return ok;
  });
}
