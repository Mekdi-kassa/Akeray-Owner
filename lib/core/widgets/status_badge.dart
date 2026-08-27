import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final Color? color;
  final Color? backgroundColor;

  const StatusBadge({
    super.key,
    required this.status,
    this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final cleanStatus = status.toLowerCase().trim();

    Color textColor;
    Color bgColor;

    if (color != null) {
      textColor = color!;
      bgColor = backgroundColor ?? color!.withValues(alpha: 0.12);
    } else {
      switch (cleanStatus) {
        case 'active':
        case 'occupied':
        case 'paid':
        case 'success':
        case 'completed':
        case 'approved':
          textColor = AppColors.success;
          bgColor = AppColors.success.withValues(alpha: 0.12);
          break;
        case 'pending':
        case 'vacant':
        case 'in_progress':
        case 'monthly':
          textColor = AppColors.warning;
          bgColor = AppColors.warning.withValues(alpha: 0.12);
          break;
        case 'suspended':
        case 'rejected':
        case 'failed':
        case 'terminated':
        case 'overdue':
        case 'inactive':
          textColor = AppColors.danger;
          bgColor = AppColors.danger.withValues(alpha: 0.12);
          break;
        default:
          textColor = AppColors.primary;
          bgColor = AppColors.primary.withValues(alpha: 0.12);
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
