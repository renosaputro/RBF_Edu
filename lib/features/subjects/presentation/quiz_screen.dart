import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/text_sanitizer.dart';
import '../../../core/widgets/math_text_widget.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../progress/presentation/progress_provider.dart';
import '../domain/lesson_model.dart';
import '../domain/quiz_model.dart';
import 'subjects_provider.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({
    super.key,
    required this.lessonId,
  });

  final String lessonId;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  List<QuizQuestionModel> _questions = [];
  LessonModel? _lesson;
  bool _loading = true;
  int _currentIndex = 0;
  int? _selectedOption;
  bool _answered = false;
  int _correctCount = 0;
  bool _finished = false;
  QuizAttemptModel? _savedAttempt;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    final repo = ref.read(subjectRepositoryProvider);
    final uid = ref.read(activeUserIdProvider);
    final lesson = await repo.getLessonById(widget.lessonId, userId: uid);
    final questions =
        await repo.getQuizQuestions(widget.lessonId, userId: uid);
    if (!mounted) return;
    setState(() {
      _lesson = lesson;
      _questions = questions;
      _loading = false;
    });
  }

  void _checkAnswer(int optionIndex) {
    if (_answered) return;
    final current = _questions[_currentIndex];
    setState(() {
      _selectedOption = optionIndex;
      _answered = true;
      if (optionIndex == current.correctIndex) {
        _correctCount++;
      }
    });
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
      });
      return;
    }

    final user = ref.read(authProvider).user;
    final isOnline = ref.read(connectivityProvider).isOnline;
    if (_lesson != null) {
      final attempt = await ref.read(subjectRepositoryProvider).submitQuizAttempt(
            userId: user?.uid ?? 'local',
            lesson: _lesson!,
            correctCount: _correctCount,
            totalQuestions: _questions.length,
            isOnline: isOnline,
          );
      await ref.read(subjectRepositoryProvider).markLessonCompleted(
            _lesson!.id,
            user?.uid ?? 'local',
          );
      await ref.read(authProvider.notifier).addStudyReward(
            minutes: 5,
            xp: 30 + (_correctCount * 10),
          );
      ref.invalidate(lessonDetailProvider(widget.lessonId));
      ref.invalidate(lessonsBySubjectProvider(_lesson!.subjectId));
      ref.invalidate(subjectsListProvider);
      ref.invalidate(progressStatsProvider);

      if (!mounted) return;
      setState(() {
        _savedAttempt = attempt;
        _finished = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kuis')),
        body: const Center(
          child: Text('Belum ada soal kuis.'),
        ),
      );
    }

    if (_finished) {
      final score = _savedAttempt?.score ?? 0;
      final synced = _savedAttempt?.isSynced ?? true;
      return Scaffold(
        appBar: AppBar(title: const Text('Hasil Kuis')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: (score >= 70 ? AppColors.success : AppColors.warning)
                        .withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    score >= 70
                        ? Icons.emoji_events_rounded
                        : Icons.thumb_up_rounded,
                    size: 52,
                    color: score >= 70 ? AppColors.success : AppColors.warning,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  score >= 70 ? 'Kerja Bagus!' : 'Terus Berlatih!',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Skor: $score / 100',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.primary,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Benar $_correctCount/${_questions.length}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (synced ? AppColors.success : AppColors.warning)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        synced
                            ? Icons.cloud_done_rounded
                            : Icons.cloud_upload_outlined,
                        size: 18,
                        color: synced ? AppColors.success : AppColors.warning,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        synced ? 'Tersinkron' : 'Tersimpan lokal',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Selesai'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final q = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Kuis (${_currentIndex + 1}/${_questions.length})'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    label: Text(
                      q.type == QuizQuestionType.trueFalse
                          ? 'Benar / Salah'
                          : 'Pilihan Ganda',
                    ),
                  ),
                  if (_lesson != null)
                    Chip(
                      label: Text(
                        _lesson!.title,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              MathTextWidget(
                text: TextSanitizer.clean(q.question),
                baseStyle: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.separated(
                  itemCount: q.options.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final isSelected = _selectedOption == idx;
                    final isCorrect = q.correctIndex == idx;
                    final optionText = TextSanitizer.clean(q.options[idx]);

                    Color? borderColor;
                    Color? bgColor;
                    if (_answered) {
                      if (isCorrect) {
                        borderColor = AppColors.success;
                        bgColor = AppColors.success.withValues(alpha: 0.12);
                      } else if (isSelected) {
                        borderColor = AppColors.error;
                        bgColor = AppColors.error.withValues(alpha: 0.12);
                      }
                    }

                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _checkAnswer(idx),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: bgColor ?? Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: borderColor ??
                                (isSelected
                                    ? AppColors.primary
                                    : Theme.of(context).dividerColor),
                            width: isSelected || (borderColor != null) ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: optionText.contains(r'$')
                                  ? MathTextWidget(
                                      text: optionText,
                                      baseStyle: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    )
                                  : Text(
                                      optionText,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                            if (_answered && isCorrect)
                              const Icon(Icons.check_circle_rounded,
                                  color: AppColors.success),
                            if (_answered && isSelected && !isCorrect)
                              const Icon(Icons.cancel_rounded,
                                  color: AppColors.error),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_answered) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pembahasan:',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.info,
                        ),
                      ),
                      const SizedBox(height: 4),
                      MathTextWidget(
                        text: TextSanitizer.clean(q.explanation),
                        baseStyle: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _nextQuestion,
                  child: Text(
                    _currentIndex + 1 < _questions.length ? 'Lanjut' : 'Hasil',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
