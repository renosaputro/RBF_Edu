import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/database/material_quiz_builder.dart';
import '../../../core/database/seed_data.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/services/mysql_api_service.dart';
import '../../auth/domain/user_model.dart';
import '../../progress/domain/progress_stats_model.dart';
import '../domain/lesson_model.dart';
import '../domain/quiz_model.dart';
import '../domain/subject_model.dart';

class SubjectRepository {
  final _uuid = const Uuid();

  String _scopedKey(String baseKey, String userId) {
    final normalized = userId.trim().isEmpty ? 'local' : userId.trim();
    return '${baseKey}_$normalized';
  }

  Future<Set<String>> _getStringSet(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(key) ?? []).toSet();
  }

  Future<void> _saveStringSet(String key, Set<String> values) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, values.toList());
  }

  Future<List<SubjectModel>> _getCustomSubjects(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw =
        prefs.getString(_scopedKey(AppConstants.prefCustomSubjectsJson, userId));
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => SubjectModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<SubjectModel> createCustomSubject({
    required String name,
    required String jenjang,
    required int kelas,
    String userId = 'local',
    String iconKey = 'school',
    int colorHex = 0xFF1E3A8A,
  }) async {
    final cleanName = name.trim();
    final existing = await _getCustomSubjects(userId);
    final all = [...SeedData.subjects, ...existing];
    for (final s in all) {
      if (s.jenjang == jenjang &&
          s.kelas == kelas &&
          s.name.toLowerCase() == cleanName.toLowerCase()) {
        return s;
      }
    }

    final created = SubjectModel(
      id: 'custom_${_uuid.v4()}',
      name: cleanName,
      jenjang: jenjang,
      kelas: kelas,
      description: 'Mapel kustom',
      iconKey: iconKey,
      colorHex: colorHex,
    );

    final prefs = await SharedPreferences.getInstance();
    final updated = [...existing, created];
    await prefs.setString(
      _scopedKey(AppConstants.prefCustomSubjectsJson, userId),
      jsonEncode(updated.map((e) => e.toMap()).toList()),
    );
    return created;
  }

  Future<List<LessonModel>> _getCustomLessons(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw =
        prefs.getString(_scopedKey(AppConstants.prefCustomLessonsJson, userId));
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => LessonModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<LessonModel>> _getAllLessons({String userId = 'local'}) async {
    final completedIds =
        await _getStringSet(_scopedKey(AppConstants.prefCompletedIds, userId));
    final bookmarkedIds =
        await _getStringSet(_scopedKey(AppConstants.prefBookmarkedIds, userId));
    final downloadedLessonIds = await _getStringSet(
      _scopedKey(AppConstants.prefDownloadedLessonIds, userId),
    );
    final customLessons = await _getCustomLessons(userId);

    final combined = [...SeedData.lessons, ...customLessons];
    return combined.map((l) {
      return l.copyWith(
        isCompleted: completedIds.contains(l.id),
        isBookmarked: bookmarkedIds.contains(l.id),
        isDownloaded: downloadedLessonIds.contains(l.id),
      );
    }).toList();
  }

  Future<List<SubjectModel>> getSubjects({
    String? jenjang,
    int? kelas,
    String userId = 'local',
  }) async {
    final allLessons = await _getAllLessons(userId: userId);
    final customSubjects = await _getCustomSubjects(userId);

    final combinedSubjects = [...customSubjects.reversed, ...SeedData.subjects];
    final filtered = combinedSubjects.where((s) {
      if (jenjang != null && jenjang != 'Semua' && s.jenjang != jenjang) {
        return false;
      }
      if (kelas != null && kelas > 0 && s.kelas != kelas) {
        return false;
      }
      return true;
    });

    return filtered.map((s) {
      final lessonsForSubject =
          allLessons.where((l) => l.subjectId == s.id).toList();
      final completed =
          lessonsForSubject.where((l) => l.isCompleted).length;
      final isFullyDownloaded = lessonsForSubject.isNotEmpty &&
          lessonsForSubject.every((l) => l.isDownloaded);
      return s.copyWith(
        totalLessons: lessonsForSubject.length,
        completedLessons: completed,
        isDownloaded: isFullyDownloaded,
      );
    }).toList();
  }

  Future<SubjectModel?> getSubjectById(
    String subjectId, {
    String userId = 'local',
  }) async {
    final all = await getSubjects(userId: userId);
    for (final s in all) {
      if (s.id == subjectId) return s;
    }
    return null;
  }

  Future<List<LessonModel>> getLessonsForSubject(
    String subjectId, {
    String userId = 'local',
  }) async {
    final all = await _getAllLessons(userId: userId);
    final list = all.where((l) => l.subjectId == subjectId).toList();
    list.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return list;
  }

  Future<LessonModel?> getLessonById(
    String lessonId, {
    String userId = 'local',
  }) async {
    final all = await _getAllLessons(userId: userId);
    for (final l in all) {
      if (l.id == lessonId) return l;
    }
    return null;
  }

  Future<List<LessonModel>> getBookmarkedLessons({
    String userId = 'local',
  }) async {
    final all = await _getAllLessons(userId: userId);
    return all.where((l) => l.isBookmarked).toList();
  }

  Future<List<LessonModel>> getDownloadedLessons({
    String userId = 'local',
  }) async {
    final all = await _getAllLessons(userId: userId);
    final list = all.where((l) => l.isDownloaded).toList();
    list.sort((a, b) {
      final k = a.kelas.compareTo(b.kelas);
      if (k != 0) return k;
      final s = a.subjectId.compareTo(b.subjectId);
      if (s != 0) return s;
      return a.orderIndex.compareTo(b.orderIndex);
    });
    return list;
  }

  Future<List<LessonModel>> getRecommendedLessons(
    String jenjang,
    int kelas, {
    bool offlineOnly = false,
    String userId = 'local',
  }) async {
    final all = await _getAllLessons(userId: userId);
    if (offlineOnly) {
      final offlineInClass = all
          .where((l) =>
              l.isDownloaded &&
              l.jenjang == jenjang &&
              l.kelas == kelas &&
              !l.isCompleted)
          .take(4)
          .toList();
      if (offlineInClass.isNotEmpty) return offlineInClass;
      return all.where((l) => l.isDownloaded).take(4).toList();
    }

    final recs = all
        .where((l) => l.jenjang == jenjang && l.kelas == kelas && !l.isCompleted)
        .take(4)
        .toList();
    if (recs.isNotEmpty) return recs;
    return all.where((l) => l.jenjang == jenjang).take(4).toList();
  }

  Future<LessonModel> saveAiResultToSubject({
    required SubjectModel subject,
    required String title,
    required String summary,
    required String contentMarkdown,
    List<QuizQuestionModel> quizQuestions = const [],
    String userId = 'local',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await _getCustomLessons(userId);
    final lessonId = 'ai_${_uuid.v4()}';
    final newLesson = LessonModel(
      id: lessonId,
      subjectId: subject.id,
      title: title,
      jenjang: subject.jenjang,
      kelas: subject.kelas,
      orderIndex: 99 + existing.length,
      durationMinutes: 6,
      summary: summary,
      contentMarkdown: contentMarkdown,
      isDownloaded: true,
      isAiSaved: true,
    );

    final updated = [...existing, newLesson];
    await prefs.setString(
      _scopedKey(AppConstants.prefCustomLessonsJson, userId),
      jsonEncode(updated.map((e) => e.toMap()).toList()),
    );

    final downloadedKey =
        _scopedKey(AppConstants.prefDownloadedLessonIds, userId);
    final downloadedSet = await _getStringSet(downloadedKey);
    downloadedSet.add(lessonId);
    await _saveStringSet(downloadedKey, downloadedSet);

    if (quizQuestions.isNotEmpty) {
      final quizzesKey =
          _scopedKey(AppConstants.prefCustomQuizzesJson, userId);
      final rawQuizzes = prefs.getString(quizzesKey);
      final existingQuizzes = rawQuizzes == null || rawQuizzes.isEmpty
          ? <dynamic>[]
          : jsonDecode(rawQuizzes) as List<dynamic>;
      final boundQuizzes = quizQuestions.asMap().entries.map((entry) {
        final q = entry.value;
        return QuizQuestionModel(
          id: 'q_${lessonId}_${entry.key + 1}',
          lessonId: lessonId,
          type: q.type,
          question: q.question,
          options: q.options,
          correctIndex: q.correctIndex,
          explanation: q.explanation,
        ).toMap();
      }).toList();

      await prefs.setString(
        quizzesKey,
        jsonEncode([...existingQuizzes, ...boundQuizzes]),
      );
    }

    final mysql = MysqlApiService.instance;
    if (mysql.isRemoteConfigured) {
      try {
        await mysql.post(
          '/api/lessons/save-ai',
          {
            'id': newLesson.id,
            'subjectId': newLesson.subjectId,
            'subjectName': subject.name,
            'subjectDescription': subject.description,
            'subjectIconKey': subject.iconKey,
            'subjectColorHex': subject.colorHex,
            'title': newLesson.title,
            'jenjang': newLesson.jenjang,
            'kelas': newLesson.kelas,
            'summary': newLesson.summary,
            'contentMarkdown': newLesson.contentMarkdown,
          },
          withAuth: true,
        );
      } catch (_) {}
    }

    return newLesson;
  }

  Future<bool> toggleBookmark(String lessonId, String userId) async {
    final key = _scopedKey(AppConstants.prefBookmarkedIds, userId);
    final set = await _getStringSet(key);
    final next = !set.contains(lessonId);
    if (next) {
      set.add(lessonId);
    } else {
      set.remove(lessonId);
    }
    await _saveStringSet(key, set);
    return next;
  }

  Future<void> markLessonCompleted(String lessonId, String userId) async {
    final lesson = await getLessonById(lessonId, userId: userId);
    if (lesson == null) return;

    final key = _scopedKey(AppConstants.prefCompletedIds, userId);
    final set = await _getStringSet(key);
    set.add(lessonId);
    await _saveStringSet(key, set);

    await _logStudyMinutes(userId, lesson.durationMinutes);

    final mysql = MysqlApiService.instance;
    if (mysql.isRemoteConfigured) {
      try {
        await mysql.post(
          '/api/progress/lesson',
          {'lessonId': lessonId, 'isCompleted': true, 'isBookmarked': lesson.isBookmarked},
          withAuth: true,
        );
        return;
      } catch (_) {}
    }

    await _enqueueSync(
      userId: userId,
      entityType: 'lessonProgress',
      entityId: lessonId,
      payload: {
        'lessonId': lessonId,
        'isCompleted': true,
        'isBookmarked': lesson.isBookmarked,
      },
    );
  }

  Future<void> setSubjectOffline(
    String subjectId,
    bool download, {
    String userId = 'local',
  }) async {
    final key = _scopedKey(AppConstants.prefDownloadedLessonIds, userId);
    final set = await _getStringSet(key);
    final lessons = await getLessonsForSubject(subjectId, userId: userId);
    final ids = lessons.map((l) => l.id);
    if (download) {
      set.addAll(ids);
    } else {
      set.removeAll(ids);
    }
    await _saveStringSet(key, set);
  }

  Future<int> setAllSubjectsOfflineForClass(
    String jenjang,
    int kelas,
    bool download, {
    String userId = 'local',
  }) async {
    final key = _scopedKey(AppConstants.prefDownloadedLessonIds, userId);
    final set = await _getStringSet(key);
    final subjects =
        await getSubjects(jenjang: jenjang, kelas: kelas, userId: userId);
    final subjectIds = subjects.map((s) => s.id).toSet();
    final allLessons = await _getAllLessons(userId: userId);
    final targetLessonIds = allLessons
        .where((l) => subjectIds.contains(l.subjectId))
        .map((l) => l.id);
    if (download) {
      set.addAll(targetLessonIds);
    } else {
      set.removeAll(targetLessonIds);
    }
    await _saveStringSet(key, set);
    return subjects.length;
  }

  Future<void> removeOfflineLesson(
    String lessonId, {
    String userId = 'local',
  }) async {
    final key = _scopedKey(AppConstants.prefDownloadedLessonIds, userId);
    final set = await _getStringSet(key);
    set.remove(lessonId);
    await _saveStringSet(key, set);
  }

  Future<List<QuizQuestionModel>> getQuizQuestions(
    String lessonId, {
    String userId = 'local',
  }) async {
    final seeded =
        SeedData.quizQuestions.where((q) => q.lessonId == lessonId).toList();
    if (seeded.isNotEmpty) return seeded;

    final prefs = await SharedPreferences.getInstance();
    final raw =
        prefs.getString(_scopedKey(AppConstants.prefCustomQuizzesJson, userId));
    if (raw != null && raw.isNotEmpty) {
      final list = jsonDecode(raw) as List<dynamic>;
      final saved = list
          .map((e) => QuizQuestionModel.fromMap(e as Map<String, dynamic>))
          .where((q) => q.lessonId == lessonId)
          .toList();
      if (saved.isNotEmpty) return saved;
    }

    final lesson = await getLessonById(lessonId, userId: userId);
    if (lesson == null) return [];
    return MaterialQuizBuilder.buildFromMaterial(
      topicTitle: lesson.title,
      materialText: lesson.contentMarkdown,
      count: 10,
    );
  }

  Future<List<QuizAttemptModel>> _getAttempts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefQuizAttemptsJson);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => QuizAttemptModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<QuizAttemptModel> submitQuizAttempt({
    required String userId,
    required LessonModel lesson,
    required int correctCount,
    required int totalQuestions,
    required bool isOnline,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final score = totalQuestions == 0
        ? 0
        : ((correctCount / totalQuestions) * 100).round();

    bool syncedNow = false;
    var attempt = QuizAttemptModel(
      id: _uuid.v4(),
      userId: userId,
      lessonId: lesson.id,
      lessonTitle: lesson.title,
      subjectId: lesson.subjectId,
      score: score,
      correctCount: correctCount,
      totalQuestions: totalQuestions,
      isSynced: false,
      createdAt: DateTime.now(),
    );

    if (isOnline) {
      final mysql = MysqlApiService.instance;
      if (mysql.isRemoteConfigured) {
        try {
          await mysql.post(
            '/api/quizzes/attempt',
            attempt.toFirestore(),
            withAuth: true,
          );
          syncedNow = true;
        } catch (_) {}
      }
      final firestore = FirebaseService.instance.firestore;
      if (firestore != null) {
        try {
          await firestore
              .collection('users')
              .doc(userId)
              .collection('quizAttempts')
              .doc(attempt.id)
              .set(attempt.toFirestore());
          syncedNow = true;
        } catch (_) {}
      }
      if (!mysql.isRemoteConfigured && firestore == null) {
        syncedNow = true;
      }
    }

    attempt = QuizAttemptModel(
      id: attempt.id,
      userId: attempt.userId,
      lessonId: attempt.lessonId,
      lessonTitle: attempt.lessonTitle,
      subjectId: attempt.subjectId,
      score: attempt.score,
      correctCount: attempt.correctCount,
      totalQuestions: attempt.totalQuestions,
      isSynced: syncedNow,
      createdAt: attempt.createdAt,
    );

    final existing = await _getAttempts();
    final next = [attempt, ...existing];
    await prefs.setString(
      AppConstants.prefQuizAttemptsJson,
      jsonEncode(next.map((e) => e.toMap()).toList()),
    );
    await _logStudyMinutes(userId, 5);
    return attempt;
  }

  Future<ProgressStatsModel> getProgressStats(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final subjects = await getSubjects(
      jenjang: user.jenjang,
      kelas: user.kelas,
      userId: user.uid,
    );

    final totalLessons =
        subjects.fold<int>(0, (sum, s) => sum + s.totalLessons);
    final completedLessons =
        subjects.fold<int>(0, (sum, s) => sum + s.completedLessons);

    final allAttempts = await _getAttempts();
    final attempts = allAttempts.where((a) => a.userId == user.uid).toList();

    final avgScore = attempts.isEmpty
        ? 0.0
        : attempts.map((a) => a.score).reduce((a, b) => a + b) /
            attempts.length;

    final allLessons = await _getAllLessons(userId: user.uid);
    final downloadedCount = allLessons.where((l) => l.isDownloaded).length;

    final pendingQuiz = attempts.where((a) => !a.isSynced).length;
    final rawQueue =
        prefs.getString(_scopedKey(AppConstants.prefSyncQueueJson, user.uid));
    final pendingQueue =
        rawQueue == null ? 0 : (jsonDecode(rawQueue) as List).length;

    final rawLogs = prefs.getString(AppConstants.prefStudyLogsJson);
    final logsMap = rawLogs == null
        ? <String, dynamic>{}
        : jsonDecode(rawLogs) as Map<String, dynamic>;

    final weeklyMinutes = <int>[];
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final key =
          '${user.uid}_${DateFormat('yyyy-MM-dd').format(now.subtract(Duration(days: i)))}';
      weeklyMinutes.add((logsMap[key] as num?)?.toInt() ?? 0);
    }

    return ProgressStatsModel(
      completedLessons: completedLessons,
      totalLessons: totalLessons,
      averageQuizScore: avgScore,
      totalQuizzesTaken: attempts.length,
      streakDays: user.streakDays,
      totalStudyMinutes: user.totalStudyMinutes,
      xpPoints: user.xpPoints,
      downloadedLessonsCount: downloadedCount,
      pendingSyncCount: pendingQuiz + pendingQueue,
      weeklyMinutes: weeklyMinutes,
      subjects: subjects,
      recentAttempts: attempts.take(6).toList(),
    );
  }

  Future<void> _logStudyMinutes(String userId, int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    final rawLogs = prefs.getString(AppConstants.prefStudyLogsJson);
    final logsMap = rawLogs == null
        ? <String, dynamic>{}
        : jsonDecode(rawLogs) as Map<String, dynamic>;

    final key = '${userId}_${DateFormat('yyyy-MM-dd').format(DateTime.now())}';
    final current = (logsMap[key] as num?)?.toInt() ?? 0;
    logsMap[key] = current + minutes;
    await prefs.setString(AppConstants.prefStudyLogsJson, jsonEncode(logsMap));
  }

  Future<void> _enqueueSync({
    required String userId,
    required String entityType,
    required String entityId,
    required Map<String, dynamic> payload,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _scopedKey(AppConstants.prefSyncQueueJson, userId);
    final rawQueue = prefs.getString(key);
    final list = rawQueue == null
        ? <dynamic>[]
        : jsonDecode(rawQueue) as List<dynamic>;
    list.add({
      'id': _uuid.v4(),
      'entity_type': entityType,
      'entity_id': entityId,
      'payload': payload,
    });
    await prefs.setString(key, jsonEncode(list));
  }
}
