import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../subjects/presentation/subjects_provider.dart';
import '../domain/progress_stats_model.dart';

final progressStatsProvider = FutureProvider<ProgressStatsModel>((ref) async {
  final user = ref.watch(authProvider).user;
  if (user == null) {
    throw Exception('Pengguna belum masuk.');
  }
  return ref.read(subjectRepositoryProvider).getProgressStats(user);
});
