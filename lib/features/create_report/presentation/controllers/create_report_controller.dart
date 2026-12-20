import 'package:flutter/material.dart';

import '../../../../core/network/api_exception.dart';
import '../../../home/data/models/item_category.dart';
import '../../../home/data/models/item_location.dart';
import '../../../home/data/models/report_item.dart';
import '../../../home/data/repositories/home_repository.dart';
import '../../../home/data/repositories/mock_home_repository.dart';

class CreateReportController extends ChangeNotifier {
  final HomeRepository repository;

  CreateReportController({
    required this.repository,
    ItemReportType initialType = ItemReportType.lost,
  }) : _reportType = initialType {
    _loadOptions();
  }

  final TextEditingController titleController = TextEditingController();
  final TextEditingController detailLocationController =
      TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  // The private hint, reward and contact fields have no home in the backend;
  // they are only kept for the offline demo (see [showLocalOnlyFields]).
  final TextEditingController serialHintController = TextEditingController();
  final TextEditingController rewardController = TextEditingController();
  final TextEditingController reporterContactController =
      TextEditingController();

  /// Whether the form offers fields the server cannot store.
  bool get showLocalOnlyFields => repository is MockHomeRepository;

  List<ItemCategory> _categories = [];
  List<ItemLocation> _locations = [];

  List<String> get categoryNames => [for (final c in _categories) c.name];
  List<String> get locationLabels => [for (final l in _locations) l.label];

  bool _isLoadingOptions = true;
  bool get isLoadingOptions => _isLoadingOptions;

  String? _optionsError;
  String? get optionsError => _optionsError;

  ItemReportType _reportType;
  ItemReportType get reportType => _reportType;

  String _category = '';
  String get category => _category;

  String _locationName = '';
  String get locationName => _locationName;

  DateTime _eventDate = DateTime.now();
  DateTime get eventDate => _eventDate;

  String _custodyStatus = 'self'; // 'self' or 'security'
  String get custodyStatus => _custodyStatus;

  bool _hasReward = false;
  bool get hasReward => _hasReward;

  final List<String> _photos = [];
  List<String> get photos => List.unmodifiable(_photos);

  /// Set when the report was published but its photo could not be uploaded.
  String? _photoWarning;
  String? get photoWarning => _photoWarning;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  String? _submitError;
  String? get submitError => _submitError;

  Future<void> _loadOptions() async {
    try {
      final categories = await repository.getCategories();
      _categories = categories.where((c) => c.id != null).toList();
      _locations = await repository.getLocations();
      if (_categories.isNotEmpty) _category = _categories.first.name;
      if (_locations.isNotEmpty) _locationName = _locations.first.label;
      _optionsError = null;
    } on ApiException catch (e) {
      _optionsError = e.message;
    } finally {
      _isLoadingOptions = false;
      notifyListeners();
    }
  }

  void setReportType(ItemReportType type) {
    if (_reportType == type) return;
    _reportType = type;
    notifyListeners();
  }

  void setCategory(String category) {
    _category = category;
    notifyListeners();
  }

  void setLocation(String locationName, {String? detail}) {
    _locationName = locationName;
    if (detail != null) {
      detailLocationController.text = detail;
    }
    notifyListeners();
  }

  void setEventDate(DateTime date) {
    _eventDate = date;
    notifyListeners();
  }

  void setCustodyStatus(String status) {
    _custodyStatus = status;
    notifyListeners();
  }

  void setHasReward(bool value) {
    _hasReward = value;
    notifyListeners();
  }

  /// A report carries a single photo, so a new pick replaces the old one.
  void addPhoto(String photoUrl) {
    _photos
      ..clear()
      ..add(photoUrl);
    notifyListeners();
  }

  void removePhoto(int index) {
    if (index >= 0 && index < _photos.length) {
      _photos.removeAt(index);
      notifyListeners();
    }
  }

  /// Returns the created report, or null (see [submitError]) if the form is
  /// incomplete or the server rejected it.
  Future<ReportItem?> submitReport() async {
    _submitError = null;
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();
    if (title.length < 3) {
      _submitError = 'Enter a title of at least 3 characters.';
    } else if (description.isEmpty) {
      _submitError = 'Add a short description.';
    }
    final category = _categories.where((c) => c.name == _category).firstOrNull;
    final location = _locations
        .where((l) => l.label == _locationName)
        .firstOrNull;
    if (_submitError == null && (category == null || location == null)) {
      _submitError = _optionsError ?? 'Choose a category and a location.';
    }
    if (_submitError != null) {
      notifyListeners();
      return null;
    }

    _isSubmitting = true;
    notifyListeners();

    try {
      final isFound = _reportType == ItemReportType.found;
      final detail = detailLocationController.text.trim();
      final item = ReportItem(
        id: 'rep-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        type: _reportType,
        title: title,
        categoryName: category!.name,
        categoryId: category.id,
        description: description,
        locationName: location!.building,
        locationDetail: detail.isNotEmpty ? detail : location.area,
        locationId: location.id,
        eventDate: _eventDate,
        status: ItemReportStatus.open,
        hasReward: _hasReward,
        imageUrl: _photos.isNotEmpty ? _photos.first : null,
        custodyType: isFound
            ? (_custodyStatus == 'security' ? 'WITH_SECURITY' : 'WITH_FINDER')
            : null,
        custodyLocation: isFound
            ? (_custodyStatus == 'security'
                  ? 'Campus Security / Information Desk'
                  : 'Held with Finder')
            : null,
        custodyNote: isFound
            ? (_custodyStatus == 'security'
                  ? 'Surrendered to official desk (Library / Union)'
                  : 'Kept safely for verified campus handover')
            : null,
        reporterName: 'Ashraful M.',
        reporterRole: 'Student',
        reporterDepartment: 'Computer Science · Class of 2025',
        attributes: {
          if (serialHintController.text.trim().isNotEmpty)
            'Private Hint': serialHintController.text.trim(),
          if (reporterContactController.text.trim().isNotEmpty)
            'Contact': reporterContactController.text.trim(),
          if (_hasReward && rewardController.text.trim().isNotEmpty)
            'Reward': '\$${rewardController.text.trim()}',
        },
      );
      _photoWarning = null;
      final created = await repository.createReport(item);
      if (_photos.isNotEmpty &&
          created.imageUrl == null &&
          !showLocalOnlyFields) {
        _photoWarning =
            'Your report is published, but the photo could not be uploaded.';
      }
      return created;
    } on ApiException catch (e) {
      _submitError = e.message;
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    detailLocationController.dispose();
    descriptionController.dispose();
    serialHintController.dispose();
    rewardController.dispose();
    reporterContactController.dispose();
    super.dispose();
  }
}
