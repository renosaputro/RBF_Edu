import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/subjects/domain/quiz_model.dart';
import '../constants/app_constants.dart';
import 'connectivity_service.dart';
import 'firebase_service.dart';
import 'mysql_api_service.dart';

class SyncResult {
  final int syncedItems;
  final DateTime timestamp;
  final bool usedCloud;

  const SyncResult({
    required this.syncedItems,
    required this.timestamp,
    required this.usedCloud,
  });
}

class SyncService {
  SyncService(this._ref);
  final Ref _ref;

  Future<SyncResult> syncPendingData(String userId) async {
    final isOnline = _ref.read(connectivityProvider).isOnline;
    if (!isOnline) {
      return SyncResult(
        syncedItems: 0,
        timestamp: DateTime.now(),
        usedCloud: false,
      );
    }

    final prefs = await SharedPreferences.getInstance();
    final firestore = FirebaseService.instance.firestore;
    final mysql = MysqlApiService.instance;
    final usedCloud = firestore != null || mysql.isRemoteConfigured;

    int syncedCount = 0;

    final rawAttempts = prefs.getString(AppConstants.prefQuizAttemptsJson);
    if (rawAttempts != null) {
      final list = (jsonDecode(rawAttempts) as List<dynamic>)
          .map((e) => QuizAttemptModel.fromMap(e as Map<String, dynamic>))
          .toList();

      final updatedList = <Map<String, dynamic>>[];
      for (final attempt in list) {
        if (attempt.userId == userId && !attempt.isSynced) {
          if (mysql.isRemoteConfigured) {
            try {
              await mysql.post(
                '/api/quizzes/attempt',
                attempt.toFirestore(),
                withAuth: true,
              );
            } catch (_) {}
          }
          if (firestore != null) {
            try {
              await firestore
                  .collection('users')
                  .doc(userId)
                  .collection('quizAttempts')
                  .doc(attempt.id)
                  .set(attempt.toFirestore());
            } catch (_) {}
          }
          syncedCount++;
          updatedList.add(
            QuizAttemptModel(
              id: attempt.id,
              userId: attempt.userId,
              lessonId: attempt.lessonId,
              lessonTitle: attempt.lessonTitle,
              subjectId: attempt.subjectId,
              score: attempt.score,
              correctCount: attempt.correctCount,
              totalQuestions: attempt.totalQuestions,
              isSynced: true,
              createdAt: attempt.createdAt,
            ).toMap(),
          );
        } else {
          updatedList.add(attempt.toMap());
        }
      }
      await prefs.setString(
          AppConstants.prefQuizAttemptsJson, jsonEncode(updatedList));
    }

    final rawQueue = prefs.getString(AppConstants.prefSyncQueueJson);
    if (rawQueue != null) {
      final queue = jsonDecode(rawQueue) as List<dynamic>;
      for (final rawItem in queue) {
        final item = rawItem as Map<String, dynamic>;
        final entityType = item['entity_type'] as String;
        final entityId = item['entity_id'] as String;
        final payload = item['payload'] as Map<String, dynamic>;

        if (mysql.isRemoteConfigured && entityType == 'lessonProgress') {
          try {
            await mysql.post('/api/progress/lesson', payload, withAuth: true);
          } catch (_) {}
        }
        if (firestore != null) {
          try {
            await firestore
                .collection('users')
                .doc(userId)
                .collection(entityType)
                .doc(entityId)
                .set(payload);
          } catch (_) {}
        }
        syncedCount++;
      }
      await prefs.remove(AppConstants.prefSyncQueueJson);
    }

    return SyncResult(
      syncedItems: syncedCount,
      timestamp: DateTime.now(),
      usedCloud: usedCloud,
    );
  }
}

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(ref);
});
