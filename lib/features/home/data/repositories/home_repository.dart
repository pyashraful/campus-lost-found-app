import '../models/item_category.dart';
import '../models/item_location.dart';
import '../models/report_item.dart';

abstract class HomeRepository {
  Future<List<ReportItem>> getReports({
    ItemReportType? type,
    String? category,
    String? searchQuery,
  });

  /// Categories for the feed filter, starting with an "All" entry.
  Future<List<ItemCategory>> getCategories();

  /// Campus locations to choose from when reporting an item.
  Future<List<ItemLocation>> getLocations();

  /// Reports posted by the signed-in user.
  Future<List<ReportItem>> getMyReports();

  Future<Map<String, int>> getReportCounts();

  Future<ReportItem?> getItemById(String id);

  Future<bool> submitClaim({
    required String itemId,
    required String proofDescription,
    String? contactInfo,
  });

  Future<bool> toggleBookmark(String itemId);

  Future<ReportItem> createReport(ReportItem item);

  Future<ReportItem?> updateReportStatus(String id, ItemReportStatus status);

  Future<bool> deleteReport(String id);
}
