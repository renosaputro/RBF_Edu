import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../progress/presentation/progress_provider.dart';
import 'subjects_provider.dart';

class SubjectDetailScreen extends ConsumerWidget {
  const SubjectDetailScreen({
    super.key,
    required this.subjectId,
  });

  final String subjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectAsync = ref.watch(subjectDetailProvider(subjectId));
    final lessonsAsync = ref.watch(lessonsBySubjectProvider(subjectId));
    final isOnline = ref.watch(connectivityProvider).isOnline;

    return Scaffold(
      appBar: AppBar(
        title: Text(subjectAsync.valueOrNull?.name ?? 'Mapel'),
      ),
      body: subjectAsync.when(
        data: (subject) {
          if (subject == null) {
            return const Center(child: Text('Mapel tidak ditemukan.'));
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: subject.color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${subject.jenjang} • Kelas ${subject.kelas}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: subject.isDownloaded
                                ? AppColors.success
                                : Colors.white,
                            foregroundColor: subject.isDownloaded
                                ? Colors.white
                                : subject.color,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                          icon: Icon(
                            subject.isDownloaded
                                ? Icons.offline_pin_rounded
                                : Icons.download_for_offline_outlined,
                            size: 18,
                          ),
                          label: Text(
                            subject.isDownloaded ? 'Offline' : 'Unduh',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                          onPressed: subject.isDownloaded
                              ? null
                              : () async {
                                  if (!isOnline) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Butuh internet untuk mengunduh.'),
                                      ),
                                    );
                                    return;
                                  }
                                  final uid = ref.read(activeUserIdProvider);
                                  await ref
                                      .read(subjectRepositoryProvider)
                                      .setSubjectOffline(
                                        subject.id,
                                        true,
                                        userId: uid,
                                      );
                                  ref.invalidate(
                                      subjectDetailProvider(subjectId));
                                  ref.invalidate(
                                      lessonsBySubjectProvider(subjectId));
                                  ref.invalidate(subjectsListProvider);
                                  ref.invalidate(downloadedLessonsProvider);
                                  ref.invalidate(progressStatsProvider);

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            '${subject.name} siap offline.'),
                                      ),
                                    );
                                  }
                                },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      subject.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subject.description,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: subject.progress,
                        minHeight: 8,
                        backgroundColor: Colors.white.withValues(alpha: 0.25),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${subject.completedLessons}/${subject.totalLessons} selesai',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: lessonsAsync.when(
                  data: (lessons) {
                    if (lessons.isEmpty) {
                      return const Center(
                        child: Text('Belum ada materi.'),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: lessons.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final lesson = lessons[index];
                        final lockedOffline = !isOnline && !lesson.isDownloaded;
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            leading: CircleAvatar(
                              backgroundColor: lesson.isCompleted
                                  ? AppColors.success.withValues(alpha: 0.15)
                                  : subject.color.withValues(alpha: 0.14),
                              child: Icon(
                                lesson.isCompleted
                                    ? Icons.check_rounded
                                    : Icons.play_arrow_rounded,
                                color: lesson.isCompleted
                                    ? AppColors.success
                                    : subject.color,
                              ),
                            ),
                            title: Text(
                              lesson.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                children: [
                                  Text(
                                      'Kelas ${lesson.kelas} • ${lesson.durationMinutes} mnt'),
                                  if (lesson.isDownloaded) ...[
                                    const SizedBox(width: 8),
                                    const Icon(Icons.offline_pin_rounded,
                                        size: 14, color: AppColors.success),
                                  ],
                                  if (lockedOffline) ...[
                                    const SizedBox(width: 8),
                                    const Icon(Icons.cloud_off_rounded,
                                        size: 14, color: AppColors.warning),
                                  ],
                                ],
                              ),
                            ),
                            trailing: IconButton(
                              icon: Icon(
                                lesson.isBookmarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                color: lesson.isBookmarked
                                    ? AppColors.accent
                                    : null,
                              ),
                              onPressed: () async {
                                final uid = ref.read(activeUserIdProvider);
                                await ref
                                    .read(subjectRepositoryProvider)
                                    .toggleBookmark(lesson.id, uid);
                                ref.invalidate(
                                    lessonsBySubjectProvider(subjectId));
                                ref.invalidate(bookmarkedLessonsProvider);
                              },
                            ),
                            onTap: () {
                              if (lockedOffline) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Materi belum diunduh.'),
                                  ),
                                );
                                return;
                              }
                              context.push('/lesson/${lesson.id}');
                            },
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
