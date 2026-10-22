import '../models/item_category.dart';
import '../models/report_item.dart';
import '../../../../core/widgets/status_pill.dart';

abstract class HomeRepository {
  Future<List<ReportItem>> getReports({
    ItemReportType? type,
    String? category,
    String? searchQuery,
  });

  Future<List<ItemCategory>> getCategories();

  Future<Map<String, int>> getReportCounts();
}
