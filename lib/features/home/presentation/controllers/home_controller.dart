import 'package:flutter/material.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/home_filters.dart';
import '../../data/models/item_category.dart';
import '../../data/models/report_item.dart';
import '../../data/repositories/home_repository.dart';

class HomeController extends ChangeNotifier {
  final HomeRepository repository;

  HomeController({required this.repository}) {
    loadInitialData();
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<ReportItem> _items = [];
  List<ReportItem> get items => _items;

  List<ItemCategory> _categories = [];
  List<ItemCategory> get categories => _categories;

  ItemReportType? _selectedType;
  ItemReportType? get selectedType => _selectedType;

  String _selectedCategory = 'All';
  String get selectedCategory => _selectedCategory;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  Map<String, int> _counts = {'all': 0, 'lost': 0, 'found': 0};
  Map<String, int> get counts => _counts;

  HomeFilters _filters = const HomeFilters();
  HomeFilters get filters => _filters;

  List<String> _buildings = const [];

  /// Campus buildings offered by the Filter Items sheet.
  List<String> get buildings => _buildings;

  String? _error;

  /// Why the feed could not be loaded (null when the last load worked).
  String? get error => _error;

  Future<void> loadInitialData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _categories = await repository.getCategories();
      _counts = await repository.getReportCounts();
      await _loadBuildings();
      await _fetchItems();
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reloads the feed for the current filters, keeping the old list and
  /// recording [error] if the request fails.
  Future<void> _fetchItems() async {
    try {
      final fetched = await repository.getReports(
        type: _selectedType,
        category: _selectedCategory,
        searchQuery: _searchQuery,
      );
      final now = DateTime.now();
      _items = _filters.isActive
          ? [
              for (final item in fetched)
                if (_filters.matches(item, now)) item,
            ]
          : fetched;
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    }
  }

  Future<void> _loadBuildings() async {
    try {
      final locations = await repository.getLocations();
      _buildings = {for (final l in locations) l.building}.toList()..sort();
    } on ApiException {
      _buildings = const [];
    }
  }

  Future<void> setFilters(HomeFilters filters) async {
    _filters = filters;
    _isLoading = true;
    notifyListeners();

    await _fetchItems();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setType(ItemReportType? type) async {
    if (_selectedType == type) return;
    _selectedType = type;
    _isLoading = true;
    notifyListeners();

    await _fetchItems();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setCategory(String category) async {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _isLoading = true;
    notifyListeners();

    await _fetchItems();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setSearchQuery(String query) async {
    _searchQuery = query;
    _isLoading = true;
    notifyListeners();

    await _fetchItems();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    await _fetchItems();
    try {
      _counts = await repository.getReportCounts();
    } on ApiException catch (e) {
      _error = e.message;
    }
    notifyListeners();
  }

  void updateItem(ReportItem updatedItem) {
    final index = _items.indexWhere((element) => element.id == updatedItem.id);
    if (index != -1) {
      _items[index] = updatedItem;
      notifyListeners();
    }
  }

  void addReport(ReportItem newItem) {
    _items.insert(0, newItem);
    final countKey = newItem.type == ItemReportType.lost ? 'lost' : 'found';
    _counts[countKey] = (_counts[countKey] ?? 0) + 1;
    _counts['all'] = (_counts['all'] ?? 0) + 1;
    notifyListeners();
  }
}
