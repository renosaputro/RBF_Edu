import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StreakBadge extends StatelessWidget {
  const StreakBadge({
    super.key,
    required this.days,
    this.compact = false,
  });

  final int days;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            color: Color(0xFFD97706),
            size: 18,
          ),
          const SizedBox(width: 4),
          Text(
            '$days Hari',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: compact ? 12 : 13,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.accent
                  : const Color(0xFF92400E),
            ),
          ),
        ],
      ),
    );
  }
}
