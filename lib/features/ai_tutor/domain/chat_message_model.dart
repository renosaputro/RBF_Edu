class ChatSessionModel {
  final String id;
  final String userId;
  final String title;
  final String? detectedSubjectName;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ChatSessionModel({
    required this.id,
    required this.userId,
    required this.title,
    this.detectedSubjectName,
    required this.createdAt,
    required this.updatedAt,
  });

  ChatSessionModel copyWith({
    String? title,
    String? detectedSubjectName,
    DateTime? updatedAt,
  }) {
    return ChatSessionModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      detectedSubjectName: detectedSubjectName ?? this.detectedSubjectName,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'detected_subject_name': detectedSubjectName,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory ChatSessionModel.fromMap(Map<String, dynamic> map) {
    return ChatSessionModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String? ?? 'Obrolan Baru',
      detectedSubjectName: map['detected_subject_name'] as String?,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class ChatMessageModel {
  final String id;
  final String sessionId;
  final String userId;
  final bool isUser;
  final String content;
  final String? subjectId;
  final String? subjectTag;
  final String? imagePath;
  final DateTime createdAt;

  const ChatMessageModel({
    required this.id,
    required this.sessionId,
    required this.userId,
    required this.isUser,
    required this.content,
    this.subjectId,
    this.subjectTag,
    this.imagePath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'user_id': userId,
      'is_user': isUser ? 1 : 0,
      'content': content,
      'subject_id': subjectId,
      'subject_tag': subjectTag,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ChatMessageModel.fromMap(Map<String, dynamic> map) {
    return ChatMessageModel(
      id: map['id'] as String,
      sessionId: map['session_id'] as String? ?? 'default',
      userId: map['user_id'] as String,
      isUser: (map['is_user'] as num).toInt() == 1,
      content: map['content'] as String,
      subjectId: map['subject_id'] as String?,
      subjectTag: map['subject_tag'] as String?,
      imagePath: map['image_path'] as String?,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
