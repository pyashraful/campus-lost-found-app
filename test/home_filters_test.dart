import 'package:campus_lost_found/features/home/data/models/home_filters.dart';
import 'package:campus_lost_found/features/home/data/models/report_item.dart';
import 'package:flutter_test/flutter_test.dart';

ReportItem _item({
  String building = 'Main Building',
  DateTime? posted,
  String? custody,
}) => ReportItem(
  id: '1',
  type: ItemReportType.found,
  title: 'Wallet',
  categoryName: 'Wallet',
  locationName: building,
  eventDate: DateTime(2020),
  createdAt: posted,
  status: ItemReportStatus.open,
  custodyType: custody,
);

void main() {
  final now = DateTime(2026, 12, 20, 15);

  test('no filters keeps everything', () {
    const f = HomeFilters();
    expect(f.isActive, isFalse);
    expect(f.matches(_item(posted: DateTime(2020)), now), isTrue);
  });

  test('date window uses the time the report was posted', () {
    final today = _item(posted: DateTime(2026, 12, 20, 9));
    final twoDays = _item(posted: now.subtract(const Duration(days: 2)));
    final old = _item(posted: now.subtract(const Duration(days: 30)));
    const todayOnly = HomeFilters(window: DateWindow.today);
    const threeDays = HomeFilters(window: DateWindow.threeDays);
    expect(todayOnly.matches(today, now), isTrue);
    expect(todayOnly.matches(twoDays, now), isFalse);
    expect(threeDays.matches(twoDays, now), isTrue);
    expect(threeDays.matches(old, now), isFalse);
  });

  test('building and custody filters', () {
    const library = HomeFilters(building: 'Library');
    expect(library.matches(_item(building: 'Library'), now), isTrue);
    expect(library.matches(_item(), now), isFalse);

    const custody = HomeFilters(custodyOnly: true);
    expect(custody.matches(_item(custody: 'WITH_FINDER'), now), isFalse);
    expect(custody.matches(_item(custody: 'HANDED_TO_STAFF'), now), isTrue);
    expect(custody.matches(_item(custody: 'WITH_SECURITY'), now), isTrue);
  });
}
