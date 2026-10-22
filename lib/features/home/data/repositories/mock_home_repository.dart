import '../models/item_category.dart';
import '../models/report_item.dart';
import 'home_repository.dart';
import '../../../../core/widgets/status_pill.dart';

class MockHomeRepository implements HomeRepository {
  final List<ReportItem> _items = [
    ReportItem(
      id: 'rep-001',
      type: ItemReportType.found,
      title: 'Blue Hydro Flask Bottle (32oz)',
      categoryName: 'Bottles',
      description: 'Durable metallic cobalt blue 32oz Hydro Flask with minor scratch on bottom rim.',
      locationName: 'Main Library, 2nd Floor Study Cubicles',
      eventDate: DateTime.now().subtract(const Duration(hours: 2)),
      status: ItemReportStatus.open,
      custodyLocation: 'At Library Desk',
      imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuC63vWiSWhjVttkhnmtuli51WEY1vmdJvjoykfdTU0w50PvZaAeJsa8flzYCndAd1AnFw2QOf6AyrWwDSTsmScDJW_HO495qV78DKtMGoe42pqu8pw1IR4mR3wxuDORqmCiww4dl4DEe6AhGLFn3vsk64yYabXQMvVIBfITFiDiayAHOIQLT9TnkZ31Ek29paYXWVgm-PWirO21BOBJLyigWtAW9XhBUWRCABv19UtR23hErswu2_55',
      reporterName: 'Campus Staff (Sarah L.)',
    ),
    ReportItem(
      id: 'rep-002',
      type: ItemReportType.lost,
      title: 'Scientific Calculator Casio fx-991EX',
      categoryName: 'Electronics',
      description: 'Casio ClassWiz calculator urgently needed for upcoming midterms.',
      locationName: 'Academic Building 2, Room 304',
      eventDate: DateTime.now().subtract(const Duration(days: 1)),
      status: ItemReportStatus.open,
      custodyNote: 'Note: Black slide cover with round NASA sticker on back.',
      isVerifiedOwner: true,
      imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuAr329jCxXNKIAJBTxTcUK_TPgnS5Gnkwqy6zCl05IDaJmts7WH9bekvhF3YgsSBdNhXTBlXwQa3ZGLmhwgnmZuM73VNszRZh6aSRpTx71FLVkX8gLXWjcS2jXGHueCCkOiY_OSKmTSX04NFxXoPUqFbyLAHXUA1pM3gEayut80CSFrymwPvx6QosfS6prEiH6OlsNs9vG0YFuvgehVUU8UzpcZI9GIBCzOgg6GgJcpGj-D3FCsvp55',
      reporterName: 'Alex M.',
    ),
    ReportItem(
      id: 'rep-003',
      type: ItemReportType.found,
      title: 'Student ID Card & Lanyard',
      categoryName: 'Cards & IDs',
      description: 'Official university navy blue student lanyard with magnetic access badge.',
      locationName: 'Central Cafeteria checkout counter',
      eventDate: DateTime.now().subtract(const Duration(hours: 4)),
      status: ItemReportStatus.matched,
      custodyLocation: 'Secured at Campus Security Office. Sensitive ID shielded.',
      alertSentToOwner: true,
      imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuBWBzgW1KFh30fbiXXD1dNsGz2UEfMcPsuCGScXzNFpgNZnSHy6rabUNb2ngBf1T1Qhgadr9NqUSDkRsTqiuJjs8RFpEL6hONIa0BkSA7S8aE_D_oYB4mLHzZpdRN8me7Z0uyh4K5Z0k2jg9Y7uWE_Z1ecIaBM2zXW8WvmolK2tq0Ty8AoLSPs1wpFDkHdinITRx1LGw6lPjdkMmnRs6UGLdLjN2PwmK6d7ONbKqeYt73jSImo-x7hq',
      reporterName: 'Officer Davis',
    ),
    ReportItem(
      id: 'rep-004',
      type: ItemReportType.lost,
      title: 'JBL Flip 6 Bluetooth Speaker (Teal)',
      categoryName: 'Electronics',
      description: 'Teal blue speaker left near the locker benches. Reward offered for return.',
      locationName: 'Student Recreation Center, Gym Locker Area',
      eventDate: DateTime.now().subtract(const Duration(hours: 3)),
      status: ItemReportStatus.open,
      custodyNote: 'Small scratch on the rubber edge, serial # ending in 4492.',
      hasReward: true,
      imageUrl: 'https://lh3.googleusercontent.com/aida/AEtjO1XnyY3q-3FcVi8zh7DfABRIANtatlzN43bSZtiYewKY5LqS6ASZSs8QU3VHqnNLBtsUYroUiMjOed2RSl-25bZQ1bj-2tHHCK4WRZcqqHyOwquvJcoxT0Z-aSATuP78upoczDDTCM-4gmHa54n1cNxtqSluwLFYsiYT1xV4fvES3zoUvkdrTp8d-CZRXxcxr6tslXgu7drr-5r8XchJCR4o-xWbQnnfY7yyV1pE4vbRzNz7Uw9NhsXIQro',
      reporterName: 'Liam Chen',
    ),
    ReportItem(
      id: 'rep-005',
      type: ItemReportType.found,
      title: 'Dorm Keys & Red Coil Keychain',
      categoryName: 'Keys',
      description: 'Set of 2 brass room keys and an electronic fob on red coiled strap.',
      locationName: 'Courtyard Benches outside North Dorms',
      eventDate: DateTime.now().subtract(const Duration(hours: 7)),
      status: ItemReportStatus.open,
      custodyLocation: 'At Dorm Reception Desk',
      reporterName: 'Marcus K.',
    ),
    ReportItem(
      id: 'rep-006',
      type: ItemReportType.found,
      title: 'Organic Chemistry 8th Edition (Wade)',
      categoryName: 'Books',
      description: 'Hardcover textbook with yellow sticky notes in chapters 4 and 5.',
      locationName: 'Student Union Lounge, 3rd Floor',
      eventDate: DateTime.now().subtract(const Duration(hours: 5)),
      status: ItemReportStatus.open,
      custodyLocation: 'At Student Help Desk',
      reporterName: 'Emily R.',
    ),
  ];

  @override
  Future<List<ReportItem>> getReports({
    ItemReportType? type,
    String? category,
    String? searchQuery,
  }) async {
    // Simulate real network delay for high-fidelity micro-interactions
    await Future.delayed(const Duration(milliseconds: 250));

    return _items.where((item) {
      if (type != null && item.type != type) {
        return false;
      }
      if (category != null &&
          category.isNotEmpty &&
          category.toLowerCase() != 'all' &&
          item.categoryName.toLowerCase() != category.toLowerCase()) {
        return false;
      }
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final query = searchQuery.toLowerCase().trim();
        final matchTitle = item.title.toLowerCase().contains(query);
        final matchDesc = item.description?.toLowerCase().contains(query) ?? false;
        final matchLoc = item.locationName.toLowerCase().contains(query);
        final matchCat = item.categoryName.toLowerCase().contains(query);
        if (!matchTitle && !matchDesc && !matchLoc && !matchCat) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Future<List<ItemCategory>> getCategories() async {
    return ItemCategory.defaultCategories;
  }

  @override
  Future<Map<String, int>> getReportCounts() async {
    // Totals reflecting active campus items matching Stitch design
    return {
      'all': 28,
      'lost': 12,
      'found': 16,
    };
  }
}
