class LessonModel {
  final String id;
  final String subjectId;
  final String title;
  final String jenjang;
  final int kelas;
  final int orderIndex;
  final int durationMinutes;
  final String summary;
  final String contentMarkdown;
  final bool isBookmarked;
  final bool isCompleted;
  final bool isDownloaded;
  final bool isAiSaved;

  const LessonModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.jenjang,
    required this.kelas,
    required this.orderIndex,
    required this.durationMinutes,
    required this.summary,
    required this.contentMarkdown,
    this.isBookmarked = false,
    this.isCompleted = false,
    this.isDownloaded = false,
    this.isAiSaved = false,
  });

  LessonModel copyWith({
    bool? isBookmarked,
    bool? isCompleted,
    bool? isDownloaded,
    bool? isAiSaved,
  }) {
    return LessonModel(
      id: id,
      subjectId: subjectId,
      title: title,
      jenjang: jenjang,
      kelas: kelas,
      orderIndex: orderIndex,
      durationMinutes: durationMinutes,
      summary: summary,
      contentMarkdown: contentMarkdown,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isCompleted: isCompleted ?? this.isCompleted,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      isAiSaved: isAiSaved ?? this.isAiSaved,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subject_id': subjectId,
      'title': title,
      'jenjang': jenjang,
      'kelas': kelas,
      'order_index': orderIndex,
      'duration_minutes': durationMinutes,
      'summary': summary,
      'content_markdown': contentMarkdown,
      'is_bookmarked': isBookmarked ? 1 : 0,
      'is_completed': isCompleted ? 1 : 0,
      'is_downloaded': isDownloaded ? 1 : 0,
      'is_ai_saved': isAiSaved ? 1 : 0,
    };
  }

  factory LessonModel.fromMap(Map<String, dynamic> map) {
    return LessonModel(
      id: map['id'] as String,
      subjectId: map['subject_id'] as String,
      title: map['title'] as String,
      jenjang: map['jenjang'] as String,
      kelas: (map['kelas'] as num).toInt(),
      orderIndex: (map['order_index'] as num).toInt(),
      durationMinutes: (map['duration_minutes'] as num).toInt(),
      summary: map['summary'] as String,
      contentMarkdown: map['content_markdown'] as String,
      isBookmarked: (map['is_bookmarked'] as num?)?.toInt() == 1,
      isCompleted: (map['is_completed'] as num?)?.toInt() == 1,
      isDownloaded: (map['is_downloaded'] as num?)?.toInt() == 1,
      isAiSaved: (map['is_ai_saved'] as num?)?.toInt() == 1,
    );
  }
}
