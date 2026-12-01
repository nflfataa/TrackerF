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

/// Layar Dashboard utama sesuai design_refs/Dashboard.png, design.md, dan prd.md.
/// - Header sapaan + tombol pemilih tanggal
/// - Hero card saldo hijau zamrud gelap dengan dekorasi lingkaran lembut,
///   toggle visibilitas, serta ringkasan pemasukan & pengeluaran
/// - Aksi cepat 4 item (Catat, Riwayat, Analitik, Akun)
/// - Filter tanggal untuk memantau saldo, pemasukan, pengeluaran, dan riwayat
/// - Daftar transaksi terbaru / per tanggal dikelompokkan dalam kartu putih
class DashboardScreen extends StatefulWidget {
  final VoidCallback onSeeAllTransactions;
  final ValueChanged<int>? onNavigateToTab;

  const DashboardScreen({
    super.key,
    required this.onSeeAllTransactions,
    this.onNavigateToTab,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isBalanceHidden = false;

  String _greetingByTime() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi,';
    if (hour < 15) return 'Selamat siang,';
    if (hour < 18) return 'Selamat sore,';
    return 'Selamat malam,';
  }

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
          initialDate: txProvider.selectedDate,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionProvider>();
    final dashboardTxs = txProvider.dashboardTransactions;
    final groupedTxs = TransactionProvider.groupByDate(dashboardTxs);
    final selectedDate = txProvider.selectedDate;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => txProvider.loadData(),
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 12, bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header Sapaan + Pemilih Tanggal
                _buildHeader(context, txProvider),

                const SizedBox(height: 16),

                // 2. Kartu Saldo Hero (Emerald Solid + Dekorasi Lingkaran Lembut)
                _buildHeroBalanceCard(txProvider, dashboardTxs.length),

                const SizedBox(height: 18),

                // 3. Aksi Cepat (Catat, Riwayat, Analitik, Akun)
                _buildQuickActions(context, txProvider),

                const SizedBox(height: 20),

                // 4. Filter Tanggal (Pantau Saldo, Pemasukan, Pengeluaran & Riwayat)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: DateFilterBar(
                    selectedDate: selectedDate,
                    onDateChanged: txProvider.setSelectedDate,
                    onPreviousDay: txProvider.selectPreviousDay,
                    onNextDay: txProvider.selectNextDay,
                  ),
                ),

                const SizedBox(height: 22),

                // 5. Header Seksi Transaksi
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          selectedDate == null
                              ? 'Transaksi Terbaru'
                              : 'Riwayat · ${DateFormatter.formatRelative(selectedDate)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onSeeAllTransactions,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          minimumSize: const Size(48, 40),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Lihat semua',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.arrow_forward_rounded, size: 16),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // 6. Konten Transaksi: Loading / Error / Empty / Grouped List
                AnimatedSwitcher(
                  duration: AppMotion.duration(context, 260),
                  transitionBuilder: AppMotion.switcherTransition,
                  child: KeyedSubtree(
                    key: ValueKey<String>(
                      '${txProvider.isLoading}_${txProvider.errorMessage != null}_${selectedDate?.toIso8601String() ?? 'all'}_${dashboardTxs.length}',
                    ),
                    child: txProvider.isLoading
                        ? const Padding(
                            padding: EdgeInsets.all(36),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        : txProvider.errorMessage != null
                            ? _buildErrorState(txProvider)
                            : groupedTxs.isEmpty
                                ? _buildEmptyState(context, txProvider)
                                : Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: Column(
                                      children: [
                                        for (var i = 0;
                                            i < groupedTxs.length;
                                            i++) ...[
                                          TransactionGroupCard(
                                            date: groupedTxs[i].key,
                                            transactions: groupedTxs[i].value,
                                            showDateHeader:
                                                selectedDate == null,
                                            onTransactionTap: (tx) =>
                                                TransactionDetailSheet.show(
                                              context,
                                              tx,
                                            ),
                                          ),
                                          if (i < groupedTxs.length - 1)
                                            const SizedBox(height: 16),
                                        ],
                                      ],
                                    ),
                                  ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, TransactionProvider txProvider) {
    final userName = AppConstants.defaultUserName;
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : 'F';
    final isDateActive = txProvider.isDateFiltered;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greetingByTime(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Tooltip(
            message: isDateActive ? 'Ubah tanggal pantauan' : 'Pilih tanggal',
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isDateActive ? AppColors.primary : AppColors.surface,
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
                    color: isDateActive
                        ? AppColors.onPrimary
                        : AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBalanceCard(
    TransactionProvider txProvider,
    int visibleTxCount,
  ) {
    final selectedDate = txProvider.selectedDate;
    final balance = txProvider.displayBalance;
    final totalIncome = txProvider.displayTotalIncome;
    final totalExpense = txProvider.displayTotalExpense;
    final monthNet = txProvider.currentMonthNet;

    final periodLabel = selectedDate == null
        ? 'Saldo'
        : 'Saldo · ${DateFormatter.formatRelative(selectedDate)}';

    const maskedText = 'Rp •••••••';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.primaryDeep,
          ),
          child: Stack(
            children: [
              // Dekorasi lingkaran lembut berlapis (sesuai design_refs/Dashboard.png)
              Positioned(
                top: -58,
                right: -34,
                child: ExcludeSemantics(
                  child: Container(
                    width: 184,
                    height: 184,
                    decoration: const BoxDecoration(
                      color: AppColors.heroOrbPrimary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 56,
                right: -46,
                child: ExcludeSemantics(
                  child: Container(
                    width: 128,
                    height: 128,
                    decoration: const BoxDecoration(
                      color: AppColors.heroOrbSecondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -44,
                left: -26,
                child: ExcludeSemantics(
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      color: AppColors.heroOrbSecondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),

              // Konten Utama Kartu Saldo
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Baris atas: label periode + tombol sembunyikan nominal
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            periodLabel,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.onPrimaryMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Tooltip(
                          message: _isBalanceHidden
                              ? 'Tampilkan saldo'
                              : 'Sembunyikan saldo',
                          child: Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => setState(
                                () => _isBalanceHidden = !_isBalanceHidden,
                              ),
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  _isBalanceHidden
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 21,
                                  color: AppColors.onPrimaryMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 2),

                    // Nominal Saldo Utama (animasi angka + sembunyikan saldo)
                    SizedBox(
                      width: double.infinity,
                      child: AnimatedSwitcher(
                        duration: AppMotion.duration(context, 240),
                        layoutBuilder: (currentChild, previousChildren) {
                          return Stack(
                            alignment: Alignment.centerLeft,
                            children: [
                              ...previousChildren,
                              if (currentChild != null) currentChild,
                            ],
                          );
                        },
                        child: _isBalanceHidden
                            ? Align(
                                key: const ValueKey<String>('masked'),
                                alignment: Alignment.centerLeft,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    maskedText,
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.onPrimary,
                                      letterSpacing: -0.8,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            : TweenAnimationBuilder<double>(
                                key: const ValueKey<String>('visible'),
                                tween: Tween<double>(end: balance.toDouble()),
                                duration: AppMotion.duration(context, 420),
                                curve: Curves.easeOutCubic,
                                builder: (context, animatedVal, _) {
                                  return Align(
                                    alignment: Alignment.centerLeft,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        CurrencyFormatter.format(
                                          animatedVal.round(),
                                        ),
                                        style: const TextStyle(
                                          fontSize: 32,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.onPrimary,
                                          letterSpacing: -0.8,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Ringkasan Pemasukan & Pengeluaran (mengikuti tanggal yang dipilih)
                    Row(
                      children: [
                        Expanded(
                          child: _buildHeroMetricTile(
                            label: 'Pemasukan',
                            amountText: _isBalanceHidden
                                ? maskedText
                                : CurrencyFormatter.format(totalIncome),
                            icon: Icons.arrow_upward_rounded,
                            iconColor: AppColors.heroIncomeTint,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildHeroMetricTile(
                            label: 'Pengeluaran',
                            amountText: _isBalanceHidden
                                ? maskedText
                                : CurrencyFormatter.format(totalExpense),
                            icon: Icons.arrow_downward_rounded,
                            iconColor: AppColors.heroExpenseTint,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Baris bawah: pill info bulan ini / jumlah transaksi + label pembaruan
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.heroPillSurface,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              selectedDate == null
                                  ? 'Bulan ini  ${_isBalanceHidden ? '••••' : CurrencyFormatter.formatSignedDelta(monthNet)}'
                                  : '$visibleTxCount transaksi tercatat',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onPrimary,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          selectedDate == null
                              ? DateFormatter.formatUpdatedLabel(
                                  txProvider.lastUpdatedDate,
                                )
                              : DateFormatter.formatDate(selectedDate),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.onPrimaryMuted,
                          ),
                        ),
                      ],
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

  Widget _buildHeroMetricTile({
    required String label,
    required String amountText,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.heroPillSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: AppColors.heroOrbPrimary,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 15, color: iconColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onPrimaryMuted,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  amountText,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onPrimary,
                    fontFeatures: [FontFeature.tabularFigures()],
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

  Widget _buildQuickActions(
    BuildContext context,
    TransactionProvider txProvider,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildQuickActionItem(
            icon: Icons.add_rounded,
            label: 'Catat',
            onTap: () => _openAddTransaction(context, txProvider),
          ),
          _buildQuickActionItem(
            icon: Icons.receipt_long_rounded,
            label: 'Riwayat',
            onTap: widget.onSeeAllTransactions,
          ),
          _buildQuickActionItem(
            icon: Icons.bar_chart_rounded,
            label: 'Analitik',
            onTap: () => widget.onNavigateToTab?.call(2),
          ),
          _buildQuickActionItem(
            icon: Icons.person_outline_rounded,
            label: 'Akun',
            onTap: () => widget.onNavigateToTab?.call(3),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Column(
        children: [
          Material(
            color: AppColors.primaryTint,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              splashColor: AppColors.primarySoft,
              onTap: onTap,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  icon,
                  size: 22,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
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
              'Gagal memuat data transaksi',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              txProvider.errorMessage ?? 'Terjadi kesalahan saat membaca penyimpanan lokal.',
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
    final title = selectedDate == null
        ? 'Belum ada transaksi'
        : 'Tidak ada transaksi di tanggal ini';
    final description = selectedDate == null
        ? 'Ketuk tombol + di bawah untuk mencatat pemasukan atau pengeluaran pertamamu.'
        : 'Belum ada pemasukan atau pengeluaran yang tercatat pada ${DateFormatter.formatDate(selectedDate)}.';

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
                if (selectedDate != null)
                  TextButton(
                    onPressed: txProvider.clearSelectedDate,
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
                      'Tampilkan Semua',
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
