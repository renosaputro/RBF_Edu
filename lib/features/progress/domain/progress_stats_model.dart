import '../../subjects/domain/quiz_model.dart';
import '../../subjects/domain/subject_model.dart';

class ProgressStatsModel {
  final int completedLessons;
  final int totalLessons;
  final double averageQuizScore;
  final int totalQuizzesTaken;
  final int streakDays;
  final int totalStudyMinutes;
  final int xpPoints;
  final int downloadedLessonsCount;
  final int pendingSyncCount;
  final List<int> weeklyMinutes;
  final List<SubjectModel> subjects;
  final List<QuizAttemptModel> recentAttempts;

  const ProgressStatsModel({
    required this.completedLessons,
    required this.totalLessons,
    required this.averageQuizScore,
    required this.totalQuizzesTaken,
    required this.streakDays,
    required this.totalStudyMinutes,
    required this.xpPoints,
    required this.downloadedLessonsCount,
    required this.pendingSyncCount,
    required this.weeklyMinutes,
    required this.subjects,
    required this.recentAttempts,
  });

  double get overallProgress =>
      totalLessons == 0 ? 0.0 : (completedLessons / totalLessons).clamp(0.0, 1.0);
}
