class UserModel {
  final String uid;
  final String name;
  final String email;
  final String jenjang;
  final int kelas;
  final String? photoPath;
  final String? photoBase64;
  final String? bio;
  final String? schoolName;
  final String? city;
  final String? phone;
  final String? learningGoal;
  final bool emailVerified;
  final int streakDays;
  final String? lastStudyDate;
  final int totalStudyMinutes;
  final int xpPoints;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.jenjang,
    required this.kelas,
    this.photoPath,
    this.photoBase64,
    this.bio,
    this.schoolName,
    this.city,
    this.phone,
    this.learningGoal,
    this.emailVerified = true,
    this.streakDays = 1,
    this.lastStudyDate,
    this.totalStudyMinutes = 0,
    this.xpPoints = 0,
    required this.createdAt,
  });

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? jenjang,
    int? kelas,
    String? photoPath,
    String? photoBase64,
    bool clearPhoto = false,
    String? bio,
    String? schoolName,
    String? city,
    String? phone,
    String? learningGoal,
    bool? emailVerified,
    int? streakDays,
    String? lastStudyDate,
    int? totalStudyMinutes,
    int? xpPoints,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      jenjang: jenjang ?? this.jenjang,
      kelas: kelas ?? this.kelas,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      photoBase64: clearPhoto ? null : (photoBase64 ?? this.photoBase64),
      bio: bio ?? this.bio,
      schoolName: schoolName ?? this.schoolName,
      city: city ?? this.city,
      phone: phone ?? this.phone,
      learningGoal: learningGoal ?? this.learningGoal,
      emailVerified: emailVerified ?? this.emailVerified,
      streakDays: streakDays ?? this.streakDays,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      totalStudyMinutes: totalStudyMinutes ?? this.totalStudyMinutes,
      xpPoints: xpPoints ?? this.xpPoints,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'jenjang': jenjang,
      'kelas': kelas,
      'photo_path': photoPath,
      'photo_base64': photoBase64,
      'bio': bio,
      'school_name': schoolName,
      'city': city,
      'phone': phone,
      'learning_goal': learningGoal,
      'email_verified': emailVerified ? 1 : 0,
      'streak_days': streakDays,
      'last_study_date': lastStudyDate,
      'total_study_minutes': totalStudyMinutes,
      'xp_points': xpPoints,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'jenjang': jenjang,
      'kelas': kelas,
      'photo_path': photoPath,
      'photo_base64': photoBase64,
      'bio': bio,
      'school_name': schoolName,
      'city': city,
      'phone': phone,
      'learning_goal': learningGoal,
      'email_verified': emailVerified,
      'streak_days': streakDays,
      'last_study_date': lastStudyDate,
      'total_study_minutes': totalStudyMinutes,
      'xp_points': xpPoints,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static int _asInt(dynamic raw, int fallback) {
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw) ?? fallback;
    return fallback;
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final rawVerified = map['email_verified'] ?? map['emailVerified'];
    final isVerified = rawVerified is bool
        ? rawVerified
        : (rawVerified is num
            ? rawVerified.toInt() == 1
            : (rawVerified is String ? rawVerified == '1' || rawVerified == 'true' : true));

    final rawCreated = map['created_at'] ?? map['createdAt'];
    final parsedCreated = rawCreated is DateTime
        ? rawCreated
        : DateTime.tryParse(rawCreated?.toString() ?? '') ?? DateTime.now();

    return UserModel(
      uid: (map['uid'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      jenjang: map['jenjang'] as String? ?? 'SMP',
      kelas: _asInt(map['kelas'], 7),
      photoPath: (map['photo_path'] ?? map['photoPath']) as String?,
      photoBase64: (map['photo_base64'] ?? map['photoBase64']) as String?,
      bio: map['bio'] as String?,
      schoolName: (map['school_name'] ?? map['schoolName']) as String?,
      city: map['city'] as String?,
      phone: map['phone'] as String?,
      learningGoal: (map['learning_goal'] ?? map['learningGoal']) as String?,
      emailVerified: isVerified,
      streakDays: _asInt(map['streak_days'] ?? map['streakDays'], 1),
      lastStudyDate:
          (map['last_study_date'] ?? map['lastStudyDate']) as String?,
      totalStudyMinutes: _asInt(
        map['total_study_minutes'] ?? map['totalStudyMinutes'],
        0,
      ),
      xpPoints: _asInt(map['xp_points'] ?? map['xpPoints'], 0),
      createdAt: parsedCreated,
    );
  }
}
