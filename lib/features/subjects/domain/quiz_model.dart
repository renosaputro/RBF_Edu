import 'dart:convert';

enum QuizQuestionType {
  multipleChoice,
  trueFalse,
}

class QuizQuestionModel {
  final String id;
  final String lessonId;
  final QuizQuestionType type;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestionModel({
    required this.id,
    required this.lessonId,
    required this.type,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lesson_id': lessonId,
      'type': type.name,
      'question': question,
      'options_json': jsonEncode(options),
      'correct_index': correctIndex,
      'explanation': explanation,
    };
  }

  factory QuizQuestionModel.fromMap(Map<String, dynamic> map) {
    final rawOptions = jsonDecode(map['options_json'] as String) as List<dynamic>;
    return QuizQuestionModel(
      id: map['id'] as String,
      lessonId: map['lesson_id'] as String,
      type: (map['type'] as String) == QuizQuestionType.trueFalse.name
          ? QuizQuestionType.trueFalse
          : QuizQuestionType.multipleChoice,
      question: map['question'] as String,
      options: rawOptions.map((e) => e.toString()).toList(),
      correctIndex: (map['correct_index'] as num).toInt(),
      explanation: map['explanation'] as String,
    );
  }
}

class QuizAttemptModel {
  final String id;
  final String userId;
  final String lessonId;
  final String lessonTitle;
  final String subjectId;
  final int score;
  final int correctCount;
  final int totalQuestions;
  final bool isSynced;
  final DateTime createdAt;

  const QuizAttemptModel({
    required this.id,
    required this.userId,
    required this.lessonId,
    required this.lessonTitle,
    required this.subjectId,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    this.isSynced = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'lesson_id': lessonId,
      'lesson_title': lessonTitle,
      'subject_id': subjectId,
      'score': score,
      'correct_count': correctCount,
      'total_questions': totalQuestions,
      'is_synced': isSynced ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'lessonId': lessonId,
      'lessonTitle': lessonTitle,
      'subjectId': subjectId,
      'score': score,
      'correctCount': correctCount,
      'totalQuestions': totalQuestions,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory QuizAttemptModel.fromMap(Map<String, dynamic> map) {
    return QuizAttemptModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      lessonId: map['lesson_id'] as String,
      lessonTitle: map['lesson_title'] as String? ?? 'Kuis',
      subjectId: map['subject_id'] as String? ?? '',
      score: (map['score'] as num).toInt(),
      correctCount: (map['correct_count'] as num).toInt(),
      totalQuestions: (map['total_questions'] as num).toInt(),
      isSynced: (map['is_synced'] as num?)?.toInt() == 1,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
