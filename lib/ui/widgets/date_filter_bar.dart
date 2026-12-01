import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';

/// Bar pemilih tanggal reusable untuk memantau saldo & riwayat per tanggal.
/// - Mode default: pill "Semua", "Hari Ini", dan "Pilih Tanggal".
/// - Mode tanggal aktif: navigator harian (< tanggal >) + tombol reset "Semua".
class DateFilterBar extends StatelessWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateChanged;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;

  const DateFilterBar({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
    required this.onPreviousDay,
    required this.onNextDay,
  });

  /// Membuka Material DatePicker dengan tema emerald TrackerF
  static Future<DateTime?> showAppDatePicker(
    BuildContext context, {
    DateTime? initialDate,
  }) {
    return showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      helpText: 'Pilih Tanggal',
      cancelText: 'Batal',
      confirmText: 'Pilih',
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
  }

  @override
  Widget build(BuildContext context) {
    if (selectedDate == null) {
      return _buildQuickSelector(context);
    }
    return _buildActiveDateNavigator(context, selectedDate!);
  }

  Widget _buildQuickSelector(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildPill(
            label: 'Semua',
            isSelected: true,
            onTap: () => onDateChanged(null),
          ),
          const SizedBox(width: 8),
          _buildPill(
            label: 'Hari Ini',
            isSelected: false,
            onTap: () => onDateChanged(DateTime.now()),
          ),
          const SizedBox(width: 8),
          _buildPill(
            label: 'Pilih Tanggal',
            icon: Icons.calendar_today_rounded,
            isSelected: false,
            onTap: () => _pickDate(context),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveDateNavigator(BuildContext context, DateTime date) {
    final relative = DateFormatter.formatRelative(date);
    final formattedDate = DateFormatter.formatDate(date);
    final displayLabel = (relative == 'Hari Ini' ||
            relative == 'Kemarin' ||
            relative == 'Besok')
        ? '$relative, $formattedDate'
        : DateFormatter.formatDayDate(date);

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              boxShadow: AppColors.softShadow,
            ),
            child: Row(
              children: [
                _buildStepButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: 'Hari sebelumnya',
                  onTap: onPreviousDay,
                ),
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _pickDate(context),
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        height: 44,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 15,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                displayLabel,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _buildStepButton(
                  icon: Icons.chevron_right_rounded,
                  tooltip: 'Hari berikutnya',
                  onTap: onNextDay,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () => onDateChanged(null),
            borderRadius: BorderRadius.circular(14),
            child: const SizedBox(
              height: 44,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Center(
                  child: Text(
                    'Semua',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPill({
    required String label,
    IconData? icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: isSelected
                ? null
                : Border.all(color: AppColors.divider, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 15,
                  color: isSelected ? AppColors.onPrimary : AppColors.primary,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color:
                      isSelected ? AppColors.onPrimary : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 22,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showAppDatePicker(
      context,
      initialDate: selectedDate ?? DateTime.now(),
    );
    if (picked != null) {
      onDateChanged(picked);
    }
  }
}
