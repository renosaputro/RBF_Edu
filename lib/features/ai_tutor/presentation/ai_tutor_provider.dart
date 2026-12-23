import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/connectivity_service.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../progress/presentation/progress_provider.dart';
import '../../subjects/domain/subject_model.dart';
import '../../subjects/presentation/subjects_provider.dart';
import '../data/ai_tutor_repository.dart';
import '../domain/chat_message_model.dart';

class AiTutorState {
  final List<ChatSessionModel> sessions;
  final ChatSessionModel? currentSession;
  final List<ChatMessageModel> messages;
  final bool isLoading;
  final bool isSending;
  final String? errorMessage;

  const AiTutorState({
    this.sessions = const [],
    this.currentSession,
    this.messages = const [],
    this.isLoading = false,
    this.isSending = false,
    this.errorMessage,
  });

  bool get canSaveToSubject =>
      AiTutorRepository.filterEducationalPairs(messages).isNotEmpty;

  AiTutorState copyWith({
    List<ChatSessionModel>? sessions,
    ChatSessionModel? currentSession,
    List<ChatMessageModel>? messages,
    bool? isLoading,
    bool? isSending,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AiTutorState(
      sessions: sessions ?? this.sessions,
      currentSession: currentSession ?? this.currentSession,
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AiTutorNotifier extends StateNotifier<AiTutorState> {
  AiTutorNotifier(this._repo, this._ref)
      : super(const AiTutorState(isLoading: true)) {
    Future.microtask(init);
  }

  final AiTutorRepository _repo;
  final Ref _ref;
  final _uuid = const Uuid();

  Future<void> init() async {
    final userId = _ref.read(authProvider).user?.uid ?? 'local';
    final sessions = await _repo.getSessions(userId);
    if (sessions.isNotEmpty) {
      final active = sessions.first;
      final msgs = await _repo.getMessages(userId, active.id);
      state = state.copyWith(
        sessions: sessions,
        currentSession: active,
        messages: msgs,
        isLoading: false,
      );
    } else {
      await startNewSession();
    }
  }

  Future<void> startNewSession() async {
    final userId = _ref.read(authProvider).user?.uid ?? 'local';
    final now = DateTime.now();
    final session = ChatSessionModel(
      id: _uuid.v4(),
      userId: userId,
      title: 'Obrolan Baru',
      createdAt: now,
      updatedAt: now,
    );
    await _repo.saveSession(session);
    final sessions = await _repo.getSessions(userId);
    state = state.copyWith(
      sessions: sessions,
      currentSession: session,
      messages: [],
      isLoading: false,
    );
  }

  Future<void> selectSession(ChatSessionModel session) async {
    final userId = _ref.read(authProvider).user?.uid ?? 'local';
    final msgs = await _repo.getMessages(userId, session.id);
    state = state.copyWith(
      currentSession: session,
      messages: msgs,
    );
  }

  Future<void> deleteSession(String sessionId) async {
    final userId = _ref.read(authProvider).user?.uid ?? 'local';
    await _repo.deleteSession(sessionId);
    final sessions = await _repo.getSessions(userId);
    if (sessions.isEmpty) {
      await startNewSession();
    } else {
      final active = state.currentSession?.id == sessionId
          ? sessions.first
          : (state.currentSession ?? sessions.first);
      final msgs = await _repo.getMessages(userId, active.id);
      state = state.copyWith(
        sessions: sessions,
        currentSession: active,
        messages: msgs,
      );
    }
  }

  Future<bool> sendQuestion(
    String prompt, {
    String? imagePath,
  }) async {
    final trimmed = prompt.trim();
    final hasImage = imagePath != null && imagePath.trim().isNotEmpty;
    if ((trimmed.isEmpty && !hasImage) || state.isSending) return false;
    final effectivePrompt = trimmed.isNotEmpty
        ? trimmed
        : 'Tolong baca dan jelaskan isi atau langkah penyelesaian soal pada gambar ini.';

    final isOnline = _ref.read(connectivityProvider).isOnline;
    if (!isOnline) {
      state = state.copyWith(
        errorMessage:
            'AI Tutor tidak tersedia saat offline. Hubungkan internet terlebih dahulu.',
      );
      return false;
    }

    final user = _ref.read(authProvider).user;
    final userId = user?.uid ?? 'local';
    final jenjang = user?.jenjang ?? 'SMP';
    final kelas = user?.kelas ?? 7;

    if (state.currentSession == null) {
      await startNewSession();
    }
    var session = state.currentSession!;

    final subjects = await _ref
        .read(subjectRepositoryProvider)
        .getSubjects(jenjang: jenjang, kelas: kelas, userId: userId);

    state = state.copyWith(isSending: true, clearError: true);
    try {
      final aiMsg = await _repo.askTutor(
        sessionId: session.id,
        userId: userId,
        prompt: effectivePrompt,
        jenjang: jenjang,
        kelas: kelas,
        isOnline: isOnline,
        availableSubjects: subjects,
        imagePath: imagePath,
      );

      final newTitle = session.title == 'Obrolan Baru'
          ? (effectivePrompt.length > 36
              ? '${effectivePrompt.substring(0, 33)}...'
              : effectivePrompt)
          : session.title;
      session = session.copyWith(
        title: newTitle,
        detectedSubjectName: aiMsg.subjectTag ?? session.detectedSubjectName,
        updatedAt: DateTime.now(),
      );
      await _repo.saveSession(session);

      final msgs = await _repo.getMessages(userId, session.id);
      final sessions = await _repo.getSessions(userId);
      state = state.copyWith(
        sessions: sessions,
        currentSession: session,
        messages: msgs,
        isSending: false,
        clearError: true,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSending: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }

  Future<AiSessionSummaryResult?> analyzeCurrentSession() async {
    if (state.messages.isEmpty) return null;
    final user = _ref.read(authProvider).user;
    final userId = user?.uid ?? 'local';
    final jenjang = user?.jenjang ?? 'SMP';
    final kelas = user?.kelas ?? 7;
    final isOnline = _ref.read(connectivityProvider).isOnline;
    final subjects = await _ref
        .read(subjectRepositoryProvider)
        .getSubjects(jenjang: jenjang, kelas: kelas, userId: userId);

    return _repo.analyzeAndSummarizeSession(
      messages: state.messages,
      availableSubjects: subjects,
      jenjang: jenjang,
      kelas: kelas,
      isOnline: isOnline,
    );
  }

  Future<void> saveAnalyzedLesson({
    required SubjectModel subject,
    required String title,
    required AiSessionSummaryResult analysis,
  }) async {
    final userId = _ref.read(activeUserIdProvider);
    final alignedQuizzes = _repo.alignQuizzesForTitle(
      newTitle: title,
      targetSubject: subject,
      analysis: analysis,
    );
    await _ref.read(subjectRepositoryProvider).saveAiResultToSubject(
          subject: subject,
          title: title,
          summary: analysis.summary,
          contentMarkdown: analysis.contentMarkdown,
          quizQuestions: alignedQuizzes,
          userId: userId,
        );
    _ref.invalidate(lessonsBySubjectProvider(subject.id));
    _ref.invalidate(subjectsListProvider);
    _ref.invalidate(downloadedLessonsProvider);
    _ref.invalidate(progressStatsProvider);
  }
}

final aiTutorRepositoryProvider = Provider<AiTutorRepository>((ref) {
  return AiTutorRepository();
});

final aiTutorProvider =
    StateNotifierProvider<AiTutorNotifier, AiTutorState>((ref) {
  ref.watch(activeUserIdProvider);
  return AiTutorNotifier(ref.read(aiTutorRepositoryProvider), ref);
});
