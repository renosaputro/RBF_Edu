import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/database/seed_data.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../progress/presentation/progress_provider.dart';
import '../domain/subject_model.dart';
import 'subjects_provider.dart';

class SubjectsScreen extends ConsumerStatefulWidget {
  const SubjectsScreen({super.key});

  @override
  ConsumerState<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends ConsumerState<SubjectsScreen> {
  String _searchQuery = '';
  bool _isBulkDownloading = false;
  final Set<String> _dismissedOfflineIds = {};

  IconData _iconFor(String key) {
    switch (key) {
      case 'math':
        return Icons.calculate_rounded;
      case 'science':
        return Icons.science_rounded;
      case 'indonesian':
        return Icons.menu_book_rounded;
      case 'english':
        return Icons.translate_rounded;
      case 'social':
        return Icons.public_rounded;
      case 'informatics':
        return Icons.code_rounded;
      case 'civics':
        return Icons.account_balance_rounded;
      case 'art':
        return Icons.palette_rounded;
      case 'sport':
        return Icons.sports_soccer_rounded;
      case 'craft':
        return Icons.handyman_rounded;
      case 'local_lang':
        return Icons.forum_rounded;
      case 'literacy':
        return Icons.laptop_chromebook_rounded;
      default:
        return Icons.school_rounded;
    }
  }

  String _subjectLabel(String subjectId, List<SubjectModel>? activeSubjects) {
    if (activeSubjects != null) {
      for (final s in activeSubjects) {
        if (s.id == subjectId) return s.name;
      }
    }
    for (final s in SeedData.subjects) {
      if (s.id == subjectId) return s.name;
    }
    return 'Materi';
  }

  static const List<String> _customIconKeys = [
    'school',
    'math',
    'science',
    'indonesian',
    'informatics',
    'social',
  ];

  static const List<int> _customColors = [
    0xFF1E3A8A,
    0xFFD9531E,
    0xFF0D9488,
    0xFF7C3AED,
    0xFF2563EB,
    0xFFDB2777,
  ];

  Future<void> _showAddSubjectDialog(String jenjang, int kelas) async {
    final nameCtrl = TextEditingController();
    String selectedIcon = _customIconKeys.first;
    int selectedColor = _customColors.first;

    final createdName = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Mapel Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Nama Mapel',
                    hintText: 'Contoh: Bahasa Arab',
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _customIconKeys.map((key) {
                    final active = selectedIcon == key;
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setDialogState(() => selectedIcon = key),
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: active
                            ? Color(selectedColor)
                            : Color(selectedColor).withValues(alpha: 0.12),
                        child: Icon(
                          _iconFor(key),
                          size: 18,
                          color: active ? Colors.white : Color(selectedColor),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: _customColors.map((hex) {
                    final active = selectedColor == hex;
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setDialogState(() => selectedColor = hex),
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: Color(hex),
                        child: active
                            ? const Icon(Icons.check_rounded,
                                size: 16, color: Colors.white)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                final uid = ref.read(activeUserIdProvider);
                await ref.read(subjectRepositoryProvider).createCustomSubject(
                      name: name,
                      jenjang: jenjang,
                      kelas: kelas,
                      userId: uid,
                      iconKey: selectedIcon,
                      colorHex: selectedColor,
                    );
                ref.invalidate(subjectsListProvider);
                ref.invalidate(progressStatsProvider);
                if (ctx.mounted) Navigator.pop(ctx, name);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (createdName != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mapel $createdName ditambahkan.')),
      );
    }
  }

  Future<void> _downloadClassForOffline(String jenjang, int kelas) async {
    if (_isBulkDownloading) return;
    setState(() => _isBulkDownloading = true);
    try {
      final uid = ref.read(activeUserIdProvider);
      final count = await ref
          .read(subjectRepositoryProvider)
          .setAllSubjectsOfflineForClass(
            jenjang,
            kelas,
            true,
            userId: uid,
          );
      ref.invalidate(subjectsListProvider);
      ref.invalidate(downloadedLessonsProvider);
      ref.invalidate(progressStatsProvider);
      if (!mounted) return;
      setState(() => _dismissedOfflineIds.clear());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$count mapel Kelas $kelas siap offline.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isBulkDownloading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedJenjang = ref.watch(selectedJenjangFilterProvider);
    final selectedKelas = ref.watch(selectedKelasFilterProvider);
    final subjectsAsync = ref.watch(subjectsListProvider);
    final bookmarksAsync = ref.watch(bookmarkedLessonsProvider);
    final downloadedAsync = ref.watch(downloadedLessonsProvider);
    final viewMode = ref.watch(subjectsViewModeProvider);
    final isOnline = ref.watch(connectivityProvider).isOnline;

    final kelasList = AppConstants.kelasByJenjang[selectedJenjang] ?? [7, 8, 9];
    final downloadedCount = downloadedAsync.valueOrNull?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Materi'),
        actions: [
          IconButton(
            tooltip: 'Mapel Baru',
            icon: const Icon(Icons.add_rounded),
            onPressed: () =>
                _showAddSubjectDialog(selectedJenjang, selectedKelas),
          ),
          if (isOnline)
            TextButton.icon(
              onPressed: _isBulkDownloading
                  ? null
                  : () => _downloadClassForOffline(
                        selectedJenjang,
                        selectedKelas,
                      ),
              icon: _isBulkDownloading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_for_offline_outlined, size: 20),
              label: Text('Kelas $selectedKelas'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) =>
                  setState(() => _searchQuery = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: viewMode == SubjectsViewMode.offline
                    ? 'Cari materi offline...'
                    : 'Cari mapel...',
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _ModeChip(
                  label: 'Semua',
                  selected: viewMode == SubjectsViewMode.all,
                  selectedColor: AppColors.primary,
                  onSelected: () {
                    ref.read(subjectsViewModeProvider.notifier).state =
                        SubjectsViewMode.all;
                  },
                ),
                const SizedBox(width: 8),
                _ModeChip(
                  label: 'Materi Offline ($downloadedCount)',
                  icon: Icons.offline_pin_rounded,
                  selected: viewMode == SubjectsViewMode.offline,
                  selectedColor: AppColors.primary,
                  onSelected: () {
                    ref.read(subjectsViewModeProvider.notifier).state =
                        SubjectsViewMode.offline;
                  },
                ),
                const SizedBox(width: 8),
                _ModeChip(
                  label: 'Tersimpan',
                  icon: Icons.bookmark_rounded,
                  selected: viewMode == SubjectsViewMode.bookmarked,
                  selectedColor: AppColors.secondary,
                  onSelected: () {
                    ref.read(subjectsViewModeProvider.notifier).state =
                        SubjectsViewMode.bookmarked;
                  },
                ),
              ],
            ),
          ),
          if (viewMode == SubjectsViewMode.all) ...[
            const SizedBox(height: 6),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: AppConstants.jenjangList.map((j) {
                  final selected = selectedJenjang == j;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(j),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : null,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) {
                        ref.read(selectedJenjangFilterProvider.notifier).state =
                            j;
                        ref.read(selectedKelasFilterProvider.notifier).state =
                            AppConstants.kelasByJenjang[j]!.first;
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: kelasList.map((k) {
                  final selected = selectedKelas == k;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('Kelas $k'),
                      selected: selected,
                      selectedColor: AppColors.secondary,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: selected ? Colors.white : null,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) {
                        ref.read(selectedKelasFilterProvider.notifier).state =
                            k;
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Expanded(
            child: switch (viewMode) {
              SubjectsViewMode.offline => downloadedAsync.when(
                  data: (lessons) {
                    final activeSubjects = subjectsAsync.valueOrNull;
                    final filtered = lessons.where((lesson) {
                      if (_dismissedOfflineIds.contains(lesson.id)) {
                        return false;
                      }
                      if (_searchQuery.isEmpty) return true;
                      final subjName =
                          _subjectLabel(lesson.subjectId, activeSubjects)
                              .toLowerCase();
                      final hay =
                          '${lesson.title} $subjName ${lesson.jenjang} kelas ${lesson.kelas}'
                              .toLowerCase();
                      return hay.contains(_searchQuery);
                    }).toList();

                    if (lessons.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.cloud_download_outlined,
                                size: 48,
                                color: AppColors.primary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Belum ada materi offline',
                                style: Theme.of(context).textTheme.titleMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                isOnline
                                    ? 'Unduh Kelas $selectedKelas untuk akses offline.'
                                    : 'Online-kan perangkat untuk unduh materi.',
                                style: Theme.of(context).textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              if (isOnline)
                                ElevatedButton.icon(
                                  onPressed: _isBulkDownloading
                                      ? null
                                      : () => _downloadClassForOffline(
                                            selectedJenjang,
                                            selectedKelas,
                                          ),
                                  icon: const Icon(
                                      Icons.download_for_offline_rounded),
                                  label: Text('Unduh Kelas $selectedKelas'),
                                )
                              else
                                OutlinedButton(
                                  onPressed: () {
                                    ref
                                        .read(subjectsViewModeProvider.notifier)
                                        .state = SubjectsViewMode.all;
                                  },
                                  child: const Text('Semua Mapel'),
                                ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (filtered.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Materi offline "$_searchQuery" tidak ditemukan.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final lesson = filtered[i];
                        final subjName =
                            _subjectLabel(lesson.subjectId, activeSubjects);
                        return Dismissible(
                          key: ValueKey('offline_${lesson.id}'),
                          direction: DismissDirection.startToEnd,
                          background: Container(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Hapus',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          onDismissed: (_) async {
                            setState(() => _dismissedOfflineIds.add(lesson.id));
                            final uid = ref.read(activeUserIdProvider);
                            await ref
                                .read(subjectRepositoryProvider)
                                .removeOfflineLesson(lesson.id, userId: uid);
                            ref.invalidate(downloadedLessonsProvider);
                            ref.invalidate(subjectsListProvider);
                            ref.invalidate(
                                subjectDetailProvider(lesson.subjectId));
                            ref.invalidate(
                                lessonsBySubjectProvider(lesson.subjectId));
                            ref.invalidate(lessonDetailProvider(lesson.id));
                            ref.invalidate(progressStatsProvider);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${lesson.title} dihapus dari offline.',
                                ),
                              ),
                            );
                          },
                          child: Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppColors.primary.withValues(alpha: 0.12),
                                child: const Icon(
                                  Icons.offline_pin_rounded,
                                  color: AppColors.primary,
                                ),
                              ),
                              title: Text(
                                lesson.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '$subjName | ${lesson.jenjang} Kelas ${lesson.kelas} | ${lesson.durationMinutes} mnt',
                              ),
                              trailing: lesson.isCompleted
                                  ? const Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.success,
                                    )
                                  : const Icon(Icons.chevron_right_rounded),
                              onTap: () => context.push('/lesson/${lesson.id}'),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('$e')),
                ),
              SubjectsViewMode.bookmarked => bookmarksAsync.when(
                  data: (lessons) {
                    final filtered = lessons.where((lesson) {
                      if (_dismissedOfflineIds.contains(lesson.id)) {
                        return false;
                      }
                      if (_searchQuery.isEmpty) return true;
                      return lesson.title.toLowerCase().contains(_searchQuery);
                    }).toList();
                    if (filtered.isEmpty) {
                      return const Center(
                        child: Text('Belum ada materi disimpan.'),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final lesson = filtered[i];
                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.bookmark_rounded,
                              color: AppColors.accent,
                            ),
                            title: Text(
                              lesson.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              '${lesson.jenjang} Kelas ${lesson.kelas}',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => context.push('/lesson/${lesson.id}'),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('$e')),
                ),
              SubjectsViewMode.all => subjectsAsync.when(
                  data: (subjects) {
                    final filtered = subjects.where((s) {
                      if (_searchQuery.isEmpty) return true;
                      return s.name.toLowerCase().contains(_searchQuery);
                    }).toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Mata pelajaran "$_searchQuery" tidak ditemukan di $selectedJenjang Kelas $selectedKelas.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: filtered.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.05,
                      ),
                      itemBuilder: (_, index) => _SubjectGridCard(
                        subject: filtered[index],
                        icon: _iconFor(filtered[index].iconKey),
                      ),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('$e')),
                ),
            },
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      avatar: icon != null
          ? Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : selectedColor,
            )
          : null,
      label: Text(label),
      selected: selected,
      selectedColor: selectedColor,
      labelStyle: TextStyle(
        color: selected ? Colors.white : null,
        fontWeight: FontWeight.w700,
      ),
      onSelected: (_) => onSelected(),
    );
  }
}

class _SubjectGridCard extends StatelessWidget {
  const _SubjectGridCard({
    required this.subject,
    required this.icon,
  });

  final SubjectModel subject;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final pct = (subject.progress * 100).round();

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/subject/${subject.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: subject.color,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: Colors.white, size: 24),
                  ),
                  if (subject.isDownloaded)
                    const Icon(Icons.offline_pin_rounded,
                        size: 18, color: AppColors.success),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subject.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 14,
                        ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: subject.progress,
                      minHeight: 6,
                      backgroundColor: subject.color.withValues(alpha: 0.14),
                      valueColor: AlwaysStoppedAnimation<Color>(subject.color),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${subject.completedLessons}/${subject.totalLessons} • $pct%',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
