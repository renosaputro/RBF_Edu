import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/auth_provider.dart';
import '../data/subject_repository.dart';
import '../domain/lesson_model.dart';
import '../domain/subject_model.dart';

enum SubjectsViewMode { all, offline, bookmarked }

final subjectRepositoryProvider = Provider<SubjectRepository>((ref) {
  return SubjectRepository();
});

final subjectsViewModeProvider =
    StateProvider<SubjectsViewMode>((ref) => SubjectsViewMode.all);

final selectedJenjangFilterProvider = StateProvider<String>((ref) {
  final user = ref.watch(authProvider).user;
  return user?.jenjang ?? 'SMP';
});

final selectedKelasFilterProvider = StateProvider<int>((ref) {
  final user = ref.watch(authProvider).user;
  return user?.kelas ?? 7;
});

final activeUserIdProvider = Provider<String>((ref) {
  final uid = ref.watch(authProvider.select((s) => s.user?.uid));
  return (uid == null || uid.trim().isEmpty) ? 'local' : uid.trim();
});

final subjectsListProvider = FutureProvider<List<SubjectModel>>((ref) async {
  final uid = ref.watch(activeUserIdProvider);
  final jenjang = ref.watch(selectedJenjangFilterProvider);
  final kelas = ref.watch(selectedKelasFilterProvider);
  return ref
      .read(subjectRepositoryProvider)
      .getSubjects(jenjang: jenjang, kelas: kelas, userId: uid);
});

final subjectDetailProvider =
    FutureProvider.family<SubjectModel?, String>((ref, subjectId) async {
  final uid = ref.watch(activeUserIdProvider);
  return ref
      .read(subjectRepositoryProvider)
      .getSubjectById(subjectId, userId: uid);
});

final lessonsBySubjectProvider =
    FutureProvider.family<List<LessonModel>, String>((ref, subjectId) async {
  final uid = ref.watch(activeUserIdProvider);
  return ref
      .read(subjectRepositoryProvider)
      .getLessonsForSubject(subjectId, userId: uid);
});

final lessonDetailProvider =
    FutureProvider.family<LessonModel?, String>((ref, lessonId) async {
  final uid = ref.watch(activeUserIdProvider);
  return ref
      .read(subjectRepositoryProvider)
      .getLessonById(lessonId, userId: uid);
});

final bookmarkedLessonsProvider =
    FutureProvider<List<LessonModel>>((ref) async {
  final uid = ref.watch(activeUserIdProvider);
  return ref
      .read(subjectRepositoryProvider)
      .getBookmarkedLessons(userId: uid);
});

final downloadedLessonsProvider =
    FutureProvider<List<LessonModel>>((ref) async {
  final uid = ref.watch(activeUserIdProvider);
  return ref
      .read(subjectRepositoryProvider)
      .getDownloadedLessons(userId: uid);
});
