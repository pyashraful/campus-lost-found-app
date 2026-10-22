import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/civic_banner.dart';
import '../controllers/home_controller.dart';
import '../widgets/category_chip_selector.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/report_card.dart';
import '../widgets/search_filter_bar.dart';
import '../widgets/segmented_type_filter.dart';

class HomeScreen extends StatelessWidget {
  final HomeController controller;

  const HomeScreen({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        return RefreshIndicator(
          onRefresh: controller.refresh,
          color: AppColors.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              // Sticky search & filter controls header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenMargin,
                    12,
                    AppSpacing.screenMargin,
                    8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Search and Filter Bar
                      SearchFilterBar(
                        initialValue: controller.searchQuery,
                        onSearchChanged: controller.setSearchQuery,
                        onFilterTap: () {
                          FilterBottomSheet.show(
                            context,
                            onApply: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Filters applied successfully.'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 12),

                      // Segmented Pill Control: All (28) | Lost (12) | Found (16)
                      SegmentedTypeFilter(
                        selectedType: controller.selectedType,
                        onTypeSelected: controller.setType,
                        counts: controller.counts,
                      ),
                    ],
                  ),
                ),
              ),

              // Category Filter Horizontal Carousel
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CategoryChipSelector(
                    categories: controller.categories,
                    selectedCategory: controller.selectedCategory,
                    onCategorySelected: controller.setCategory,
                  ),
                ),
              ),

              // Feed Sub-header: Recent Activity • Newest first
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenMargin,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Activity',
                        style: AppTypography.labelSmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        'Newest first',
                        style: AppTypography.labelSmall.copyWith(
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Items Feed or Empty State or Loading
              if (controller.isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (controller.items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(context),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenMargin,
                    4,
                    AppSpacing.screenMargin,
                    90, // Bottom clearance for Extended FAB & Bottom Nav
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        // Insert Civic Reassurance Banner after the 3rd card for civic trust
                        if (index == 3) {
                          return const Column(
                            children: [
                              CivicBanner(),
                              SizedBox(height: 12),
                            ],
                          );
                        }

                        // Adjust index if after banner
                        final actualIndex = index > 3 ? index - 1 : index;
                        if (actualIndex >= controller.items.length) {
                          return null;
                        }

                        final item = controller.items[actualIndex];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ReportCard(
                            item: item,
                            onTap: () {
                              _showItemDetails(context, item);
                            },
                          ),
                        );
                      },
                      childCount: controller.items.length > 3
                          ? controller.items.length + 1
                          : controller.items.length,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 32,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No items found',
              style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Try adjusting your search keywords or resetting active category filters.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                controller.setSearchQuery('');
                controller.setCategory('All');
                controller.setType(null);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: const StadiumBorder(),
              ),
              child: const Text('Reset All Filters', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showItemDetails(BuildContext context, dynamic item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.outline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(
                    item.title,
                    style: AppTypography.headlineMedium.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${item.categoryName} • ${item.locationName}',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  if (item.description != null) ...[
                    Text(
                      'Description',
                      style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.description!,
                      style: AppTypography.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (item.custodyLocation != null) ...[
                    Text(
                      'Custody Information',
                      style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.storefront_outlined, color: AppColors.foundAccent),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.custodyLocation!,
                              style: AppTypography.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Close', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
