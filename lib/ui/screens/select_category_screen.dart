import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/category_model.dart';
import '../../providers/category_provider.dart';
import '../widgets/category_grid_item.dart';

/// Layar Select Category sesuai gambar image.png (kiri)
/// - Header dengan tombol kembali & judul "Select Category"
/// - Kolom pencarian "Search for Categories"
/// - Grid 4 kolom kategori dengan icon berwarna
/// - Tombol "+ Add" untuk membuat kategori baru
class SelectCategoryScreen extends StatefulWidget {
  final String transactionType;

  const SelectCategoryScreen({
    super.key,
    this.transactionType = AppConstants.typeExpense,
  });

  @override
  State<SelectCategoryScreen> createState() => _SelectCategoryScreenState();
}

class _SelectCategoryScreenState extends State<SelectCategoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final catProvider = context.read<CategoryProvider>();
      catProvider.loadCategories(widget.transactionType);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catProvider = context.watch<CategoryProvider>();
    final categories = catProvider.filteredCategories;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  _buildCircleBackButton(context),
                  const Expanded(
                    child: Text(
                      'Select Category',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 42), // Seimbang dengan tombol kembali
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: AppColors.softShadow,
                  border: Border.all(
                    color: AppColors.divider.withOpacity(0.6),
                    width: 1,
                  ),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => catProvider.setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Search for Categories',
                    hintStyle: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                      size: 22,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              catProvider.setSearchQuery('');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Category Grid 4 Kolom
            Expanded(
              child: catProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : GridView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 18,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.82,
                      ),
                      itemCount: categories.length + 1, // +1 untuk tombol Add
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return CategoryGridItem(
                            isAddButton: true,
                            onTap: () => _showAddCategoryDialog(context),
                          );
                        }

                        final category = categories[index - 1];
                        final isSelected =
                            catProvider.selectedCategory?.id == category.id;

                        return CategoryGridItem(
                          category: category,
                          isSelected: isSelected,
                          onTap: () {
                            catProvider.selectCategory(category);
                            Navigator.of(context).pop(category);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleBackButton(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        boxShadow: AppColors.softShadow,
        border: Border.all(
          color: AppColors.divider.withOpacity(0.6),
          width: 1,
        ),
      ),
      child: IconButton(
        icon: const Icon(
          Icons.chevron_left_rounded,
          color: AppColors.textPrimary,
          size: 26,
        ),
        padding: EdgeInsets.zero,
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    int selectedIcon = Icons.star_rounded.codePoint;
    int selectedColor = 0xFF8A2BE2;

    final icons = [
      Icons.star_rounded,
      Icons.favorite_rounded,
      Icons.coffee_rounded,
      Icons.sports_esports_rounded,
      Icons.pets_rounded,
      Icons.fitness_center_rounded,
      Icons.brush_rounded,
      Icons.music_note_rounded,
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Tambah Kategori Baru',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama Kategori',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pilih Ikon:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: icons.map((ic) {
                    final isSel = selectedIcon == ic.codePoint;
                    return InkWell(
                      onTap: () {
                        setDialogState(() => selectedIcon = ic.codePoint);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSel ? AppColors.primary : AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          ic,
                          color: isSel ? Colors.white : AppColors.textPrimary,
                          size: 22,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;

                final newCat = CategoryModel(
                  name: name,
                  iconCode: selectedIcon,
                  type: widget.transactionType,
                  colorHex: selectedColor,
                );

                await context.read<CategoryProvider>().addCustomCategory(newCat);
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(80, 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
