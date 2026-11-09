import 'package:flutter/material.dart';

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

  Map<String, int> _counts = {'all': 28, 'lost': 12, 'found': 16};
  Map<String, int> get counts => _counts;

  Future<void> loadInitialData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _categories = await repository.getCategories();
      _counts = await repository.getReportCounts();
      await _fetchItems();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchItems() async {
    _items = await repository.getReports(
      type: _selectedType,
      category: _selectedCategory,
      searchQuery: _searchQuery,
    );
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
    _counts = await repository.getReportCounts();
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
