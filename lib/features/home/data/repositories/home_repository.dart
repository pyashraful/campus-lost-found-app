import '../models/item_category.dart';
import '../models/report_item.dart';

abstract class HomeRepository {
  Future<List<ReportItem>> getReports({
    ItemReportType? type,
    String? category,
    String? searchQuery,
  });

  Future<List<ItemCategory>> getCategories();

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
