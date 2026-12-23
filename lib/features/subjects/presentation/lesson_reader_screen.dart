import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/text_sanitizer.dart';
import '../../../core/widgets/math_text_widget.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../progress/presentation/progress_provider.dart';
import 'subjects_provider.dart';

class LessonReaderScreen extends ConsumerWidget {
  const LessonReaderScreen({
    super.key,
    required this.lessonId,
  });

  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lessonAsync = ref.watch(lessonDetailProvider(lessonId));
    final user = ref.watch(authProvider).user;
    final isOnline = ref.watch(connectivityProvider).isOnline;

    return lessonAsync.when(
      data: (lesson) {
        if (lesson == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Materi')),
            body: const Center(child: Text('Materi tidak ditemukan.')),
          );
        }

        if (!isOnline && !lesson.isDownloaded) {
          return Scaffold(
            appBar: AppBar(title: Text(lesson.title)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_rounded,
                        size: 56, color: AppColors.warning),
                    const SizedBox(height: 16),
                    Text(
                      'Belum Diunduh',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Online-kan perangkat atau unduh materi ini terlebih dulu.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              lesson.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                tooltip: 'Bookmark Materi',
                icon: Icon(
                  lesson.isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: lesson.isBookmarked ? AppColors.accent : null,
                ),
                onPressed: () async {
                  await ref
                      .read(subjectRepositoryProvider)
                      .toggleBookmark(lesson.id, user?.uid ?? 'local');
                  ref.invalidate(lessonDetailProvider(lessonId));
                  ref.invalidate(lessonsBySubjectProvider(lesson.subjectId));
                  ref.invalidate(bookmarkedLessonsProvider);
                },
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(
                            label: Text('${lesson.jenjang} • Kelas ${lesson.kelas}'),
                          ),
                          Chip(
                            avatar: const Icon(Icons.schedule_rounded, size: 16),
                            label: Text('${lesson.durationMinutes} menit'),
                          ),
                          if (lesson.isDownloaded)
                            const Chip(
                              avatar: Icon(Icons.offline_pin_rounded,
                                  size: 16, color: AppColors.success),
                              label: Text('Offline'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            TextSanitizer.clean(lesson.summary),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      MathTextWidget(
                        text: TextSanitizer.clean(lesson.contentMarkdown),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: Theme.of(context).dividerColor,
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: lesson.isCompleted
                              ? null
                              : () async {
                                  final uid = user?.uid ?? 'local';
                                  await ref
                                      .read(subjectRepositoryProvider)
                                      .markLessonCompleted(lesson.id, uid);
                                  await ref
                                      .read(authProvider.notifier)
                                      .addStudyReward(
                                        minutes: lesson.durationMinutes,
                                        xp: 25,
                                      );
                                  ref.invalidate(lessonDetailProvider(lessonId));
                                  ref.invalidate(lessonsBySubjectProvider(
                                      lesson.subjectId));
                                  ref.invalidate(subjectsListProvider);
                                  ref.invalidate(progressStatsProvider);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Selesai (+25 XP).'),
                                      ),
                                    );
                                  }
                                },
                          icon: Icon(
                            lesson.isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.check_rounded,
                          ),
                          label: const Text('Selesai'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => context.push('/quiz/${lesson.id}'),
                          icon: const Icon(Icons.quiz_rounded),
                          label: const Text('Kuis'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Materi')),
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}
