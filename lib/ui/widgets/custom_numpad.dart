import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';

/// Reusable Custom Numpad sesuai design_refs/Tambah Transaksi.png & design.md.
/// - Panel putih membulat di atas (radius 28) dengan bayangan lembut ke atas
/// - Grid 3x4 tombol solid surfaceMuted tanpa border (1-9, 000, 0, backspace)
/// - Mandiri dengan callback; tidak memanggil keyboard OS dan tidak tahu Provider
class CustomNumpad extends StatelessWidget {
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onBackspace;
  final VoidCallback? onClear;

  const CustomNumpad({
    super.key,
    required this.onDigitPressed,
    required this.onBackspace,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: AppColors.panelShadow,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRow(['1', '2', '3']),
              const SizedBox(height: 10),
              _buildRow(['4', '5', '6']),
              const SizedBox(height: 10),
              _buildRow(['7', '8', '9']),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildKeyButton(
                      label: '000',
                      semanticLabel: 'Nol tiga kali',
                      fontSize: 19,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onDigitPressed('000');
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildKeyButton(
                      label: '0',
                      semanticLabel: 'Angka 0',
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onDigitPressed('0');
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: _buildBackspaceButton()),
                ],
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Nominal tidak memakai keyboard sistem',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(List<String> digits) {
    return Row(
      children: [
        for (var i = 0; i < digits.length; i++) ...[
          Expanded(
            child: _buildKeyButton(
              label: digits[i],
              semanticLabel: 'Angka ${digits[i]}',
              onTap: () {
                HapticFeedback.lightImpact();
                onDigitPressed(digits[i]);
              },
            ),
          ),
          if (i < digits.length - 1) const SizedBox(width: 10),
        ],
      ],
    );
  }

  Widget _buildKeyButton({
    required String label,
    required String semanticLabel,
    double fontSize = 22,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          splashColor: AppColors.primarySoft,
          highlightColor: AppColors.primaryTint,
          child: SizedBox(
            height: 54,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackspaceButton() {
    return Tooltip(
      message: 'Hapus satu digit (tahan untuk bersihkan)',
      child: Material(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onBackspace();
          },
          onLongPress: () {
            HapticFeedback.mediumImpact();
            onClear?.call();
          },
          borderRadius: BorderRadius.circular(16),
          splashColor: AppColors.expenseSoft,
          child: const SizedBox(
            height: 54,
            child: Center(
              child: Icon(
                Icons.backspace_outlined,
                size: 22,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
