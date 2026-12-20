import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/local_store.dart';
import '../models/item_category.dart';
import '../models/item_location.dart';
import '../models/report_item.dart';
import 'home_repository.dart';

/// [HomeRepository] backed by the FastAPI server.
///
/// Things the backend has no concept of are handled on the device:
/// bookmarks (kept in [LocalStore], per user).
class ApiHomeRepository implements HomeRepository {
  final ApiClient api;
  final LocalStore store;
  final String userId;

  ApiHomeRepository({
    required this.api,
    required this.store,
    required this.userId,
  }) : _bookmarks = store.bookmarks(userId);

  final Set<String> _bookmarks;
  List<ItemCategory>? _categories;
  List<ItemLocation>? _locations;
  Set<String>? _claimedReportIds;

  static const _pageSize = 100;

  // ---- reference data ----------------------------------------------------

  Future<List<ItemCategory>> _loadCategories() async {
    if (_categories != null) return _categories!;
    final json = await api.get('/categories') as List<dynamic>;
    return _categories = [
      for (final c in json.cast<Map<String, dynamic>>())
        ItemCategory(
          id: c['id'] as int,
          name: c['name'] as String,
          icon: ItemCategory.iconFor(c['name'] as String),
        ),
    ];
  }

  @override
  Future<List<ItemCategory>> getCategories() async {
    final categories = await _loadCategories();
    return [const ItemCategory(id: null, name: 'All'), ...categories];
  }

  @override
  Future<List<ItemLocation>> getLocations() async {
    if (_locations != null) return _locations!;
    final json = await api.get('/locations') as List<dynamic>;
    return _locations = [
      for (final l in json.cast<Map<String, dynamic>>())
        ItemLocation.fromJson(l),
    ];
  }

  // ---- reports -----------------------------------------------------------

  Future<Set<String>> _claimedIds() async {
    if (_claimedReportIds != null) return _claimedReportIds!;
    final json = await api.get('/claims/mine') as List<dynamic>;
    return _claimedReportIds = {
      for (final c in json.cast<Map<String, dynamic>>())
        if (c['status'] == 'PENDING' || c['status'] == 'APPROVED')
          c['report_id'].toString(),
    };
  }

  ReportItem _map(Map<String, dynamic> json, {Set<String>? claimed}) {
    final id = json['id'].toString();
    return ReportItem.fromApi(
      json,
      resolveMedia: api.mediaUrl,
      isClaimed: claimed?.contains(id) ?? false,
      isBookmarked: _bookmarks.contains(id),
    );
  }

  @override
  Future<List<ReportItem>> getReports({
    ItemReportType? type,
    String? category,
    String? searchQuery,
  }) async {
    int? categoryId;
    if (category != null && category != 'All') {
      final categories = await _loadCategories();
      categoryId = categories
          .where((c) => c.name == category)
          .map((c) => c.id)
          .firstOrNull;
    }
    final query = searchQuery?.trim();
    final json = await api.get(
      '/reports',
      query: {
        'type': type == null
            ? null
            : (type == ItemReportType.lost ? 'LOST' : 'FOUND'),
        'category_id': categoryId,
        'q': (query == null || query.isEmpty) ? null : query,
        'page_size': _pageSize,
      },
    ) as Map<String, dynamic>;
    final claimed = await _claimedIds();
    return [
      for (final r in (json['items'] as List).cast<Map<String, dynamic>>())
        _map(r, claimed: claimed),
    ];
  }

  @override
  Future<List<ReportItem>> getMyReports() async {
    final json = await api.get(
      '/reports',
      query: {'mine': true, 'page_size': _pageSize},
    ) as Map<String, dynamic>;
    // Closed reports are what "delete" does here; keep them out of the list.
    return [
      for (final r in (json['items'] as List).cast<Map<String, dynamic>>())
        if (r['status'] != 'CLOSED') _map(r),
    ];
  }

  @override
  Future<Map<String, int>> getReportCounts() async {
    Future<int> total(String? type) async {
      final json = await api.get(
        '/reports',
        query: {'type': type, 'page_size': 1},
      ) as Map<String, dynamic>;
      return json['total'] as int;
    }

    final results = await Future.wait([
      total(null),
      total('LOST'),
      total('FOUND'),
    ]);
    return {'all': results[0], 'lost': results[1], 'found': results[2]};
  }

  @override
  Future<ReportItem?> getItemById(String id) async {
    try {
      final json = await api.get('/reports/$id') as Map<String, dynamic>;
      return _map(json, claimed: await _claimedIds());
    } on ApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  @override
  Future<bool> submitClaim({
    required String itemId,
    required String proofDescription,
    String? contactInfo,
  }) async {
    // The backend keeps one private evidence field; the contact line rides
    // along with it so only the report owner/staff can see it.
    final contact = contactInfo?.trim() ?? '';
    final evidence = contact.isEmpty
        ? proofDescription
        : '$proofDescription\n\nContact: $contact';
    await api.post(
      '/reports/$itemId/claims',
      body: {'evidence_text': evidence},
    );
    _claimedReportIds?.add(itemId);
    return true;
  }

  @override
  Future<bool> toggleBookmark(String itemId) async {
    final nowBookmarked = _bookmarks.add(itemId);
    if (!nowBookmarked) _bookmarks.remove(itemId);
    await store.saveBookmarks(userId, _bookmarks);
    return nowBookmarked;
  }

  @override
  Future<ReportItem> createReport(ReportItem item) async {
    final categoryId = item.categoryId;
    final locationId = item.locationId;
    if (categoryId == null || locationId == null) {
      throw const ApiException(message: 'Choose a category and a location.');
    }
    final json = await api.post(
      '/reports',
      body: {
        'type': item.type == ItemReportType.lost ? 'LOST' : 'FOUND',
        'title': item.title,
        'description': item.description ?? '',
        'category_id': categoryId,
        'location_id': locationId,
        'event_date': item.eventDate.toIso8601String().substring(0, 10),
        if (item.type == ItemReportType.found && item.custodyType != null)
          'custody_type': item.custodyType,
      },
    ) as Map<String, dynamic>;

    // A picked photo arrives as a local file path. The report already
    // exists at this point, so a failed upload must not fail the whole call
    // (a retry would publish a duplicate); the report just has no photo.
    final photo = item.imageUrl;
    if (photo != null && !photo.startsWith('http')) {
      try {
        final withImage = await api.postFile(
          '/reports/${json['id']}/image',
          field: 'image',
          filePath: photo,
        ) as Map<String, dynamic>;
        return _map(withImage);
      } on ApiException {
        return _map(json);
      }
    }
    return _map(json);
  }

  @override
  Future<ReportItem?> updateReportStatus(
    String id,
    ItemReportStatus status,
  ) async {
    final target = status.name.toUpperCase();
    Future<Map<String, dynamic>> patch(String s) async =>
        await api.patch('/reports/$id/status', body: {'status': s})
            as Map<String, dynamic>;

    try {
      return _map(await patch(target));
    } on ApiException catch (e) {
      // The server only allows OPEN -> MATCHED -> RESOLVED. An owner marking
      // their own open report as resolved passes through MATCHED.
      if (status == ItemReportStatus.resolved && e.statusCode == 422) {
        await patch('MATCHED');
        return _map(await patch('RESOLVED'));
      }
      rethrow;
    }
  }

  /// The server has no hard delete (history must survive for claims), so a
  /// "deleted" report is closed, which removes it from the public feed.
  @override
  Future<bool> deleteReport(String id) async {
    await api.patch('/reports/$id/status', body: {'status': 'CLOSED'});
    return true;
  }
}
