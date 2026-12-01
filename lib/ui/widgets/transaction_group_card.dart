import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/transaction_model.dart';

/// Kartu grup transaksi per tanggal sesuai design_refs/Dashboard.png & design.md.
/// Satu kartu putih membungkus seluruh transaksi pada tanggal yang sama.
class TransactionGroupCard extends StatelessWidget {
  final DateTime date;
  final List<TransactionModel> transactions;
  final ValueChanged<TransactionModel> onTransactionTap;
  final bool showDateHeader;

  const TransactionGroupCard({
    super.key,
    required this.date,
    required this.transactions,
    required this.onTransactionTap,
    this.showDateHeader = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showDateHeader)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              DateFormatter.formatRelative(date),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppColors.cardShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              children: [
                for (var i = 0; i < transactions.length; i++) ...[
                  _TransactionRow(
                    transaction: transactions[i],
                    onTap: () => onTransactionTap(transactions[i]),
                  ),
                  if (i < transactions.length - 1)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      indent: 72,
                      endIndent: 16,
                      color: AppColors.divider,
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TransactionRow extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback onTap;

  const _TransactionRow({
    required this.transaction,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;
    final amountText = CurrencyFormatter.formatWithSign(
      transaction.amount,
      transaction.type,
    );
    final amountColor = isIncome ? AppColors.income : AppColors.textPrimary;
    final subtitleLabel =
        (transaction.note != null && transaction.note!.trim().isNotEmpty)
            ? transaction.note!.trim()
            : (isIncome ? 'Pemasukan' : 'Pengeluaran');
    final timeText = DateFormatter.formatTime(transaction.date);

    return Semantics(
      button: true,
      label:
          '${transaction.categoryName ?? "Kategori"}, ${isIncome ? "Pemasukan" : "Pengeluaran"} ${CurrencyFormatter.format(transaction.amount)}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.primarySoft,
          highlightColor: AppColors.primaryTint,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: transaction.categoryColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Icon(
                      transaction.iconData,
                      size: 22,
                      color: transaction.categoryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.categoryName ?? 'Kategori',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$subtitleLabel · $timeText',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  amountText,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: amountColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
