import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/text_sanitizer.dart';
import '../../../core/widgets/mascot_widget.dart';
import '../../../core/widgets/math_text_widget.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../subjects/domain/subject_model.dart';
import '../../subjects/presentation/subjects_provider.dart';
import 'ai_tutor_provider.dart';

class AiTutorScreen extends ConsumerStatefulWidget {
  const AiTutorScreen({super.key});

  @override
  ConsumerState<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends ConsumerState<AiTutorScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _picker = ImagePicker();
  String? _pendingImagePath;
  bool _preparingSave = false;

  final List<String> _quickPrompts = const [
    'Cara menjumlahkan pecahan',
    'Turunan fungsi aljabar',
    'Teorema Pythagoras',
  ];

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImageForChat(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      setState(() => _pendingImagePath = picked.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil gambar: $e')),
      );
    }
  }

  void _showAttachmentOptions() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih Gambar'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImageForChat(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Ambil Foto'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImageForChat(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.document_scanner_outlined),
              title: const Text('Scan OCR'),
              onTap: () {
                Navigator.pop(ctx);
                context.push('/scan-soal');
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showImagePreviewDialog(String imagePath) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: InteractiveViewer(
                child: Image.file(
                  File(imagePath),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  tooltip: 'Tutup pratinjau',
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _send([String? overrideText]) async {
    final isOnline = ref.read(connectivityProvider).isOnline;
    if (!isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('AI Tutor tidak aktif saat offline.'),
        ),
      );
      return;
    }

    final text = overrideText ?? _inputCtrl.text;
    final attachedPath = overrideText == null ? _pendingImagePath : null;
    if (text.trim().isEmpty &&
        (attachedPath == null || attachedPath.isEmpty)) {
      return;
    }

    final sent = await ref.read(aiTutorProvider.notifier).sendQuestion(
          text,
          imagePath: attachedPath,
        );
    if (!mounted) return;
    if (sent) {
      if (overrideText == null) {
        _inputCtrl.clear();
        setState(() => _pendingImagePath = null);
      }
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showHistorySheet(BuildContext context) {
    final state = ref.read(aiTutorProvider);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Riwayat Obrolan',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      ref.read(aiTutorProvider.notifier).startNewSession();
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Tab Baru'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: state.sessions.length,
                itemBuilder: (_, idx) {
                  final s = state.sessions[idx];
                  final isCurrent = s.id == state.currentSession?.id;
                  return ListTile(
                    leading: Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: isCurrent ? AppColors.primary : null,
                    ),
                    title: Text(
                      s.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight:
                            isCurrent ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${s.detectedSubjectName ?? 'Umum'} • ${DateFormat('dd MMM HH:mm').format(s.updatedAt)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                      onPressed: () {
                        Navigator.pop(ctx);
                        ref.read(aiTutorProvider.notifier).deleteSession(s.id);
                      },
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      ref.read(aiTutorProvider.notifier).selectSession(s);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _finishAndSaveSession() async {
    if (_preparingSave) return;
    setState(() => _preparingSave = true);
    final analysis = await () async {
      try {
        return await ref.read(aiTutorProvider.notifier).analyzeCurrentSession();
      } finally {
        if (mounted) setState(() => _preparingSave = false);
      }
    }();
    if (!mounted) return;
    if (analysis == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada pembahasan materi yang bisa disimpan.'),
        ),
      );
      return;
    }

    final user = ref.read(authProvider).user;
    final uid = ref.read(activeUserIdProvider);
    final jenjang = user?.jenjang ?? 'SMP';
    final kelas = user?.kelas ?? 7;
    final initialSubjects =
        await ref.read(subjectRepositoryProvider).getSubjects(
              jenjang: jenjang,
              kelas: kelas,
              userId: uid,
            );
    if (!mounted) return;

    final subjectOptions = List<SubjectModel>.from(initialSubjects);
    SubjectModel selectedSubject = analysis.detectedSubject;
    if (subjectOptions.isNotEmpty &&
        !subjectOptions.any((s) => s.id == selectedSubject.id)) {
      selectedSubject = subjectOptions.first;
    }

    final titleCtrl = TextEditingController(text: analysis.title);
    final newSubjectCtrl = TextEditingController();
    bool addingSubject = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Simpan ke Materi'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (subjectOptions.isNotEmpty)
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<SubjectModel>(
                          initialValue: subjectOptions.firstWhere(
                            (s) => s.id == selectedSubject.id,
                            orElse: () => subjectOptions.first,
                          ),
                          isExpanded: true,
                          decoration:
                              const InputDecoration(labelText: 'Mata Pelajaran'),
                          items: subjectOptions
                              .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s.name,
                                        overflow: TextOverflow.ellipsis),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setDialogState(() => selectedSubject = v);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        tooltip: 'Mapel Baru',
                        icon: Icon(
                          addingSubject
                              ? Icons.close_rounded
                              : Icons.add_circle_outline_rounded,
                        ),
                        onPressed: () {
                          setDialogState(() => addingSubject = !addingSubject);
                        },
                      ),
                    ],
                  ),
                if (addingSubject) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: newSubjectCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nama Mapel Baru',
                            hintText: 'Contoh: SPK / AHP',
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton.filledTonal(
                        tooltip: 'Buat',
                        icon: const Icon(Icons.check_rounded),
                        onPressed: () async {
                          final rawName = newSubjectCtrl.text.trim();
                          if (rawName.isEmpty) return;
                          final created = await ref
                              .read(subjectRepositoryProvider)
                              .createCustomSubject(
                                name: rawName,
                                jenjang: jenjang,
                                kelas: kelas,
                                userId: uid,
                              );
                          ref.invalidate(subjectsListProvider);
                          setDialogState(() {
                            if (!subjectOptions.any((s) => s.id == created.id)) {
                              subjectOptions.add(created);
                            }
                            selectedSubject = created;
                            addingSubject = false;
                            newSubjectCtrl.clear();
                          });
                        },
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Judul Materi'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                if (addingSubject && newSubjectCtrl.text.trim().isNotEmpty) {
                  selectedSubject = await ref
                      .read(subjectRepositoryProvider)
                      .createCustomSubject(
                        name: newSubjectCtrl.text.trim(),
                        jenjang: jenjang,
                        kelas: kelas,
                        userId: uid,
                      );
                }
                final title = titleCtrl.text.trim().isEmpty
                    ? analysis.title
                    : titleCtrl.text.trim();
                await ref.read(aiTutorProvider.notifier).saveAnalyzedLesson(
                      subject: selectedSubject,
                      title: title,
                      analysis: analysis,
                    );
                if (ctx.mounted) Navigator.pop(ctx, true);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Materi disimpan ke ${selectedSubject.name}.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aiTutorProvider);
    final user = ref.watch(authProvider).user;
    final isOnline = ref.watch(connectivityProvider).isOnline;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.currentSession?.title ?? 'AI Tutor',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${user?.jenjang ?? 'SMP'} • Kelas ${user?.kelas ?? 7}'
              '${state.currentSession?.detectedSubjectName != null ? ' • ${state.currentSession!.detectedSubjectName}' : ''}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          if (state.canSaveToSubject)
            IconButton(
              tooltip: 'Simpan ke Materi',
              icon: _preparingSave
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      Icons.bookmark_add_rounded,
                      color: isDark
                          ? AppColors.primaryDarkSurface
                          : AppColors.primary,
                    ),
              onPressed: _preparingSave ? null : _finishAndSaveSession,
            ),
          IconButton(
            tooltip: 'Tab Baru',
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: () => ref.read(aiTutorProvider.notifier).startNewSession(),
          ),
          IconButton(
            tooltip: 'Riwayat Obrolan',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => _showHistorySheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!isOnline)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 6, 16, 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.wifi_off_rounded,
                    size: 20,
                    color: isDark ? AppColors.starAmber : AppColors.warning,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'AI Tutor dinonaktifkan saat offline.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      ref.read(subjectsViewModeProvider.notifier).state =
                          SubjectsViewMode.offline;
                      GoRouter.maybeOf(context)?.go('/subjects');
                    },
                    child: const Text('Materi Offline'),
                  ),
                ],
              ),
            ),
          if (state.errorMessage != null && isOnline)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                state.errorMessage!,
                style: TextStyle(
                  color: isDark ? const Color(0xFFFCA5A5) : AppColors.error,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.messages.isEmpty
                    ? _EmptyTutorState(
                        isOnline: isOnline,
                        quickPrompts: _quickPrompts,
                        onSelectPrompt: (p) => _send(p),
                        onScanTap: () => context.push('/scan-soal'),
                      )
                    : ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: state.messages.length,
                        itemBuilder: (context, index) {
                          final msg = state.messages[index];
                          final isUser = msg.isUser;
                          return Align(
                            alignment: isUser
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.84,
                              ),
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isUser
                                    ? AppColors.primary
                                    : Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(18),
                                  topRight: const Radius.circular(18),
                                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                                  bottomRight: Radius.circular(isUser ? 4 : 18),
                                ),
                                border: isUser
                                    ? null
                                    : Border.all(
                                        color: Theme.of(context).dividerColor,
                                      ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (msg.subjectTag != null)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text(
                                        msg.subjectTag!,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isUser
                                              ? Colors.white
                                                  .withValues(alpha: 0.85)
                                              : AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  if (msg.imagePath != null &&
                                      msg.imagePath!.isNotEmpty &&
                                      !kIsWeb &&
                                      File(msg.imagePath!).existsSync())
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: GestureDetector(
                                        onTap: () => _showImagePreviewDialog(
                                          msg.imagePath!,
                                        ),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: Image.file(
                                            File(msg.imagePath!),
                                            width: double.infinity,
                                            height: 180,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (isUser)
                                    Text(
                                      msg.content,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    )
                                  else
                                    MathTextWidget(
                                      text: TextSanitizer.clean(msg.content),
                                      baseStyle: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                            fontSize: 14,
                                          ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
          if (state.isSending)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 10),
                  Text('Menjawab...'),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_pendingImagePath != null &&
                      !kIsWeb &&
                      File(_pendingImagePath!).existsSync())
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                File(_pendingImagePath!),
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: -6,
                              right: -6,
                              child: Material(
                                color: Colors.black87,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: state.isSending
                                      ? null
                                      : () => setState(
                                          () => _pendingImagePath = null),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Lampirkan Gambar',
                        icon: Icon(
                          Icons.add_photo_alternate_rounded,
                          color: isOnline ? AppColors.primary : mutedColor,
                        ),
                        onPressed: (isOnline && !state.isSending)
                            ? _showAttachmentOptions
                            : null,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _inputCtrl,
                          enabled: isOnline,
                          minLines: 1,
                          maxLines: 3,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            hintText: isOnline
                                ? 'Tanya atau kirim gambar...'
                                : 'Offline',
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: (isOnline && !state.isSending)
                            ? AppColors.primary
                            : mutedColor.withValues(alpha: 0.35),
                        child: IconButton(
                          tooltip: isOnline
                              ? 'Kirim pertanyaan'
                              : 'AI Tutor nonaktif saat offline',
                          icon: const Icon(Icons.send_rounded,
                              color: Colors.white, size: 20),
                          onPressed: (isOnline && !state.isSending)
                              ? () => _send()
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTutorState extends StatelessWidget {
  const _EmptyTutorState({
    required this.isOnline,
    required this.quickPrompts,
    required this.onSelectPrompt,
    required this.onScanTap,
  });

  final bool isOnline;
  final List<String> quickPrompts;
  final ValueChanged<String> onSelectPrompt;
  final VoidCallback onScanTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 12),
          const RbfEduIcon(size: 76),
          const SizedBox(height: 14),
          Text(
            'Tanya AI Tutor',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            isOnline
                ? 'Tanya soal atau kirim foto.'
                : 'AI Tutor nonaktif saat offline.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: isOnline ? onScanTap : null,
            icon: const Icon(Icons.document_scanner_rounded),
            label: const Text('Scan OCR'),
          ),
          const SizedBox(height: 20),
          ...quickPrompts.map((prompt) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  enabled: isOnline,
                  title: Text(prompt, style: const TextStyle(fontSize: 13.5)),
                  trailing: const Icon(Icons.arrow_forward_rounded, size: 18),
                  onTap: isOnline ? () => onSelectPrompt(prompt) : null,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
