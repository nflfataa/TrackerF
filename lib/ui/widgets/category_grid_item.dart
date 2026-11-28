import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/category_model.dart';

/// Item grid 4 kolom untuk layar Select Category
/// Sesuai referensi gambar image.png (kiri)
class CategoryGridItem extends StatelessWidget {
  final CategoryModel? category;
  final bool isAddButton;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryGridItem({
    super.key,
    this.category,
    this.isAddButton = false,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isAddButton) {
      return _buildAddButton();
    }

    final cat = category!;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.divider.withOpacity(0.7),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected ? [] : AppColors.softShadow,
              ),
              child: Center(
                child: Icon(
                  cat.iconData,
                  size: 26,
                  color: isSelected ? AppColors.onPrimary : cat.color,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              cat.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.5),
                  width: 1.5,
                ),
                boxShadow: AppColors.softShadow,
              ),
              child: const Center(
                child: Icon(
                  Icons.add_rounded,
                  size: 28,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add',
              maxLines: 1,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
