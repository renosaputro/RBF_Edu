class AppConstants {
  AppConstants._();

  static const String appName = 'RBF Edu';
  static const String appTagline = 'Raih Bintang, Fokus Belajar';

  static const List<String> jenjangList = ['SD', 'SMP', 'SMA'];

  static const Map<String, List<int>> kelasByJenjang = {
    'SD': [1, 2, 3, 4, 5, 6],
    'SMP': [7, 8, 9],
    'SMA': [10, 11, 12],
  };

  static const String prefDarkMode = 'is_dark_mode';
  static const String prefCurrentUserId = 'current_user_id';
  static const String prefAuthToken = 'mysql_auth_token';
  static const String prefUsersJson = 'cache_users_json';
  static const String prefCustomSubjectsJson = 'cache_custom_subjects_json';
  static const String prefCustomLessonsJson = 'cache_custom_lessons_json';
  static const String prefCustomQuizzesJson = 'cache_custom_quizzes_json';
  static const String prefCompletedIds = 'cache_completed_lesson_ids';
  static const String prefBookmarkedIds = 'cache_bookmarked_lesson_ids';
  static const String prefDownloadedSubjectIds = 'cache_downloaded_subject_ids';
  static const String prefDownloadedLessonIds = 'cache_downloaded_lesson_ids';
  static const String prefQuizAttemptsJson = 'cache_quiz_attempts_json';
  static const String prefChatMessagesJson = 'cache_chat_messages_json';
  static const String prefChatSessionsJson = 'cache_chat_sessions_json';
  static const String prefStudyLogsJson = 'cache_study_logs_json';
  static const String prefSyncQueueJson = 'cache_sync_queue_json';

  static const String mysqlApiUrl = String.fromEnvironment(
    'MYSQL_API_URL',
    defaultValue: '',
  );

  static const String aiTutorEndpoint = String.fromEnvironment(
    'AI_TUTOR_ENDPOINT',
    defaultValue: '',
  );

  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  static const List<String> geminiModels = [
    'gemini-3.5-flash-lite',
    'gemini-3.6-flash',
    'gemini-3.8-flash',
  ];
}
