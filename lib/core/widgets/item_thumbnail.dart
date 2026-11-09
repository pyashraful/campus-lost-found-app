import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../features/home/data/models/item_category.dart';
import '../constants/app_colors.dart';
import '../constants/app_radii.dart';

/// Square item photo, or the category glyph on a tinted tile when the report
/// has no photo.
class ItemThumbnail extends StatelessWidget {
  final String? imageUrl;
  final String categoryName;
  final double size;

  const ItemThumbnail({
    super.key,
    required this.imageUrl,
    required this.categoryName,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: AppColors.surfaceContainer,
      alignment: Alignment.center,
      child: Icon(
        _iconFor(categoryName),
        size: size * 0.42,
        color: AppColors.textSecondary,
      ),
    );

    return ClipRRect(
      borderRadius: AppRadii.radiusLg,
      child: SizedBox(
        width: size,
        height: size,
        child: imageUrl == null || imageUrl!.isEmpty
            ? placeholder
            : CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, _) => placeholder,
                errorWidget: (_, _, _) => placeholder,
              ),
      ),
    );
  }

  static IconData _iconFor(String categoryName) {
    for (final category in ItemCategory.defaultCategories) {
      if (category.name.toLowerCase() == categoryName.toLowerCase() &&
          category.icon != null) {
        return category.icon!;
      }
    }
    return Icons.inventory_2_outlined;
  }
}
