import 'package:flutter/material.dart';
import '../../../core/widgets/status_pill.dart';
import '../../home/data/models/report_item.dart';
import '../../home/data/repositories/home_repository.dart';

class CreateReportController extends ChangeNotifier {
  final HomeRepository repository;

  CreateReportController({
    required this.repository,
    ItemReportType initialType = ItemReportType.lost,
  }) : _reportType = initialType {
    _titleController = TextEditingController(text: 'Black JBL Flip 6 Speaker');
    _detailLocationController = TextEditingController(text: 'Near podium, rows 1-4');
    _descriptionController = TextEditingController(
      text: 'Found on desk in back row with small scuff mark on passive radiator.',
    );
  }

  late final TextEditingController _titleController;
  TextEditingController get titleController => _titleController;

  late final TextEditingController _detailLocationController;
  TextEditingController get detailLocationController => _detailLocationController;

  late final TextEditingController _descriptionController;
  TextEditingController get descriptionController => _descriptionController;

  ItemReportType _reportType;
  ItemReportType get reportType => _reportType;

  String _category = 'Electronics';
  String get category => _category;

  String _locationName = 'Academic Building 2 - Lecture Hall A';
  String get locationName => _locationName;

  DateTime _eventDate = DateTime.now();
  DateTime get eventDate => _eventDate;

  String _custodyStatus = 'self'; // 'self' or 'security'
  String get custodyStatus => _custodyStatus;

  List<String> _photos = [
    'https://lh3.googleusercontent.com/aida-public/AB6AXuAuBaEOPGrznlCEzbQjbj9m_UzqltBizk8nAciPRnB5i-ZJrhy-zE2_CxgC4F2MBGx-BJqR9Yo5xL_X6pni1Xoo9mV1iq6rmOS4q8tdpPqxHMKdqToW8qokyfiVsgY0-AvvMKKtZY-pFgPJwJP98iLEV3t-IsGY8HOzJblpJYWO9bd17FqsgEbf22Li74wSCIZnrf-XW_eKmdtsG8d6s3G5GoieZJkXR4HfxL5vb03dwIk1caYN0vKW',
  ];
  List<String> get photos => List.unmodifiable(_photos);

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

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
      _detailLocationController.text = detail;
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

  void addPhoto(String photoUrl) {
    _photos.add(photoUrl);
    notifyListeners();
  }

  void removePhoto(int index) {
    if (index >= 0 && index < _photos.length) {
      _photos.removeAt(index);
      notifyListeners();
    }
  }

  Future<ReportItem?> submitReport() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      return null;
    }

    _isSubmitting = true;
    notifyListeners();

    try {
      final newItem = ReportItem(
        id: 'rep-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        type: _reportType,
        title: title,
        categoryName: _category,
        description: _descriptionController.text.trim().isNotEmpty
            ? _descriptionController.text.trim()
            : null,
        locationName: _locationName,
        locationDetail: _detailLocationController.text.trim().isNotEmpty
            ? _detailLocationController.text.trim()
            : null,
        eventDate: _eventDate,
        status: ItemReportStatus.open,
        imageUrl: _photos.isNotEmpty ? _photos.first : null,
        custodyLocation: _custodyStatus == 'security'
            ? 'Campus Security / Information Desk'
            : 'Held with Finder',
        custodyNote: _custodyStatus == 'security'
            ? 'Surrendered to official desk (Library / Union)'
            : 'Kept safely for verified campus handover',
        reporterName: 'Ashraful M.',
        reporterRole: 'Student',
        reporterDepartment: 'Computer Science · Class of 2025',
      );

      final created = await repository.createReport(newItem);
      return created;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _detailLocationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}

