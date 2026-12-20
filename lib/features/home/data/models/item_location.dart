/// A campus location from `GET /locations` (building + area).
class ItemLocation {
  final int id;
  final String building;
  final String area;

  const ItemLocation({
    required this.id,
    required this.building,
    this.area = '',
  });

  factory ItemLocation.fromJson(Map<String, dynamic> json) => ItemLocation(
    id: json['id'] as int,
    building: json['building'] as String,
    area: json['area'] as String? ?? '',
  );

  /// What the pickers show.
  String get label => area.isEmpty ? building : '$building · $area';
}
