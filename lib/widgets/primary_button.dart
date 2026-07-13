import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import 'animations.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final Gradient? gradient;
  final Color? textColor;
  final IconData? icon;
  final bool dense;
  const PrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.loading = false,
    this.gradient,
    this.textColor,
    this.icon,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: loading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: dense ? 42 : 56,
        padding: dense ? const EdgeInsets.symmetric(horizontal: 12) : null,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: gradient ?? AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(dense ? 16 : 22),
          boxShadow: [
            BoxShadow(
              color: (gradient == null ? AppColors.primary : AppColors.gold)
                  .withOpacity(0.28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: loading
            ? SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.4, color: textColor ?? Colors.white))
            : Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: textColor ?? Colors.white),
                  const SizedBox(width: 8),
                ],
                Text(label,
                    style: AppText.button
                        .copyWith(color: textColor ?? Colors.white)),
              ]),
      ),
    );
  }
}
