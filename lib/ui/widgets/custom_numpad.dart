import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';

/// Reusable Custom Numpad sesuai design.md dan referensi image.png
/// - 3 kolom x 4 baris (1-9 dengan subteks alfabetis, 000, 0, backspace)
/// - Target ketuk besar, solid, tanpa keyboard OS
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRow([
            _KeyData('1', ''),
            _KeyData('2', 'ABC'),
            _KeyData('3', 'DEF'),
          ]),
          const SizedBox(height: 8),
          _buildRow([
            _KeyData('4', 'GHI'),
            _KeyData('5', 'JKL'),
            _KeyData('6', 'MNO'),
          ]),
          const SizedBox(height: 8),
          _buildRow([
            _KeyData('7', 'PQRS'),
            _KeyData('8', 'TUV'),
            _KeyData('9', 'WXYZ'),
          ]),
          const SizedBox(height: 8),
          Row(
            children: [
              // Tombol shortcut 000 (sangat berguna untuk transaksi Rupiah)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: _buildButton(
                    title: '000',
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onDigitPressed('000');
                    },
                  ),
                ),
              ),
              // Tombol 0
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: _buildButton(
                    title: '0',
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onDigitPressed('0');
                    },
                  ),
                ),
              ),
              // Tombol Backspace
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: _buildBackspaceButton(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(List<_KeyData> keys) {
    return Row(
      children: keys.map((k) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: _buildButton(
              title: k.digit,
              subtitle: k.sub,
              onTap: () {
                HapticFeedback.lightImpact();
                onDigitPressed(k.digit);
              },
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildButton({
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: AppColors.primarySoft,
        highlightColor: AppColors.primarySoft.withOpacity(0.5),
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider.withOpacity(0.6), width: 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  height: 1.1,
                ),
              ),
              if (subtitle != null && subtitle.isNotEmpty)
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    letterSpacing: 1.2,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackspaceButton() {
    return Material(
      color: AppColors.surface,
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
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider.withOpacity(0.6), width: 1),
          ),
          child: const Center(
            child: Icon(
              Icons.backspace_outlined,
              size: 22,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _KeyData {
  final String digit;
  final String sub;
  _KeyData(this.digit, this.sub);
}
