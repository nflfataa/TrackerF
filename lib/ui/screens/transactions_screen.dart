import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/transaction_card.dart';

/// Layar Riwayat Transaksi (Transactions)
/// - Filter: Semua, Pengeluaran, Pemasukan
/// - Dikelompokkan per tanggal
/// - Aksi ketuk untuk detail & hapus
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _selectedFilter = 'all'; // 'all', 'expense', 'income'

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionProvider>();
    var list = txProvider.transactions;

    if (_selectedFilter == 'expense') {
      list = list.where((t) => t.isExpense).toList();
    } else if (_selectedFilter == 'income') {
      list = list.where((t) => t.isIncome).toList();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Pills
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _buildFilterChip('Semua', 'all'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Pengeluaran', 'expense'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Pemasukan', 'income'),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Daftar Transaksi Grouped
            Expanded(
              child: list.isEmpty
                  ? const Center(
                      child: Text(
                        'Tidak ada transaksi pada filter ini',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      itemCount: list.length,
                      padding: const EdgeInsets.only(bottom: 24),
                      itemBuilder: (context, index) {
                        final tx = list[index];
                        final showHeader = index == 0 ||
                            !_isSameDay(tx.date, list[index - 1].date);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (showHeader)
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 20,
                                  right: 20,
                                  top: 14,
                                  bottom: 6,
                                ),
                                child: Text(
                                  DateFormatter.formatRelative(tx.date),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            TransactionCard(
                              transaction: tx,
                              onTap: () => _confirmDelete(context, tx),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
          ),
          boxShadow: isSelected ? [] : AppColors.softShadow,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppColors.onPrimary : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _confirmDelete(BuildContext context, TransactionModel tx) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Hapus Transaksi?',
      message: 'Apakah Anda yakin ingin menghapus transaksi "${tx.categoryName}"?',
    );

    if (confirmed == true && tx.id != null && mounted) {
      await context.read<TransactionProvider>().deleteTransaction(tx.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaksi berhasil dihapus'),
            duration: Duration(milliseconds: 1500),
          ),
        );
      }
    }
  }
}
