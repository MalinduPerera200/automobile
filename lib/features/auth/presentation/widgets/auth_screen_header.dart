import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class AuthScreenHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData? icon;

  const AuthScreenHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDarkMode ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final subtitleColor = isDarkMode ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final iconBgColor = isDarkMode ? AppColors.darkPrimary : AppColors.primary;
    final iconColor = isDarkMode ? AppColors.darkPrimary : AppColors.primary;

    return Column(
      children: [
        if (icon != null) ...[
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: iconBgColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              size: 40,
              color: iconColor,
            ),
          ),
          const SizedBox(height: 32),
        ],
        Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: titleColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: subtitleColor,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
