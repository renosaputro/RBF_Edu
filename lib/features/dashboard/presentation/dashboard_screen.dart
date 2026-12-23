import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/mascot_widget.dart';
import '../../../core/widgets/streak_badge.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../progress/presentation/progress_provider.dart';
import '../../subjects/domain/subject_model.dart';
import '../../subjects/presentation/subjects_provider.dart';
import 'dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final statsAsync = ref.watch(progressStatsProvider);
    final subjectsAsync = ref.watch(subjectsListProvider);
    final recommendedAsync = ref.watch(recommendedLessonsProvider);
    final isOnline = ref.watch(connectivityProvider).isOnline;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(progressStatsProvider);
            ref.invalidate(recommendedLessonsProvider);
            ref.invalidate(subjectsListProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Row(
                  children: [
                    const RbfEduIcon(size: 46),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, ${user?.name ?? 'Pelajar'}',
                            style: Theme.of(context).textTheme.titleLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${user?.jenjang ?? 'SMP'} • Kelas ${user?.kelas ?? 7}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    StreakBadge(days: user?.streakDays ?? 1, compact: true),
                  ],
                ),
                const SizedBox(height: 18),

                statsAsync.when(
                  data: (stats) {
                    final pct = (stats.overallProgress * 100).round();
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 54,
                              height: 54,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CircularProgressIndicator(
                                    value: stats.overallProgress,
                                    strokeWidth: 6,
                                    backgroundColor: AppColors.primary
                                        .withValues(alpha: 0.14),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      AppColors.primary,
                                    ),
                                  ),
                                  Center(
                                    child: Text(
                                      '$pct%',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Progres Belajar',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${stats.completedLessons}/${stats.totalLessons} materi • ${stats.xpPoints} XP',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Scan Soal',
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    AppColors.primary.withValues(alpha: 0.12),
                              ),
                              icon: const Icon(
                                Icons.document_scanner_rounded,
                                color: AppColors.primary,
                              ),
                              onPressed: () => context.push('/scan-soal'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  loading: () => const SizedBox(
                    height: 84,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mata Pelajaran',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () => context.go('/subjects'),
                      child: Text(
                        subjectsAsync.valueOrNull != null
                            ? 'Semua (${subjectsAsync.valueOrNull!.length})'
                            : 'Semua',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                subjectsAsync.when(
                  data: (subjects) {
                    final top4 = subjects.take(4).toList();
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: top4.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 14,
                        childAspectRatio: 1.05,
                      ),
                      itemBuilder: (_, idx) =>
                          _PlayfulSubjectTile(subject: top4[idx]),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 22),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isOnline ? 'Lanjutkan' : 'Offline',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (!isOnline)
                      TextButton.icon(
                        onPressed: () {
                          ref.read(subjectsViewModeProvider.notifier).state =
                              SubjectsViewMode.offline;
                          GoRouter.maybeOf(context)?.go('/subjects');
                        },
                        icon: const Icon(Icons.offline_pin_rounded, size: 18),
                        label: const Text('Semua'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                recommendedAsync.when(
                  data: (lessons) {
                    if (lessons.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isOnline
                                    ? 'Semua materi selesai.'
                                    : 'Belum ada materi offline.',
                              ),
                              if (!isOnline) ...[
                                const SizedBox(height: 8),
                                TextButton.icon(
                                  onPressed: () {
                                    ref
                                        .read(subjectsViewModeProvider.notifier)
                                        .state = SubjectsViewMode.offline;
                                    GoRouter.maybeOf(context)?.go('/subjects');
                                  },
                                  icon: const Icon(Icons.offline_pin_rounded, size: 18),
                                  label: const Text('Materi Offline'),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: lessons.take(3).map((lesson) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppColors.navy.withValues(alpha: 0.12),
                                child: Icon(
                                  lesson.isDownloaded && !isOnline
                                      ? Icons.offline_pin_rounded
                                      : Icons.play_arrow_rounded,
                                  color: AppColors.navy,
                                ),
                              ),
                              title: Text(
                                lesson.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '${lesson.jenjang} Kelas ${lesson.kelas} | ${lesson.durationMinutes} mnt',
                              ),
                              trailing: const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 15),
                              onTap: () => context.push('/lesson/${lesson.id}'),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayfulSubjectTile extends StatelessWidget {
  const _PlayfulSubjectTile({required this.subject});
  final SubjectModel subject;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/subject/${subject.id}'),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.fromLTRB(14, 24, 14, 14),
            decoration: BoxDecoration(
              color: subject.color,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  subject.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: subject.progress,
                        minHeight: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.3),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${subject.completedLessons}/${subject.totalLessons} materi',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Positioned(
            top: 0,
            left: 16,
            child: MascotEyes(size: 20),
          ),
        ],
      ),
    );
  }
}
