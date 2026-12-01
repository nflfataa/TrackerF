import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/transaction_provider.dart';
import '../widgets/app_motion.dart';
import '../widgets/date_filter_bar.dart';

/// Layar Analitik sesuai design_refs/Analitik.png & design.md.
/// - Header "Analitik" + pemilih tanggal acuan
/// - Segmented pill: Minggu / Bulan / Tahun (default Bulan)
/// - Ringkasan total pengeluaran + delta dibanding periode sebelumnya
/// - Kartu bar chart 6 periode dengan tooltip pill pada bar terpilih
/// - Daftar Kategori Teratas dengan progress bar warna kategori
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  AnalyticsPeriod _period = AnalyticsPeriod.month;
  DateTime _referenceDate = DateTime.now();
  int _selectedBarIndex = 5;
  bool _showAllCategories = false;

  Future<void> _pickReferenceDate(BuildContext context) async {
    final picked = await DateFilterBar.showAppDatePicker(
      context,
      initialDate: _referenceDate,
    );
    if (picked != null) {
      setState(() {
        _referenceDate = picked;
        _selectedBarIndex = 5;
      });
    }
  }

  String _formatCompactRp(int amount, {bool withPrefix = true}) {
    final prefix = withPrefix ? 'Rp ' : '';
    if (amount >= 1000000) {
      final jt = (amount / 1000000).toStringAsFixed(2).replaceAll('.', ',');
      final clean = jt.endsWith(',00')
          ? jt.substring(0, jt.length - 3)
          : (jt.endsWith('0') ? jt.substring(0, jt.length - 1) : jt);
      return '$prefix$clean jt';
    }
    if (amount >= 1000) {
      return '$prefix${(amount / 1000).round()} rb';
    }
    return '$prefix$amount';
  }

  String _periodTitle() {
    switch (_period) {
      case AnalyticsPeriod.week:
        return 'Pengeluaran 6 minggu';
      case AnalyticsPeriod.month:
        return 'Pengeluaran 6 bulan';
      case AnalyticsPeriod.year:
        return 'Pengeluaran 6 tahun';
    }
  }

  String _periodCurrentLabel() {
    switch (_period) {
      case AnalyticsPeriod.week:
        return 'Minggu ini';
      case AnalyticsPeriod.month:
        return 'Bulan ini';
      case AnalyticsPeriod.year:
        return 'Tahun ini';
    }
  }

  String _periodPrevLabel() {
    switch (_period) {
      case AnalyticsPeriod.week:
        return 'minggu lalu';
      case AnalyticsPeriod.month:
        return 'bulan lalu';
      case AnalyticsPeriod.year:
        return 'tahun lalu';
    }
  }

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionProvider>();
    final data = txProvider.getExpenseAnalytics(
      period: _period,
      referenceDate: _referenceDate,
    );
    final hasAnyBarData = data.bars.any((b) => b.amount > 0);
    final visibleCategories = _showAllCategories
        ? data.topCategories
        : data.topCategories.take(3).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => txProvider.loadData(),
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header Analitik + Tombol Kalender
                _buildHeader(context),

                const SizedBox(height: 16),

                // 2. Segmented Pill: Minggu | Bulan | Tahun
                _buildPeriodSegmented(),

                const SizedBox(height: 20),

                // 3. Total Pengeluaran & Delta
                _buildSummaryBlock(data),

                const SizedBox(height: 18),

                // 4. Bar Chart 6 Periode / Empty State
                if (txProvider.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(36),
                    child: Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary),
                    ),
                  )
                else if (!hasAnyBarData)
                  _buildEmptyState()
                else ...[
                  _buildBarChartCard(data),

                  const SizedBox(height: 24),

                  // 5. Kategori Teratas
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Kategori Teratas',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (data.topCategories.length > 3)
                        InkWell(
                          onTap: () => setState(
                            () => _showAllCategories = !_showAllCategories,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 6,
                            ),
                            child: Text(
                              _showAllCategories ? 'Ringkas' : 'Lihat semua',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (visibleCategories.isEmpty)
                    const Text(
                      'Belum ada pengeluaran di periode terpilih.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    )
                  else
                    for (var i = 0; i < visibleCategories.length; i++) ...[
                      _buildCategoryRow(visibleCategories[i]),
                      if (i < visibleCategories.length - 1)
                        const SizedBox(height: 16),
                    ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isToday = DateFormatter.isSameDay(_referenceDate, DateTime.now());
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Analitik',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                isToday
                    ? 'Ringkasan pengeluaranmu'
                    : 'Acuan ${DateFormatter.formatDate(_referenceDate)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Tooltip(
          message: 'Pilih tanggal acuan',
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isToday ? AppColors.surface : AppColors.primary,
              shape: BoxShape.circle,
              boxShadow: AppColors.softShadow,
            ),
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _pickReferenceDate(context),
                child: Icon(
                  Icons.calendar_today_rounded,
                  size: 19,
                  color: isToday ? AppColors.primary : AppColors.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodSegmented() {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          _buildSegmentItem('Minggu', AnalyticsPeriod.week),
          _buildSegmentItem('Bulan', AnalyticsPeriod.month),
          _buildSegmentItem('Tahun', AnalyticsPeriod.year),
        ],
      ),
    );
  }

  Widget _buildSegmentItem(String label, AnalyticsPeriod period) {
    final isSelected = _period == period;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() {
            _period = period;
            _selectedBarIndex = 5;
          }),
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
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryBlock(ExpenseAnalyticsData data) {
    final delta = data.deltaPercent;
    final isUp = delta != null && delta > 0;
    final deltaColor = isUp ? AppColors.expense : AppColors.income;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Total Pengeluaran',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: data.totalExpense.toDouble()),
          duration: AppMotion.duration(context, 420),
          curve: Curves.easeOutCubic,
          builder: (context, animatedVal, _) {
            return Text(
              CurrencyFormatter.format(animatedVal.round()),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.6,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (delta != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isUp
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    size: 16,
                    color: deltaColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${delta.abs().toStringAsFixed(1).replaceAll('.', ',')}% vs ${_periodPrevLabel()}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: deltaColor,
                    ),
                  ),
                ],
              )
            else
              const Text(
                'Belum ada pembanding periode lalu',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            Text(
              _periodCurrentLabel(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBarChartCard(ExpenseAnalyticsData data) {
    final maxAmount = data.bars.fold<int>(
      0,
      (maxVal, b) => b.amount > maxVal ? b.amount : maxVal,
    );
    final safeMax = maxAmount > 0 ? maxAmount : 1;
    final safeIndex = _selectedBarIndex.clamp(0, data.bars.length - 1);
    final selectedBar = data.bars[safeIndex];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _periodTitle(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                data.rangeLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Tooltip nilai bar terpilih
          Align(
            alignment: Alignment.centerRight,
            child: AnimatedSwitcher(
              duration: AppMotion.duration(context, 220),
              child: Container(
                key: ValueKey<String>(
                  '${safeIndex}_${selectedBar.label}_${selectedBar.amount}',
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primaryDeep,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${selectedBar.label}: ${_formatCompactRp(selectedBar.amount)}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onPrimary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 168,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Sumbu Y ringkas
                SizedBox(
                  width: 44,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatCompactRp(safeMax, withPrefix: false),
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        _formatCompactRp((safeMax / 2).round(),
                            withPrefix: false),
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 22),
                        child: Text(
                          '0',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Batang 6 periode
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: AppColors.divider),
                            ),
                          ),
                          child: TweenAnimationBuilder<double>(
                            key: ValueKey<String>(
                              'bars_${_period.name}_${_referenceDate.year}_${_referenceDate.month}_${_referenceDate.day}',
                            ),
                            tween: Tween<double>(begin: 0, end: 1),
                            duration: AppMotion.duration(context, 520),
                            curve: Curves.easeOutCubic,
                            builder: (context, growth, _) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  for (var i = 0; i < data.bars.length; i++)
                                    Expanded(
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => setState(
                                            () => _selectedBarIndex = i),
                                        child: Align(
                                          alignment: Alignment.bottomCenter,
                                          child: AnimatedContainer(
                                            duration: AppMotion.duration(
                                              context,
                                              260,
                                            ),
                                            curve: Curves.easeOutCubic,
                                            width: 22,
                                            height: (data.bars[i].amount == 0
                                                    ? 4.0
                                                    : (132 *
                                                            (data.bars[i]
                                                                    .amount /
                                                                safeMax))
                                                        .clamp(8.0, 132.0)) *
                                                growth,
                                            decoration: BoxDecoration(
                                              color: i == safeIndex
                                                  ? AppColors.primary
                                                  : AppColors.onPrimaryMuted,
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                top: Radius.circular(6),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          for (var i = 0; i < data.bars.length; i++)
                            Expanded(
                              child: Text(
                                data.bars[i].label,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: i == safeIndex
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: i == safeIndex
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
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
        ],
      ),
    );
  }

  Widget _buildCategoryRow(CategoryExpenseSummary item) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: item.color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(item.iconData, size: 22, color: item.color),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    CurrencyFormatter.format(item.amount),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${item.percentage.round()}% dari total',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (item.percentage / 100).clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: AppColors.primarySoft,
                  valueColor: AlwaysStoppedAnimation<Color>(item.color),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.cardShadow,
      ),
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
              Icons.bar_chart_rounded,
              size: 32,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Belum ada data analitik',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Catat pengeluaranmu untuk melihat grafik tren dan kategori teratas.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
