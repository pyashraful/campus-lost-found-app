import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_typography.dart';
import '../../data/models/home_filters.dart';

class FilterBottomSheet extends StatefulWidget {
  final HomeFilters initial;
  final List<String> buildings;
  final ValueChanged<HomeFilters> onApply;

  const FilterBottomSheet({
    super.key,
    required this.initial,
    required this.buildings,
    required this.onApply,
  });

  static Future<void> show(
    BuildContext context, {
    required HomeFilters initial,
    required List<String> buildings,
    required ValueChanged<HomeFilters> onApply,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadii.radiusTopSheet,
      ),
      builder: (context) => FilterBottomSheet(
        initial: initial,
        buildings: buildings,
        onApply: onApply,
      ),
    );
  }

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  static const _allCampus = 'All Campus';

  late DateWindow _window = widget.initial.window;
  late String _selectedLocation = widget.initial.building ?? _allCampus;
  late bool _onlyInCustody = widget.initial.custodyOnly;

  List<String> get _locations => [_allCampus, ...widget.buildings];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: AppRadii.radiusPill,
                ),
              ),
            ),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Items',
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _window = DateWindow.allTime;
                      _selectedLocation = _allCampus;
                      _onlyInCustody = false;
                    });
                  },
                  child: Text(
                    'Reset',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Date Posted Section
            Text(
              'Date Posted',
              style: AppTypography.labelMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: DateWindow.values.map((option) {
                final isSelected = _window == option;
                return ChoiceChip(
                  label: Text(option.label),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) setState(() => _window = option);
                  },
                  selectedColor: AppColors.primaryContainer,
                  labelStyle: AppTypography.labelSmall.copyWith(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : AppColors.outline,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadii.radiusPill,
                  ),
                  showCheckmark: false,
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Location Dropdown
            Text(
              'Campus Location',
              style: AppTypography.labelMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: AppRadii.radiusLg,
                border: Border.all(color: AppColors.outline),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedLocation,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.arrow_drop_down,
                    color: AppColors.textSecondary,
                  ),
                  items: _locations.map((loc) {
                    return DropdownMenuItem<String>(
                      value: loc,
                      child: Text(loc, style: AppTypography.bodyMedium),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedLocation = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Custody Switch
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Campus Custody Only',
                      style: AppTypography.labelMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Items held securely at official desk',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
                Switch.adaptive(
                  value: _onlyInCustody,
                  activeTrackColor: AppColors.primary,
                  onChanged: (val) => setState(() => _onlyInCustody = val),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Apply Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onApply(
                    HomeFilters(
                      window: _window,
                      building: _selectedLocation == _allCampus
                          ? null
                          : _selectedLocation,
                      custodyOnly: _onlyInCustody,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  'Apply Filters',
                  style: AppTypography.labelLarge.copyWith(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
