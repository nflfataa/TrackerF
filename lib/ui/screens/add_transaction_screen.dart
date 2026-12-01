import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/category_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import '../widgets/category_chip.dart';
import '../widgets/custom_numpad.dart';
import '../widgets/date_filter_bar.dart';
import 'select_category_screen.dart';

/// Layar Tambah Transaksi sesuai design_refs/Tambah Transaksi.png, design.md, dan antislop-ui.
/// - Header tombol tutup (X) + judul "Tambah Transaksi"
/// - Segmented pill Pengeluaran / Pemasukan
/// - Nominal besar "Rp" + format ribuan realtime (tanpa keyboard OS)
/// - Chip horizontal kategori + tombol "Lihat semua" ke grid kategori
/// - Dua kartu ringkas Tanggal & Catatan
/// - Tombol simpan pill lebar penuh + CustomNumpad menempel di bawah
class AddTransactionScreen extends StatefulWidget {
  final String initialType;
  final DateTime? initialDate;

  const AddTransactionScreen({
    super.key,
    this.initialType = AppConstants.typeExpense,
    this.initialDate,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late String _activeType;
  String _amountString = '0';
  late DateTime _selectedDate;
  String _noteText = '';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _activeType = widget.initialType;
    _selectedDate = widget.initialDate ?? DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().setType(_activeType);
    });
  }

  void _onDigitPressed(String digit) {
    setState(() {
      if (_amountString == '0') {
        if (digit == '000' || digit == '0') return;
        _amountString = digit;
      } else if (_amountString.length + digit.length <= 12) {
        _amountString += digit;
      }
    });
  }

  void _onBackspace() {
    setState(() {
      if (_amountString.length > 1) {
        _amountString = _amountString.substring(0, _amountString.length - 1);
      } else {
        _amountString = '0';
      }
    });
  }

  void _onClear() {
    setState(() => _amountString = '0');
  }

  int get _parsedAmount => CurrencyFormatter.parse(_amountString);

  @override
  Widget build(BuildContext context) {
    final catProvider = context.watch<CategoryProvider>();
    final categories = catProvider.categories;
    final selectedCategory = catProvider.selectedCategory;

    final isExpense = _activeType == AppConstants.typeExpense;
    final actionButtonText =
        isExpense ? 'Simpan Pengeluaran' : 'Simpan Pemasukan';
    final canSave = !_isSaving && _parsedAmount > 0 && selectedCategory != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Konten atas boleh scroll bila layar kecil; numpad tetap menempel bawah
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 24).clamp(0, double.infinity),
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. Top App Bar
                            _buildHeader(context),

                            const SizedBox(height: 16),

                            // 2. Segmented Pill: Pengeluaran | Pemasukan
                            _buildTypeToggle(isExpense, catProvider),

                            const Spacer(),

                            // 3. Display Nominal Besar
                            _buildNominalDisplay(),

                            const Spacer(),

                            // 4. Seksi Kategori (Header + Chip Horizontal + Tombol Panah)
                            _buildCategorySection(
                              context,
                              catProvider,
                              categories,
                              selectedCategory,
                            ),

                            const SizedBox(height: 14),

                            // 5. Kartu Tanggal & Catatan (2 kolom sejajar)
                            _buildDateAndNoteRow(context),

                            const SizedBox(height: 16),

                            // 6. Tombol Simpan Pill Lebar Penuh
                            _buildSaveButton(
                              context,
                              canSave: canSave,
                              label: actionButtonText,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // 7. Custom Numpad Menempel Bawah
            CustomNumpad(
              onDigitPressed: _onDigitPressed,
              onBackspace: _onBackspace,
              onClear: _onClear,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Tooltip(
          message: 'Tutup',
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              boxShadow: AppColors.softShadow,
            ),
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textPrimary,
                  size: 22,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Text(
            'Tambah Transaksi',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeToggle(bool isExpense, CategoryProvider catProvider) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          _buildToggleItem(
            title: 'Pengeluaran',
            isSelected: isExpense,
            onTap: () {
              if (!isExpense) {
                setState(() => _activeType = AppConstants.typeExpense);
                catProvider.setType(AppConstants.typeExpense);
              }
            },
          ),
          _buildToggleItem(
            title: 'Pemasukan',
            isSelected: !isExpense,
            onTap: () {
              if (isExpense) {
                setState(() => _activeType = AppConstants.typeIncome);
                catProvider.setType(AppConstants.typeIncome);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Center(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color:
                      isSelected ? AppColors.onPrimary : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNominalDisplay() {
    final formattedNumber = CurrencyFormatter.formatNumberOnly(_parsedAmount);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Nominal',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                const Text(
                  'Rp',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formattedNumber,
                  style: const TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.8,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(
    BuildContext context,
    CategoryProvider catProvider,
    List<CategoryModel> categories,
    CategoryModel? selectedCategory,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Kategori',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            InkWell(
              onTap: () => _openSelectCategory(context),
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Text(
                  'Lihat semua',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (catProvider.isLoading)
          const SizedBox(
            height: 40,
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
          )
        else if (categories.isEmpty)
          SizedBox(
            height: 40,
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => catProvider.loadCategories(_activeType),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Muat kategori'),
              ),
            ),
          )
        else
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Expanded(
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      return CategoryChip(
                        category: cat,
                        isSelected: selectedCategory?.id == cat.id,
                        onTap: () => catProvider.selectCategory(cat),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 6),
                Tooltip(
                  message: 'Lihat semua kategori',
                  child: Material(
                    color: AppColors.primaryTint,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _openSelectCategory(context),
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 19,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDateAndNoteRow(BuildContext context) {
    final hasNote = _noteText.trim().isNotEmpty;

    return Row(
      children: [
        Expanded(
          child: _buildMetaFieldCard(
            icon: Icons.calendar_today_rounded,
            topText: DateFormatter.formatRelative(_selectedDate),
            bottomText: DateFormatter.formatDate(_selectedDate),
            topStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            bottomStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
            onTap: () => _pickDate(context),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetaFieldCard(
            icon: Icons.edit_note_rounded,
            topText: 'Catatan',
            bottomText: hasNote ? _noteText.trim() : 'Tambah catatan',
            topStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
            bottomStyle: TextStyle(
              fontSize: 13,
              fontWeight: hasNote ? FontWeight.w600 : FontWeight.w500,
              color: hasNote ? AppColors.textPrimary : AppColors.textSecondary,
            ),
            onTap: () => _openNoteSheet(context),
          ),
        ),
      ],
    );
  }

  Widget _buildMetaFieldCard({
    required IconData icon,
    required String topText,
    required String bottomText,
    required TextStyle topStyle,
    required TextStyle bottomStyle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: AppColors.primarySoft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider, width: 1),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      topText,
                      style: topStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      bottomText,
                      style: bottomStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton(
    BuildContext context, {
    required bool canSave,
    required String label,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: canSave ? () => _saveTransaction(context) : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.disabled,
          foregroundColor: AppColors.onPrimary,
          disabledForegroundColor: AppColors.disabledFg,
          elevation: 0,
          shape: const StadiumBorder(),
        ),
        child: _isSaving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: AppColors.onPrimary,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Future<void> _openSelectCategory(BuildContext context) async {
    final selected = await Navigator.of(context).push<CategoryModel>(
      MaterialPageRoute(
        builder: (_) => SelectCategoryScreen(transactionType: _activeType),
      ),
    );
    if (selected != null && mounted) {
      context.read<CategoryProvider>().selectCategory(selected);
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await DateFilterBar.showAppDatePicker(
      context,
      initialDate: _selectedDate,
    );
    if (picked != null) {
      setState(() {
        final now = DateTime.now();
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          now.hour,
          now.minute,
        );
      });
    }
  }

  Future<void> _openNoteSheet(BuildContext context) async {
    final controller = TextEditingController(text: _noteText);
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Catatan Transaksi',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 1,
              maxLength: 60,
              textInputAction: TextInputAction.done,
              onSubmitted: (val) => Navigator.of(ctx).pop(val.trim()),
              decoration: InputDecoration(
                hintText: 'Contoh: Makan siang di kantin',
                hintStyle: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textTertiary,
                ),
                filled: true,
                fillColor: AppColors.surfaceMuted,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(ctx).pop(''),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primarySoft,
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size(0, 48),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      'Hapus Catatan',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () =>
                        Navigator.of(ctx).pop(controller.text.trim()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      elevation: 0,
                      minimumSize: const Size(0, 48),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      'Simpan',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (result != null && mounted) {
      setState(() => _noteText = result);
    }
  }

  Future<void> _saveTransaction(BuildContext context) async {
    final catProvider = context.read<CategoryProvider>();
    final txProvider = context.read<TransactionProvider>();
    final selectedCategory = catProvider.selectedCategory;

    if (_parsedAmount <= 0 || selectedCategory == null || _isSaving) return;

    setState(() => _isSaving = true);
    final success = await txProvider.addTransaction(
      amount: _parsedAmount,
      type: _activeType,
      categoryId: selectedCategory.id!,
      date: _selectedDate,
      note: _noteText.trim().isNotEmpty ? _noteText.trim() : null,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi tersimpan'),
          backgroundColor: AppColors.primaryDeep,
          duration: Duration(milliseconds: 1600),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            txProvider.errorMessage ?? 'Gagal menyimpan transaksi',
          ),
          backgroundColor: AppColors.expense,
          duration: const Duration(milliseconds: 2000),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
