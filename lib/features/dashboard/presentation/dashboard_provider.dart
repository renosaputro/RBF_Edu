import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/connectivity_service.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../subjects/domain/lesson_model.dart';
import '../../subjects/presentation/subjects_provider.dart';

final recommendedLessonsProvider =
    FutureProvider<List<LessonModel>>((ref) async {
  final user = ref.watch(authProvider).user;
  final uid = ref.watch(activeUserIdProvider);
  final isOnline = ref.watch(connectivityProvider).isOnline;
  final jenjang = user?.jenjang ?? 'SMP';
  final kelas = user?.kelas ?? 7;
  return ref.read(subjectRepositoryProvider).getRecommendedLessons(
        jenjang,
        kelas,
        offlineOnly: !isOnline,
        userId: uid,
      );
});
