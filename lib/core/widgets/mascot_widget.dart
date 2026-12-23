import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

class MascotEyes extends StatelessWidget {
  const MascotEyes({
    super.key,
    this.size = 26,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SingleEye(size: size),
        SizedBox(width: size * 0.08),
        _SingleEye(size: size),
      ],
    );
  }
}

class _SingleEye extends StatelessWidget {
  const _SingleEye({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * 1.15,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size),
        border: Border.all(color: const Color(0xFF1E293B), width: 1.8),
      ),
      child: Align(
        alignment: const Alignment(0.2, 0.15),
        child: Container(
          width: size * 0.45,
          height: size * 0.45,
          decoration: const BoxDecoration(
            color: Color(0xFF1E293B),
            shape: BoxShape.circle,
          ),
          child: Align(
            alignment: const Alignment(-0.4, -0.4),
            child: Container(
              width: size * 0.15,
              height: size * 0.15,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RbfEduIcon extends StatelessWidget {
  const RbfEduIcon({
    super.key,
    this.size = 76,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.24),
      child: Image.asset(
        'assets/images/rbf_edu_icon.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        semanticLabel: AppConstants.appName,
      ),
    );
  }
}

class RbfEduLogo extends StatelessWidget {
  const RbfEduLogo({
    super.key,
    this.iconSize = 112,
    this.showTagline = true,
  });

  final double iconSize;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!isDark) {
      return Image.asset(
        'assets/images/rbf_edu_logo.png',
        width: iconSize * 2.1,
        fit: BoxFit.contain,
        semanticLabel: '${AppConstants.appName} - ${AppConstants.appTagline}',
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RbfEduIcon(size: iconSize),
        const SizedBox(height: 16),
        RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
            children: const [
              TextSpan(text: 'RBF ', style: TextStyle(color: Colors.white)),
              TextSpan(
                text: 'Edu',
                style: TextStyle(color: AppColors.starAmber),
              ),
            ],
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 6),
          Text(
            AppConstants.appTagline,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondaryDark,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ],
    );
  }
}
