import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/subjects/presentation/subjects_provider.dart';
import '../services/connectivity_service.dart';
import '../theme/app_colors.dart';

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  void _openOfflineLessons(BuildContext context, WidgetRef ref) {
    ref.read(subjectsViewModeProvider.notifier).state =
        SubjectsViewMode.offline;
    GoRouter.maybeOf(context)?.go('/subjects');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conn = ref.watch(connectivityProvider);
    if (conn.isOnline) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? const Color(0xFFFDE68A) : const Color(0xFF78350F);

    return Semantics(
      button: true,
      label: 'Mode offline aktif. Ketuk untuk membuka daftar materi offline.',
      child: Material(
        color: AppColors.warning.withValues(alpha: 0.18),
        child: InkWell(
          onTap: () => _openOfflineLessons(context, ref),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.cloud_off_rounded, size: 18, color: textColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mode offline. Buka materi tersimpan',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Buka',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: textColor,
                        ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 18, color: textColor),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
