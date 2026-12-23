import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import 'progress_provider.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  static const _weekdayNames = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  List<String> _recentDayLabels() {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      return _weekdayNames[day.weekday - 1];
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(progressStatsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activePrimary =
        isDark ? AppColors.primaryDarkSurface : AppColors.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: statsAsync.when(
        data: (stats) {
          final maxWeekly = stats.weeklyMinutes.fold<int>(10, math.max);
          final days = _recentDayLabels();
          final pct = (stats.overallProgress * 100).round();

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(progressStatsProvider),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: AppColors.starAmber.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.local_fire_department_rounded,
                            color: AppColors.starAmber,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${stats.streakDays} Hari Streak',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${stats.totalStudyMinutes} mnt • ${stats.xpPoints} XP',
                                style: const TextStyle(
                                  color: Color(0xFFE2E8F0),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ketuntasan',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${stats.completedLessons}/${stats.totalLessons} materi ($pct%)',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: stats.overallProgress,
                                    minHeight: 7,
                                    backgroundColor:
                                        activePrimary.withValues(alpha: 0.15),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        activePrimary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: activePrimary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '${stats.averageQuizScore.round()}%',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(color: activePrimary),
                                ),
                                Text(
                                  'Rata Kuis',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  Text(
                    'Aktivitas 7 Hari (Menit)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        height: 130,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: List.generate(7, (i) {
                            final mins = stats.weeklyMinutes[i];
                            final ratio = mins / maxWeekly;
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  '$mins',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  width: 24,
                                  height: math.max(8, 72 * ratio),
                                  decoration: BoxDecoration(
                                    color: mins > 0
                                        ? activePrimary
                                        : activePrimary.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  days[i],
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  Text(
                    'Progres Mapel',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: stats.subjects.map((s) {
                          final subPct = (s.progress * 100).round();
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        s.name,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '$subPct%',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.textPrimaryDark
                                            : s.color,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: s.progress,
                                    minHeight: 8,
                                    backgroundColor:
                                        s.color.withValues(alpha: 0.16),
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(s.color),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  Text(
                    'Lencana',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _BadgeTile(
                        icon: Icons.menu_book_rounded,
                        title: 'Materi Pertama',
                        unlocked: stats.completedLessons >= 1,
                        color: AppColors.eduOrange,
                      ),
                      const SizedBox(width: 10),
                      _BadgeTile(
                        icon: Icons.local_fire_department_rounded,
                        title: 'Konsisten',
                        unlocked: stats.streakDays >= 1,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      _BadgeTile(
                        icon: Icons.emoji_events_rounded,
                        title: 'Nilai >= 70',
                        unlocked: stats.averageQuizScore >= 70 &&
                            stats.totalQuizzesTaken >= 1,
                        color: AppColors.navy,
                      ),
                      const SizedBox(width: 10),
                      _BadgeTile(
                        icon: Icons.offline_pin_rounded,
                        title: 'Siap Offline',
                        unlocked: stats.downloadedLessonsCount >= 1,
                        color: AppColors.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  Text(
                    'Riwayat Kuis',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  if (stats.recentAttempts.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Belum ada riwayat kuis.'),
                      ),
                    )
                  else
                    ...stats.recentAttempts.map((attempt) {
                      final passed = attempt.score >= 70;
                      final badgeColor = isDark
                          ? (passed
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFFBBF24))
                          : (passed ? AppColors.success : AppColors.warning);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  badgeColor.withValues(alpha: 0.14),
                              child: Text(
                                '${attempt.score}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: badgeColor,
                                ),
                              ),
                            ),
                            title: Text(attempt.lessonTitle,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            subtitle: Text(
                                'Benar ${attempt.correctCount}/${attempt.totalQuestions}'),
                            trailing: Icon(
                              attempt.isSynced
                                  ? Icons.cloud_done_rounded
                                  : Icons.cloud_upload_outlined,
                              size: 18,
                              color: attempt.isSynced
                                  ? (isDark
                                      ? const Color(0xFF4ADE80)
                                      : AppColors.success)
                                  : badgeColor,
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat progres: $e')),
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({
    required this.icon,
    required this.title,
    required this.unlocked,
    required this.color,
  });

  final IconData icon;
  final String title;
  final bool unlocked;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final activeIconColor =
        isDark && color == AppColors.navy ? AppColors.starAmber : color;

    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              Icon(
                icon,
                size: 26,
                color: unlocked ? activeIconColor : muted,
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: unlocked ? FontWeight.w700 : FontWeight.w500,
                  color: unlocked ? theme.colorScheme.onSurface : muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
