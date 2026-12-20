import 'report_item.dart';

enum DateWindow {
  allTime('All Time'),
  today('Today'),
  threeDays('Past 3 Days'),
  week('This Week');

  final String label;
  const DateWindow(this.label);

  /// Cut-off for "posted since", or null for no limit.
  DateTime? since(DateTime now) => switch (this) {
    DateWindow.allTime => null,
    DateWindow.today => DateTime(now.year, now.month, now.day),
    DateWindow.threeDays => now.subtract(const Duration(days: 3)),
    DateWindow.week => now.subtract(const Duration(days: 7)),
  };
}

/// Extra feed filters from the Filter Items sheet. They are applied on the
/// device on top of the server's type / category / search results.
class HomeFilters {
  final DateWindow window;

  /// Building name, or null for the whole campus.
  final String? building;

  /// Only items held by campus staff or security (not by the finder).
  final bool custodyOnly;

  const HomeFilters({
    this.window = DateWindow.allTime,
    this.building,
    this.custodyOnly = false,
  });

  bool get isActive =>
      window != DateWindow.allTime || building != null || custodyOnly;

  bool matches(ReportItem item, DateTime now) {
    final since = window.since(now);
    if (since != null && item.postedAt.isBefore(since)) return false;
    if (building != null && item.locationName != building) return false;
    if (custodyOnly &&
        item.custodyType != 'HANDED_TO_STAFF' &&
        item.custodyType != 'WITH_SECURITY') {
      return false;
    }
    return true;
  }
}
