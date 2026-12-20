import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/network/api_exception.dart';
import '../../../home/data/models/report_item.dart';
import '../../../home/data/repositories/home_repository.dart';

class ItemDetailsController extends ChangeNotifier {
  final HomeRepository repository;
  ReportItem _item;

  ItemDetailsController({
    required this.repository,
    required ReportItem initialItem,
  }) : _item = initialItem {
    _isBookmarked = _item.isBookmarked;
    _isClaimed = _item.isClaimed;
  }

  ReportItem get item => _item;

  bool _isSubmittingClaim = false;
  bool get isSubmittingClaim => _isSubmittingClaim;

  bool _isClaimed = false;
  bool get isClaimed => _isClaimed;

  bool _isBookmarked = false;
  bool get isBookmarked => _isBookmarked;

  bool _isFlagged = false;
  bool get isFlagged => _isFlagged;

  String? _lastClaimMessage;
  String? get lastClaimMessage => _lastClaimMessage;

  /// Why the last claim attempt failed, for display.
  String? _claimError;
  String? get claimError => _claimError;

  Future<void> reloadItem() async {
    ReportItem? fetched;
    try {
      fetched = await repository.getItemById(_item.id);
    } on ApiException {
      return; // keep showing what we already have
    }
    if (fetched != null) {
      _item = fetched;
      _isClaimed = _item.isClaimed;
      _isBookmarked = _item.isBookmarked;
      notifyListeners();
    }
  }

  Future<bool> submitClaim({
    required String proofDescription,
    String? contactInfo,
  }) async {
    if (_isSubmittingClaim) return false;

    _isSubmittingClaim = true;
    _claimError = null;
    notifyListeners();

    try {
      final success = await repository.submitClaim(
        itemId: _item.id,
        proofDescription: proofDescription,
        contactInfo: contactInfo,
      );

      if (success) {
        _isClaimed = true;
        _item = _item.copyWith(
          isClaimed: true,
          status: ItemReportStatus.matched,
        );
        _lastClaimMessage = 'Claim submitted! The finder has been notified to review your proof.';
      }
      return success;
    } on ApiException catch (e) {
      _claimError = e.message;
      return false;
    } finally {
      _isSubmittingClaim = false;
      notifyListeners();
    }
  }

  Future<void> toggleBookmark() async {
    final newStatus = await repository.toggleBookmark(_item.id);
    _isBookmarked = newStatus;
    _item = _item.copyWith(isBookmarked: newStatus);
    notifyListeners();
  }

  void flagReport(String reason) {
    _isFlagged = true;
    notifyListeners();
  }

  Future<void> shareLink() async {
    final link = 'https://campus.reconnect.edu/items/${_item.id}';
    await Clipboard.setData(ClipboardData(text: link));
  }
}
