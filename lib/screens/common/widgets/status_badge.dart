import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  factory StatusBadge.openNow() {
    return const StatusBadge(
      label: 'مفتوح الآن',
      backgroundColor: AppColors.successGreenLight,
      textColor: AppColors.successGreen,
      icon: Icons.circle,
    );
  }

  factory StatusBadge.closedNow({String? label}) {
    return StatusBadge(
      label: label ?? 'مغلق حالياً',
      backgroundColor: AppColors.dangerRedLight,
      textColor: AppColors.dangerRed,
      icon: Icons.circle,
    );
  }

  factory StatusBadge.verified() {
    return const StatusBadge(
      label: 'طبيب معتمد وموثق',
      backgroundColor: AppColors.primaryTealLight,
      textColor: AppColors.primaryTeal,
      icon: Icons.verified_rounded,
    );
  }

  factory StatusBadge.pending() {
    return const StatusBadge(
      label: 'قيد مراجعة الإدارة',
      backgroundColor: AppColors.warningAmberLight,
      textColor: AppColors.warningAmber,
      icon: Icons.hourglass_top_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: icon == Icons.circle ? 7 : 14,
              color: textColor,
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
