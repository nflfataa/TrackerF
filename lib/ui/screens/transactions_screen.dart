import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/transaction_provider.dart';
import '../widgets/app_motion.dart';
import '../widgets/date_filter_bar.dart';
import '../widgets/transaction_detail_sheet.dart';
import '../widgets/transaction_group_card.dart';
import 'add_transaction_screen.dart';

/// Layar Riwayat Transaksi sesuai design_refs/Riwayat.png & design.md.
/// - Pemantau tanggal (Semua, Hari Ini, Pilih Tanggal, navigasi < >)
/// - Ringkasan Saldo, Total Pemasukan, dan Total Pengeluaran sesuai tanggal terpilih
/// - Segmented pill filter: Semua / Pemasukan / Pengeluaran
/// - Daftar transaksi dikelompokkan dalam satu kartu putih per tanggal
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _selectedTypeFilter = 'all'; // 'all', 'income', 'expense'

  Future<void> _openDatePicker(
    BuildContext context,
    TransactionProvider txProvider,
  ) async {
    final picked = await DateFilterBar.showAppDatePicker(
      context,
      initialDate: txProvider.selectedDate ?? DateTime.now(),
    );
    if (picked != null) {
      txProvider.setSelectedDate(picked);
    }
  }

  void _openAddTransaction(
    BuildContext context,
    TransactionProvider txProvider,
  ) {
    Navigator.of(context).push(
      AppMotion.pageRoute(
        AddTransactionScreen(
          initialType: _selectedTypeFilter == AppConstants.typeIncome
              ? AppConstants.typeIncome
              : AppConstants.typeExpense,
          initialDate: txProvider.selectedDate,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionProvider>();
    final selectedDate = txProvider.selectedDate;
    final filteredList = txProvider.getFilteredTransactions(
      typeFilter: _selectedTypeFilter,
    );
    final groupedTxs = TransactionProvider.groupByDate(filteredList);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => txProvider.loadData(),
          color: AppColors.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Header Riwayat + Tombol Kalender
                      _buildHeader(context, txProvider),

                      const SizedBox(height: 16),

                      // 2. Bar Filter Tanggal
                      DateFilterBar(
                        selectedDate: selectedDate,
                        onDateChanged: txProvider.setSelectedDate,
                        onPreviousDay: txProvider.selectPreviousDay,
                        onNextDay: txProvider.selectNextDay,
                      ),

                      const SizedBox(height: 14),

                      // 3. Kartu Ringkasan Saldo, Pemasukan & Pengeluaran
                      AnimatedSwitcher(
                        duration: AppMotion.duration(context, 260),
                        transitionBuilder: AppMotion.switcherTransition,
                        child: KeyedSubtree(
                          key: ValueKey<String>(
                            '${selectedDate?.toIso8601String() ?? 'all'}_${txProvider.displayBalance}',
                          ),
                          child: _buildPeriodSummaryCard(txProvider),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 4. Segmented Pill: Semua / Pemasukan / Pengeluaran
                      _buildSegmentedFilter(),

                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),

              // 5. Konten Daftar Riwayat
              if (txProvider.isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (txProvider.errorMessage != null)
                SliverToBoxAdapter(
                  child: _buildErrorState(txProvider),
                )
              else if (groupedTxs.isEmpty)
                SliverToBoxAdapter(
                  child: AnimatedSwitcher(
                    duration: AppMotion.duration(context, 260),
                    transitionBuilder: AppMotion.switcherTransition,
                    child: KeyedSubtree(
                      key: ValueKey<String>(
                        'empty_${selectedDate?.toIso8601String() ?? 'all'}_$_selectedTypeFilter',
                      ),
                      child: _buildEmptyState(context, txProvider),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final entry = groupedTxs[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index < groupedTxs.length - 1 ? 18 : 0,
                          ),
                          child: TransactionGroupCard(
                            date: entry.key,
                            transactions: entry.value,
                            onTransactionTap: (tx) =>
                                TransactionDetailSheet.show(context, tx),
                          ),
                        );
                      },
                      childCount: groupedTxs.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, TransactionProvider txProvider) {
    final selectedDate = txProvider.selectedDate;
    final subtitle = selectedDate == null
        ? 'Semua catatan keuanganmu'
        : 'Pantauan ${DateFormatter.formatDayDate(selectedDate)}';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Transaksi',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Tooltip(
          message: selectedDate == null
              ? 'Pilih tanggal'
              : 'Ubah tanggal filter',
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: selectedDate != null
                  ? AppColors.primary
                  : AppColors.surface,
              shape: BoxShape.circle,
              boxShadow: AppColors.softShadow,
            ),
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _openDatePicker(context, txProvider),
                child: Icon(
                  Icons.calendar_month_rounded,
                  size: 21,
                  color: selectedDate != null
                      ? AppColors.onPrimary
                      : AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodSummaryCard(TransactionProvider txProvider) {
    final selectedDate = txProvider.selectedDate;
    final balance = txProvider.displayBalance;
    final totalIncome = txProvider.displayTotalIncome;
    final totalExpense = txProvider.displayTotalExpense;

    final titleLabel = selectedDate == null
        ? 'Saldo Keseluruhan'
        : 'Saldo · ${DateFormatter.formatRelative(selectedDate)}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  titleLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                CurrencyFormatter.format(balance),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: balance < 0 ? AppColors.expense : AppColors.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryColumn(
                  label: 'Pemasukan',
                  value: CurrencyFormatter.format(totalIncome),
                  color: AppColors.income,
                  bgColor: AppColors.incomeSoft,
                  icon: Icons.arrow_upward_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSummaryColumn(
                  label: 'Pengeluaran',
                  value: CurrencyFormatter.format(totalExpense),
                  color: AppColors.expense,
                  bgColor: AppColors.expenseSoft,
                  icon: Icons.arrow_downward_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryColumn({
    required String label,
    required String value,
    required Color color,
    required Color bgColor,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 14, color: AppColors.onPrimary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedFilter() {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          _buildSegmentItem('Semua', 'all'),
          _buildSegmentItem('Pemasukan', AppConstants.typeIncome),
          _buildSegmentItem('Pengeluaran', AppConstants.typeExpense),
        ],
      ),
    );
  }

  Widget _buildSegmentItem(String label, String value) {
    final isSelected = _selectedTypeFilter == value;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selectedTypeFilter = value),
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
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.onPrimary
                      : AppColors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(TransactionProvider txProvider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.cardShadow,
      ),
      child: Center(
        child: Column(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 36,
              color: AppColors.expense,
            ),
            const SizedBox(height: 10),
            const Text(
              'Gagal memuat riwayat',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              txProvider.errorMessage ?? 'Coba muat ulang untuk membaca data lokal.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            TextButton(
              onPressed: () => txProvider.loadData(),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.primarySoft,
                foregroundColor: AppColors.primary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: const Text(
                'Muat Ulang',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    TransactionProvider txProvider,
  ) {
    final selectedDate = txProvider.selectedDate;
    final hasAnyFilter =
        selectedDate != null || _selectedTypeFilter != 'all';

    String title;
    String description;

    if (selectedDate != null && _selectedTypeFilter != 'all') {
      final typeLabel = _selectedTypeFilter == AppConstants.typeIncome
          ? 'pemasukan'
          : 'pengeluaran';
      title = 'Tidak ada $typeLabel di tanggal ini';
      description =
          'Belum ada catatan $typeLabel pada ${DateFormatter.formatDate(selectedDate)}.';
    } else if (selectedDate != null) {
      title = 'Tidak ada transaksi di tanggal ini';
      description =
          'Belum ada transaksi tercatat pada ${DateFormatter.formatDate(selectedDate)}.';
    } else if (_selectedTypeFilter != 'all') {
      final typeLabel = _selectedTypeFilter == AppConstants.typeIncome
          ? 'pemasukan'
          : 'pengeluaran';
      title = 'Belum ada catatan $typeLabel';
      description =
          'Catat transaksi $typeLabel atau pilih tab Semua untuk melihat catatan lainnya.';
    } else {
      title = 'Belum ada riwayat transaksi';
      description =
          'Ketuk tombol Catat Transaksi atau tombol + di bawah untuk mulai mencatat.';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.cardShadow,
      ),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.primaryTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                size: 30,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                TextButton(
                  onPressed: () => _openAddTransaction(context, txProvider),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                  ),
                  child: const Text(
                    'Catat Transaksi',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                if (hasAnyFilter)
                  TextButton(
                    onPressed: () {
                      txProvider.clearSelectedDate();
                      setState(() => _selectedTypeFilter = 'all');
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primarySoft,
                      foregroundColor: AppColors.primary,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                    ),
                    child: const Text(
                      'Reset Filter',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
