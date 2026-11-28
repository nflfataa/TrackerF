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
import 'select_category_screen.dart';

/// Layar Tambah Transaksi sesuai referensi gambar image.png (tengah)
/// - Toggle Segmented: Expenses | Income
/// - Display Nominal Besar dengan format Rupiah realtime
/// - Chip horizontal kategori
/// - Custom Numpad tanpa keyboard OS
/// - Tombol aksi "Add Expense" / "Add Income"
class AddTransactionScreen extends StatefulWidget {
  final String initialType;

  const AddTransactionScreen({
    super.key,
    this.initialType = AppConstants.typeExpense,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late String _activeType;
  String _amountString = '0';
  DateTime _selectedDate = DateTime.now();
  final TextEditingController _noteController = TextEditingController();
  bool _showNoteField = false;

  @override
  void initState() {
    super.initState();
    _activeType = widget.initialType;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().setType(_activeType);
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _onDigitPressed(String digit) {
    setState(() {
      if (_amountString == '0') {
        if (digit == '000' || digit == '0') return;
        _amountString = digit;
      } else {
        // Batasi panjang maksimal input 12 digit (hingga ratusan miliar)
        if (_amountString.length + digit.length <= 12) {
          _amountString += digit;
        }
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
    setState(() {
      _amountString = '0';
    });
  }

  int get _parsedAmount => CurrencyFormatter.parse(_amountString);

  @override
  Widget build(BuildContext context) {
    final catProvider = context.watch<CategoryProvider>();
    final categories = catProvider.categories;
    final selectedCategory = catProvider.selectedCategory;

    final isExpense = _activeType == AppConstants.typeExpense;
    final title = isExpense ? 'Add Expense' : 'Add Income';
    final actionButtonText = isExpense ? 'Add Expense' : 'Add Income';

    final canSave = _parsedAmount > 0 && selectedCategory != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  _buildCircleBackButton(context),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 42),
                ],
              ),
            ),

            // Segmented Switcher: Expenses | Income
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: AppColors.softShadow,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildToggleItem(
                        title: 'Expenses',
                        isSelected: isExpense,
                        onTap: () {
                          if (!isExpense) {
                            setState(() => _activeType = AppConstants.typeExpense);
                            catProvider.setType(AppConstants.typeExpense);
                          }
                        },
                      ),
                    ),
                    Expanded(
                      child: _buildToggleItem(
                        title: 'Income',
                        isSelected: !isExpense,
                        onTap: () {
                          if (isExpense) {
                            setState(() => _activeType = AppConstants.typeIncome);
                            catProvider.setType(AppConstants.typeIncome);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(flex: 1),

            // Display Nominal Besar (misal: Rp 185.000)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      CurrencyFormatter.format(_parsedAmount),
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    // Cursor berkedip halus
                    Container(
                      margin: const EdgeInsets.only(left: 4),
                      width: 3,
                      height: 34,
                      color: AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Enter Amount',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            const Spacer(flex: 1),

            // Chip Horizontal Kategori
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: categories.length + 1,
                itemBuilder: (context, index) {
                  if (index == categories.length) {
                    // Tombol 'Lihat Semua' di ujung baris
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: OutlinedButton.icon(
                        onPressed: () => _openSelectCategory(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        icon: const Icon(Icons.grid_view_rounded, size: 16),
                        label: const Text('Semua', style: TextStyle(fontSize: 13)),
                      ),
                    );
                  }

                  final cat = categories[index];
                  final isSelected = selectedCategory?.id == cat.id;

                  return CategoryChip(
                    category: cat,
                    isSelected: isSelected,
                    onTap: () => catProvider.selectCategory(cat),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // Opsi Tambahan: Tanggal & Catatan (opsional)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  // Pemilih Tanggal
                  InkWell(
                    onTap: () => _pickDate(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            DateFormatter.formatRelative(_selectedDate),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Toggle Catatan
                  Expanded(
                    child: _showNoteField
                        ? TextField(
                            controller: _noteController,
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                              hintText: 'Tulis catatan...',
                              hintStyle: const TextStyle(fontSize: 13),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: AppColors.divider),
                              ),
                            ),
                          )
                        : InkWell(
                            onTap: () => setState(() => _showNoteField = true),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.divider),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.edit_note_rounded,
                                    size: 18,
                                    color: AppColors.textSecondary,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    '+ Catatan opsional',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Tombol Simpan Aksi (Add Expense / Add Income)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton(
                onPressed: canSave ? () => _saveTransaction(context) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.disabled,
                  foregroundColor: AppColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  minimumSize: const Size(double.infinity, 52),
                ),
                child: Text(
                  actionButtonText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Custom Numpad di bagian bawah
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

  Widget _buildToggleItem({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.onPrimary : AppColors.textSecondary,
            ),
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
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.onPrimary,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveTransaction(BuildContext context) async {
    final catProvider = context.read<CategoryProvider>();
    final txProvider = context.read<TransactionProvider>();
    final selectedCategory = catProvider.selectedCategory;

    if (_parsedAmount <= 0 || selectedCategory == null) return;

    final success = await txProvider.addTransaction(
      amount: _parsedAmount,
      type: _activeType,
      categoryId: selectedCategory.id!,
      date: _selectedDate,
      note: _noteController.text.trim().isNotEmpty
          ? _noteController.text.trim()
          : null,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi tersimpan!'),
          backgroundColor: AppColors.primary,
          duration: Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    }
  }
}
