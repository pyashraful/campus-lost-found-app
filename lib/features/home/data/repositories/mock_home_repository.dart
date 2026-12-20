import '../models/item_category.dart';
import '../models/item_location.dart';
import '../models/report_item.dart';
import 'home_repository.dart';

class MockHomeRepository implements HomeRepository {
  final List<ReportItem> _items = [
    ReportItem(
      id: 'LF-84920',
      type: ItemReportType.found,
      title: 'Black JBL Flip 6 Bluetooth Speaker',
      categoryName: 'Electronics',
      description: 'Found left behind on the back row desk after CS301 lecture. It has a small scuff mark on the passive radiator and a custom paracord strap attached. Turn-on sound works.',
      locationName: 'Academic Building 2, Room 304',
      locationDetail: 'Lecture Hall West Wing · Level 3',
      eventDate: DateTime.now().subtract(const Duration(hours: 3)),
      status: ItemReportStatus.open,
      custodyLocation: 'Academic Building 2, Room 304',
      custodyNote: 'In Safe Keeping — Held by student until handover',
      imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuA9SJxCfs1pmtff1KPxqd9uVpiPzII8EmC3a5fOtPp1Fx1MsR45Zh6x8N1w56WjbZpOP0sVHcBfxK8wXLcPOrq6NQEwnfxwhuTSOlNaIdz8PrQJnzR7YQaxkURBxf1WqT1m1_1ybbiqt8qR3blYU-swQXeZKitv6XOuni83oOvQ9H7UV5o5oefq9WbhNx4a6Rl-uf4Cb3a_YXwG97vCYlxIGy5YBUspDS2f9UXzTjH3fOayNn3IvSMV',
      reporterName: 'Ashraful M.',
      reporterRole: 'Student',
      reporterDepartment: 'Computer Science · Class of 2025',
      reporterAvatar: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDBDsEj6Kx97iGO_tSuq3f2BOPFekMfFc61HG2wDdluBd8P8jVWfDeFlHt60fadXTxJJ334JoNOkBm-h4RARHOmC49Xf8X_ibppQ-7SqKI_c5qO2sTXoBTeCZJK7XtvgW6JboJRQrvNlRfBD2ClgM-ZlxtABcqt9Qq49FOYfa_yIhCkssTZhVXCPak629jgcMDEMjho58LH2SRZxkN-W92nTL-7e8Z-JD8t4P0ybJjlw3BSKTRalJlS',
      attributes: const {
        'Color': 'Midnight Black',
        'Condition': 'Good',
        'Attachment': 'Orange Paracord',
      },
    ),
    ReportItem(
      id: 'rep-001',
      type: ItemReportType.found,
      title: 'Blue Hydro Flask Bottle (32oz)',
      categoryName: 'Bottles',
      description: 'Durable metallic cobalt blue 32oz Hydro Flask with minor scratch on bottom rim.',
      locationName: 'Main Library, 2nd Floor Study Cubicles',
      locationDetail: 'Quiet Study Area · Table 14',
      eventDate: DateTime.now().subtract(const Duration(hours: 2)),
      status: ItemReportStatus.open,
      custodyLocation: 'At Library Desk',
      custodyNote: 'Held at 2nd Floor Library Desk until claim',
      imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuC63vWiSWhjVttkhnmtuli51WEY1vmdJvjoykfdTU0w50PvZaAeJsa8flzYCndAd1AnFw2QOf6AyrWwDSTsmScDJW_HO495qV78DKtMGoe42pqu8pw1IR4mR3wxuDORqmCiww4dl4DEe6AhGLFn3vsk64yYabXQMvVIBfITFiDiayAHOIQLT9TnkZ31Ek29paYXWVgm-PWirO21BOBJLyigWtAW9XhBUWRCABv19UtR23hErswu2_55',
      reporterName: 'Sarah L.',
      reporterRole: 'Campus Staff',
      reporterDepartment: 'University Library Services',
      attributes: const {
        'Color': 'Cobalt Blue',
        'Capacity': '32 oz',
        'Condition': 'Good',
      },
    ),
    ReportItem(
      id: 'rep-002',
      type: ItemReportType.lost,
      title: 'Scientific Calculator Casio fx-991EX',
      categoryName: 'Electronics',
      description:
          'Casio ClassWiz calculator urgently needed for upcoming midterms.',
      locationName: 'Academic Building 2, Room 304',
      locationDetail: 'Math Lab Wing · Ground Floor',
      eventDate: DateTime.now().subtract(const Duration(days: 1)),
      status: ItemReportStatus.open,
      custodyNote: 'Note: Black slide cover with round NASA sticker on back.',
      isVerifiedOwner: true,
      imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuAr329jCxXNKIAJBTxTcUK_TPgnS5Gnkwqy6zCl05IDaJmts7WH9bekvhF3YgsSBdNhXTBlXwQa3ZGLmhwgnmZuM73VNszRZh6aSRpTx71FLVkX8gLXWjcS2jXGHueCCkOiY_OSKmTSX04NFxXoPUqFbyLAHXUA1pM3gEayut80CSFrymwPvx6QosfS6prEiH6OlsNs9vG0YFuvgehVUU8UzpcZI9GIBCzOgg6GgJcpGj-D3FCsvp55',
      reporterName: 'Alex M.',
      reporterRole: 'Student',
      reporterDepartment: 'Mechanical Engineering · Class of 2026',
      attributes: const {
        'Model': 'fx-991EX ClassWiz',
        'Color': 'Black with White Accents',
        'Identifying Mark': 'NASA Sticker',
      },
    ),
    ReportItem(
      id: 'rep-003',
      type: ItemReportType.found,
      title: 'Student ID Card & Lanyard',
      categoryName: 'Cards & IDs',
      description: 'Official university navy blue student lanyard with magnetic access badge.',
      locationName: 'Central Cafeteria checkout counter',
      locationDetail: 'Cashier Station 2',
      eventDate: DateTime.now().subtract(const Duration(hours: 4)),
      status: ItemReportStatus.matched,
      custodyLocation: 'Campus Security Office',
      custodyNote: 'Secured at Campus Security Office. Sensitive ID shielded.',
      alertSentToOwner: true,
      imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuBWBzgW1KFh30fbiXXD1dNsGz2UEfMcPsuCGScXzNFpgNZnSHy6rabUNb2ngBf1T1Qhgadr9NqUSDkRsTqiuJjs8RFpEL6hONIa0BkSA7S8aE_D_oYB4mLHzZpdRN8me7Z0uyh4K5Z0k2jg9Y7uWE_Z1ecIaBM2zXW8WvmolK2tq0Ty8AoLSPs1wpFDkHdinITRx1LGw6lPjdkMmnRs6UGLdLjN2PwmK6d7ONbKqeYt73jSImo-x7hq',
      reporterName: 'Officer Davis',
      reporterRole: 'Campus Security',
      reporterDepartment: 'Campus Safety Division',
      attributes: const {
        'Card Type': 'Student ID',
        'Lanyard Color': 'Navy Blue',
        'Status': 'Shielded & Safe',
      },
    ),
    ReportItem(
      id: 'rep-005',
      type: ItemReportType.found,
      title: 'Dorm Keys & Red Coil Keychain',
      categoryName: 'Keys',
      description:
          'Set of 2 brass room keys and an electronic fob on red coiled strap.',
      locationName: 'Courtyard Benches outside North Dorms',
      locationDetail: 'Building B Entrance Plaza',
      eventDate: DateTime.now().subtract(const Duration(hours: 7)),
      status: ItemReportStatus.open,
      custodyLocation: 'At Dorm Reception Desk',
      custodyNote: 'Held by Resident Assistant at Desk B',
      reporterName: 'Marcus K.',
      reporterRole: 'Student',
      reporterDepartment: 'Architecture · Class of 2024',
      attributes: const {
        'Item Count': '2 Keys + 1 Fob',
        'Strap Color': 'Crimson Red',
      },
    ),
    ReportItem(
      id: 'rep-006',
      type: ItemReportType.found,
      title: 'Organic Chemistry 8th Edition (Wade)',
      categoryName: 'Books',
      description:
          'Hardcover textbook with yellow sticky notes in chapters 4 and 5.',
      locationName: 'Student Union Lounge, 3rd Floor',
      locationDetail: 'East Atrium Study Table',
      eventDate: DateTime.now().subtract(const Duration(hours: 5)),
      status: ItemReportStatus.open,
      custodyLocation: 'At Student Help Desk',
      custodyNote: 'Handed over to Student Union information booth',
      reporterName: 'Emily R.',
      reporterRole: 'Student',
      reporterDepartment: 'Biochemistry · Class of 2025',
      attributes: const {
        'Edition': '8th Edition',
        'Author': 'L.G. Wade Jr.',
        'Condition': 'Highlighted',
      },
    ),
    // More reports by the signed-in demo user (see MockProfileRepository).
    ReportItem(
      id: 'LF-84811',
      type: ItemReportType.lost,
      title: 'Grey North Face Backpack',
      categoryName: 'Bags',
      description: 'Grey Borealis backpack with a laptop sleeve and a CSE club keychain on the zipper. Left near the cafeteria charging bench.',
      locationName: 'Central Cafeteria',
      locationDetail: 'Ground Floor · Charging Bench',
      eventDate: DateTime.now().subtract(const Duration(days: 2, hours: 4)),
      status: ItemReportStatus.open,
      reporterName: 'Ashraful M.',
      reporterRole: 'Student',
      reporterDepartment: 'Computer Science · Class of 2025',
      hasReward: true,
      attributes: const {'Color': 'Heather Grey', 'Brand': 'The North Face'},
    ),
    ReportItem(
      id: 'LF-83390',
      type: ItemReportType.lost,
      title: 'AirPods Pro Charging Case',
      categoryName: 'Electronics',
      description: 'White AirPods Pro case with a small sticker on the back.',
      locationName: 'Gymnasium Locker Room',
      eventDate: DateTime.now().subtract(const Duration(days: 12)),
      status: ItemReportStatus.resolved,
      reporterName: 'Ashraful M.',
      reporterRole: 'Student',
      reporterDepartment: 'Computer Science · Class of 2025',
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
        final matchDesc =
            item.description?.toLowerCase().contains(query) ?? false;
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
  Future<List<ItemLocation>> getLocations() async {
    const names = [
      'Academic Building 2 - Lecture Hall A',
      'Academic Building 1 - Computer Labs',
      'Main Library - 2nd Floor Study Cubicles',
      'Student Center & Dining Hall',
      'Science & Engineering Complex',
      'Sports Arena & Gymnasium',
      'Central Campus Quad / Green',
      'Campus Security Office Desk',
    ];
    return [
      for (var i = 0; i < names.length; i++)
        ItemLocation(id: i + 1, building: names[i]),
    ];
  }

  @override
  Future<List<ReportItem>> getMyReports() async {
    // The demo user (see MockProfileRepository) owns these reports.
    return _items.where((r) => r.reporterName == 'Ashraful M.').toList()
      ..sort((a, b) => b.eventDate.compareTo(a.eventDate));
  }

  @override
  Future<Map<String, int>> getReportCounts() async {
    // Totals reflecting active campus items matching Stitch design
    return {'all': 28, 'lost': 12, 'found': 16};
  }

  @override
  Future<ReportItem?> getItemById(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    try {
      return _items.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> submitClaim({
    required String itemId,
    required String proofDescription,
    String? contactInfo,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _items.indexWhere((element) => element.id == itemId);
    if (index != -1) {
      _items[index] = _items[index].copyWith(
        isClaimed: true,
        status: ItemReportStatus.matched,
      );
      return true;
    }
    return false;
  }

  @override
  Future<bool> toggleBookmark(String itemId) async {
    final index = _items.indexWhere((element) => element.id == itemId);
    if (index != -1) {
      final current = _items[index].isBookmarked;
      _items[index] = _items[index].copyWith(isBookmarked: !current);
      return !current;
    }
    return false;
  }

  @override
  Future<ReportItem> createReport(ReportItem item) async {
    await Future.delayed(const Duration(milliseconds: 350));
    // A picked photo is a local file path, which the demo feed cannot show.
    final photo = item.imageUrl;
    final stored = photo != null && !photo.startsWith('http')
        ? item.copyWith(clearImage: true)
        : item;
    _items.insert(0, stored);
    return stored;
  }

  @override
  Future<ReportItem?> updateReportStatus(
    String id,
    ItemReportStatus status,
  ) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _items.indexWhere((element) => element.id == id);
    if (index == -1) return null;
    _items[index] = _items[index].copyWith(status: status);
    return _items[index];
  }

  @override
  Future<bool> deleteReport(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final before = _items.length;
    _items.removeWhere((element) => element.id == id);
    return _items.length < before;
  }
}
