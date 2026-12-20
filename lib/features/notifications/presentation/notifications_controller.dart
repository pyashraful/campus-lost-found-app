import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/notifications_repository.dart';

/// Notification list + unread badge. Without a repository (offline demo) it
/// stays empty and never touches the network.
class NotificationsController extends ChangeNotifier {
  final NotificationsRepository? repository;
  final Duration pollEvery;
  Timer? _timer;

  List<AppNotification> _items = const [];
  List<AppNotification> get items => _items;

  int _unread = 0;
  int get unread => _unread;

  bool _loading = false;
  bool get isLoading => _loading;

  bool _loaded = false;
  bool get hasLoaded => _loaded;

  String? _error;
  String? get error => _error;

  bool _disposed = false;

  NotificationsController({
    this.repository,
    this.pollEvery = const Duration(seconds: 60),
  }) {
    if (repository != null) {
      load();
      _timer = Timer.periodic(pollEvery, (_) => load(quiet: true));
    }
  }

  bool get isAvailable => repository != null;

  Future<void> load({bool quiet = false}) async {
    final repo = repository;
    if (repo == null || _loading) return;
    _loading = true;
    if (!quiet) {
      _error = null;
      notifyListeners();
    }
    try {
      final page = await repo.load();
      _items = page.items;
      _unread = page.unread;
      _loaded = true;
      _error = null;
    } on ApiException catch (e) {
      if (!quiet) _error = e.message;
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> markRead(AppNotification n) async {
    final repo = repository;
    if (repo == null || n.isRead) return;
    _items = [for (final i in _items) i.id == n.id ? i.asRead() : i];
    _unread = (_unread - 1).clamp(0, 1 << 30);
    notifyListeners();
    try {
      await repo.markRead(n.id);
    } on ApiException {
      // The next refresh restores the real state.
    }
  }

  Future<void> markAllRead() async {
    final repo = repository;
    if (repo == null || _unread == 0) return;
    _items = [for (final i in _items) i.asRead()];
    _unread = 0;
    notifyListeners();
    try {
      await repo.markAllRead();
    } on ApiException {
      await load(quiet: true);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
