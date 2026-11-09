import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_typography.dart';

class CategoryOption {
  final String name;
  final IconData icon;

  const CategoryOption(this.name, this.icon);
}

const List<CategoryOption> kCampusCategories = [
  CategoryOption('Electronics', Icons.headphones_outlined),
  CategoryOption('Wallets & Cards', Icons.credit_card_outlined),
  CategoryOption('Keys & Access', Icons.vpn_key_outlined),
  CategoryOption('Bags & Backpacks', Icons.backpack_outlined),
  CategoryOption('Bottles & Tumblers', Icons.water_drop_outlined),
  CategoryOption('Documents & IDs', Icons.badge_outlined),
  CategoryOption('Clothing & Gear', Icons.checkroom_outlined),
  CategoryOption('Other Items', Icons.category_outlined),
];

class ReportCategoryPicker extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const ReportCategoryPicker({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  IconData _iconForCategory(String category) {
    for (final opt in kCampusCategories) {
      if (opt.name.toLowerCase().contains(category.toLowerCase()) ||
          category.toLowerCase().contains(opt.name.toLowerCase())) {
        return opt.icon;
      }
    }
    return Icons.category_outlined;
  }

  void _openCategorySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.outline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Select Category',
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: kCampusCategories.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, color: AppColors.outlineVariant),
                  itemBuilder: (context, index) {
                    final item = kCampusCategories[index];
                    final isSelected = item.name == selectedCategory;

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryContainer
                              : AppColors.surfaceContainerLow,
                          borderRadius: AppRadii.radiusMd,
                        ),
                        child: Icon(
                          item.icon,
                          size: 20,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                      title: Text(
                        item.name,
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primary,
                              size: 20,
                            )
                          : null,
                      onTap: () {
                        onCategorySelected(item.name);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Category',
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '*',
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.lostAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => _openCategorySheet(context),
          borderRadius: AppRadii.radiusLg,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: AppRadii.radiusLg,
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Icon(
                  _iconForCategory(selectedCategory),
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    selectedCategory,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_drop_down_rounded,
                  color: AppColors.textTertiary,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
