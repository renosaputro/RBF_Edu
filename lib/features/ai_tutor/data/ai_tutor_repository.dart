import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/database/material_quiz_builder.dart';
import '../../../core/database/subject_quiz_bank.dart';
import '../../../core/services/mysql_api_service.dart';
import '../../../core/utils/text_sanitizer.dart';
import '../../subjects/domain/quiz_model.dart';
import '../../subjects/domain/subject_model.dart';
import '../domain/chat_message_model.dart';

class OfflineAiUnavailableException implements Exception {
  const OfflineAiUnavailableException();

  @override
  String toString() =>
      'AI Tutor membutuhkan koneksi internet. Hubungkan Wi-Fi atau data seluler lalu coba lagi.';
}

class AiSessionSummaryResult {
  final SubjectModel detectedSubject;
  final String title;
  final String summary;
  final String contentMarkdown;
  final List<QuizQuestionModel> quizQuestions;
  final bool isAiGeneratedQuiz;

  const AiSessionSummaryResult({
    required this.detectedSubject,
    required this.title,
    required this.summary,
    required this.contentMarkdown,
    required this.quizQuestions,
    this.isAiGeneratedQuiz = false,
  });
}

class AiTutorRepository {
  AiTutorRepository({http.Client? httpClient, String? apiKeyOverride})
      : _httpClient = httpClient ?? http.Client(),
        _apiKeyOverride = apiKeyOverride;

  final _uuid = const Uuid();
  final http.Client _httpClient;
  final String? _apiKeyOverride;

  static String buildAppScopedSystemInstruction({
    required String jenjang,
    required int kelas,
    required String subjectName,
  }) {
    return [
      'Kamu adalah "AI Tutor RBF Edu", tutor belajar untuk siswa SD, SMP, dan SMA di aplikasi RBF Edu ($jenjang kelas $kelas, konteks: $subjectName).',
      'ATURAN GAYA JAWAB: Jawab langsung ke inti pertanyaan atau soal. Jangan membuka jawaban dengan sapaan basa-basi (seperti "Halo", "Halo Adik", "Hai", "Tentu", "Baik"), jangan mengulang kembali bunyi pertanyaan siswa, dan jangan menutup dengan kalimat basa-basi (seperti "Semoga membantu", "Semangat belajar", atau penawaran bantuan tambahan).',
      'Untuk soal hitungan atau penalaran, langsung sajikan rumus atau konsep inti, langkah penyelesaian singkat yang jelas, dan hasil akhir. Untuk pertanyaan konsep, langsung jelaskan definisi inti, poin penting, dan satu contoh singkat jika perlu.',
      'Cakupan topik dalam lingkup aplikasi RBF Edu: seluruh mata pelajaran sekolah SD/SMP/SMA, pembahasan soal/PR atau hasil Scan Soal OCR, persiapan ujian/UTBK, strategi belajar, dan panduan fitur aplikasi RBF Edu (Materi, Kuis, AI Tutor, Scan Soal, Progres Belajar, Simpan ke Materi).',
      'Jika siswa hanya menyapa atau mengecek kesiapan (misal "halo", "tes", "anda siap"), balas singkat dalam satu kalimat bahwa kamu siap dan minta siswa langsung menuliskan pertanyaan atau melampirkan soal.',
      'Jika pertanyaan di luar lingkup pendidikan atau aplikasi RBF Edu (konten dewasa, kekerasan, aktivitas ilegal, gosip/hiburan non-edukatif), tolak singkat dan arahkan kembali ke topik pelajaran.',
      'Sesuaikan tingkat bahasa dan kedalaman penjelasan dengan jenjang $jenjang kelas $kelas.',
      'Jika siswa melampirkan gambar (foto soal, diagram, grafik, atau catatan), baca seluruh isi gambar dengan cermat lalu langsung bahas inti isi atau penyelesaian soalnya.',
      r'Gunakan format LaTeX ($...$ untuk inline, $$...$$ untuk blok rumus) jika menuliskan rumus matematika atau sains, dan gunakan \times atau × untuk perkalian.',
      'PENTING: Jangan pernah menggunakan tanda bintang (* atau **) maupun tanda pagar (#, ##, ###) dalam jawaban. Tulis judul bagian secara langsung sebagai baris biasa atau gunakan penomoran angka 1. 2. 3. dan tanda hubung (-) agar jawaban rapi dan alami.',
    ].join(' ');
  }

  static String? extractGeminiReply(Map<String, dynamic> json) {
    final candidates = json['candidates'];
    if (candidates is! List || candidates.isEmpty) return null;
    final first = candidates.first;
    if (first is! Map<String, dynamic>) return null;
    final content = first['content'];
    if (content is! Map<String, dynamic>) return null;
    final parts = content['parts'];
    if (parts is! List || parts.isEmpty) return null;

    final visibleParts = <String>[];
    String? fallbackText;
    for (final raw in parts) {
      if (raw is! Map<String, dynamic>) continue;
      final text = (raw['text'] as String?)?.trim();
      if (text == null || text.isEmpty) continue;
      fallbackText ??= text;
      if (raw['thought'] != true) {
        visibleParts.add(text);
      }
    }
    if (visibleParts.isNotEmpty) return visibleParts.join('\n\n');
    return fallbackText;
  }

  static Future<({String base64Data, String mimeType})?> encodeImageFile(
    String? imagePath,
  ) async {
    if (kIsWeb || imagePath == null || imagePath.trim().isEmpty) return null;
    try {
      final file = File(imagePath);
      if (!file.existsSync()) return null;
      final bytes = file.readAsBytesSync();
      if (bytes.isEmpty) return null;

      final lower = imagePath.toLowerCase();
      String mime = 'image/jpeg';
      if (lower.endsWith('.png')) {
        mime = 'image/png';
      } else if (lower.endsWith('.webp')) {
        mime = 'image/webp';
      } else if (lower.endsWith('.gif')) {
        mime = 'image/gif';
      }
      return (base64Data: base64Encode(bytes), mimeType: mime);
    } catch (_) {
      return null;
    }
  }

  Future<String?> _askDirectGemini({
    required String prompt,
    required String jenjang,
    required int kelas,
    required String subjectName,
    required List<Map<String, dynamic>> historyPayload,
    String? imageBase64,
    String? imageMimeType,
    String? systemInstructionOverride,
    double temperature = 0.35,
    int maxOutputTokens = 2048,
  }) async {
    final apiKey = (_apiKeyOverride ?? AppConstants.geminiApiKey).trim();
    if (apiKey.isEmpty) return null;

    final systemInstruction = systemInstructionOverride ??
        buildAppScopedSystemInstruction(
          jenjang: jenjang,
          kelas: kelas,
          subjectName: subjectName,
        );

    final recentHistory = historyPayload.length > 8
        ? historyPayload.sublist(historyPayload.length - 8)
        : historyPayload;

    final userParts = <Map<String, dynamic>>[
      {'text': prompt},
      if (imageBase64 != null && imageBase64.isNotEmpty)
        {
          'inlineData': {
            'mimeType': imageMimeType ?? 'image/jpeg',
            'data': imageBase64,
          },
        },
    ];

    final contents = <Map<String, dynamic>>[
      for (final item in recentHistory)
        if ((item['content'] as String?)?.trim().isNotEmpty == true)
          {
            'role': item['isUser'] == true ? 'user' : 'model',
            'parts': [
              {'text': item['content'].toString()},
            ],
          },
      {
        'role': 'user',
        'parts': userParts,
      },
    ];

    final payload = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': systemInstruction},
        ],
      },
      'contents': contents,
      'generationConfig': {
        'temperature': temperature,
        'maxOutputTokens': maxOutputTokens,
      },
    });

    final requestTimeout = Duration(
      seconds: (imageBase64 != null && imageBase64.isNotEmpty) ? 35 : 25,
    );

    for (final model in AppConstants.geminiModels) {
      try {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
        );
        final res = await _httpClient
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': apiKey,
              },
              body: payload,
            )
            .timeout(requestTimeout);

        if (res.statusCode >= 200 && res.statusCode < 300) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final reply = extractGeminiReply(data);
          if (reply != null && reply.isNotEmpty) {
            return reply;
          }
        }
      } catch (_) {

      }
    }
    return null;
  }

  Future<List<ChatSessionModel>> getSessions(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefChatSessionsJson);
    if (raw == null || raw.isEmpty) return [];
    final list = (jsonDecode(raw) as List<dynamic>)
        .map((e) => ChatSessionModel.fromMap(e as Map<String, dynamic>))
        .where((s) => s.userId == userId)
        .toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  Future<void> saveSession(ChatSessionModel session) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefChatSessionsJson);
    final list = raw == null || raw.isEmpty
        ? <Map<String, dynamic>>[]
        : (jsonDecode(raw) as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .toList();

    final idx = list.indexWhere((e) => e['id'] == session.id);
    if (idx >= 0) {
      list[idx] = session.toMap();
    } else {
      list.add(session.toMap());
    }
    await prefs.setString(AppConstants.prefChatSessionsJson, jsonEncode(list));
  }

  Future<void> deleteSession(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    final rawSessions = prefs.getString(AppConstants.prefChatSessionsJson);
    if (rawSessions != null && rawSessions.isNotEmpty) {
      final filtered = (jsonDecode(rawSessions) as List<dynamic>)
          .where((e) => (e as Map<String, dynamic>)['id'] != sessionId)
          .toList();
      await prefs.setString(
          AppConstants.prefChatSessionsJson, jsonEncode(filtered));
    }

    final rawMsgs = prefs.getString(AppConstants.prefChatMessagesJson);
    if (rawMsgs != null && rawMsgs.isNotEmpty) {
      final filtered = (jsonDecode(rawMsgs) as List<dynamic>)
          .where((e) => (e as Map<String, dynamic>)['session_id'] != sessionId)
          .toList();
      await prefs.setString(
          AppConstants.prefChatMessagesJson, jsonEncode(filtered));
    }
  }

  Future<List<ChatMessageModel>> getMessages(
      String userId, String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefChatMessagesJson);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ChatMessageModel.fromMap(e as Map<String, dynamic>))
        .where((m) => m.userId == userId && m.sessionId == sessionId)
        .toList();
  }

  Future<void> _saveMessage(ChatMessageModel message) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefChatMessagesJson);
    final list =
        raw == null || raw.isEmpty ? <dynamic>[] : jsonDecode(raw) as List<dynamic>;
    list.add(message.toMap());
    await prefs.setString(AppConstants.prefChatMessagesJson, jsonEncode(list));
  }

  Future<ChatMessageModel> askTutor({
    required String sessionId,
    required String userId,
    required String prompt,
    required String jenjang,
    required int kelas,
    required bool isOnline,
    required List<SubjectModel> availableSubjects,
    String? imagePath,
  }) async {
    if (!isOnline) {
      throw const OfflineAiUnavailableException();
    }

    final previousMessages = await getMessages(userId, sessionId);
    final detected =
        _LocalCurriculumTutor.detectSubject(prompt, availableSubjects);

    final userMsg = ChatMessageModel(
      id: _uuid.v4(),
      sessionId: sessionId,
      userId: userId,
      isUser: true,
      content: prompt,
      subjectId: detected?.id,
      subjectTag: detected?.name,
      imagePath: imagePath,
      createdAt: DateTime.now(),
    );

    String? replyText;
    final mysql = MysqlApiService.instance;
    var imagePayload = await encodeImageFile(imagePath);

    if (imagePayload == null) {
      final lowerPrompt = prompt.toLowerCase();
      final refersToPreviousImage = lowerPrompt.contains('gambar') ||
          lowerPrompt.contains('foto') ||
          lowerPrompt.contains('soal ini') ||
          lowerPrompt.contains('di atas');
      if (refersToPreviousImage) {
        for (final prev in previousMessages.reversed) {
          if (prev.isUser && prev.imagePath != null) {
            imagePayload = await encodeImageFile(prev.imagePath);
            if (imagePayload != null) break;
          }
        }
      }
    }

    final historyPayload = previousMessages
        .map((m) => {'isUser': m.isUser, 'content': m.content})
        .toList();

    if (isOnline && imagePayload != null) {
      replyText = await _askDirectGemini(
        prompt: prompt,
        jenjang: jenjang,
        kelas: kelas,
        subjectName: detected?.name ?? 'Umum',
        historyPayload: historyPayload,
        imageBase64: imagePayload.base64Data,
        imageMimeType: imagePayload.mimeType,
      );
    }

    if (replyText == null && isOnline && mysql.isRemoteConfigured) {
      try {
        final res = await mysql.post(
          '/api/ai/ask',
          {
            'prompt': prompt,
            'jenjang': jenjang,
            'kelas': kelas,
            'subjectName': detected?.name ?? 'Umum',
            'history': historyPayload,
            if (imagePayload != null) ...{
              'imageBase64': imagePayload.base64Data,
              'imageMimeType': imagePayload.mimeType,
            },
          },
          timeout: const Duration(seconds: 35),
        );
        final candidate = (res?['reply'] as String?)?.trim();
        if (candidate != null &&
            candidate.isNotEmpty &&
            !candidate.toLowerCase().contains('ulangi pertanyaanmu')) {
          replyText = candidate;
        }
      } catch (_) {}
    }

    if (replyText == null && isOnline && AppConstants.aiTutorEndpoint.isNotEmpty) {
      try {
        final res = await _httpClient
            .post(
              Uri.parse(AppConstants.aiTutorEndpoint),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'prompt': prompt,
                'jenjang': jenjang,
                'kelas': kelas,
                'subjectTag': detected?.name ?? 'Umum',
                'history': historyPayload,
                if (imagePayload != null) ...{
                  'imageBase64': imagePayload.base64Data,
                  'imageMimeType': imagePayload.mimeType,
                },
              }),
            )
            .timeout(const Duration(seconds: 30));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final candidate = (data['reply'] as String?)?.trim();
          if (candidate != null &&
              candidate.isNotEmpty &&
              !candidate.toLowerCase().contains('ulangi pertanyaanmu')) {
            replyText = candidate;
          }
        }
      } catch (_) {}
    }

    if (replyText == null && isOnline) {
      replyText = await _askDirectGemini(
        prompt: prompt,
        jenjang: jenjang,
        kelas: kelas,
        subjectName: detected?.name ?? 'Umum',
        historyPayload: historyPayload,
        imageBase64: imagePayload?.base64Data,
        imageMimeType: imagePayload?.mimeType,
      );
    }

    if (replyText == null || replyText.isEmpty) {
      throw Exception(
        'Gagal terhubung ke layanan AI Tutor. Periksa koneksi internetmu lalu coba lagi.',
      );
    }

    replyText = TextSanitizer.clean(replyText);

    await _saveMessage(userMsg);

    final aiMsg = ChatMessageModel(
      id: _uuid.v4(),
      sessionId: sessionId,
      userId: userId,
      isUser: false,
      content: replyText,
      subjectId: detected?.id,
      subjectTag: detected?.name,
      createdAt: DateTime.now(),
    );
    await _saveMessage(aiMsg);
    return aiMsg;
  }

  static const Set<String> _casualWords = {
    'halo',
    'hai',
    'hi',
    'hello',
    'hei',
    'hey',
    'p',
    'permisi',
    'assalamualaikum',
    'selamat',
    'pagi',
    'siang',
    'sore',
    'malam',
    'apa',
    'kabar',
    'anda',
    'kamu',
    'kak',
    'kakak',
    'min',
    'ai',
    'tutor',
    'bot',
    'udah',
    'sudah',
    'siap',
    'apakah',
    'nih',
    'ya',
    'ga',
    'gak',
    'nggak',
    'iya',
    'oke',
    'ok',
    'sip',
    'mantap',
    'keren',
    'hebat',
    'tes',
    'test',
    'testing',
    'cek',
    'ping',
    'makasih',
    'terima',
    'kasih',
    'thanks',
    'thank',
    'you',
    'siapa',
    'kenalan',
    'yuk',
  };

  static bool isWorthSavingAsMaterial(String userPrompt, String aiReply) {
    final normalizedReply = aiReply.trim().toLowerCase();
    if (normalizedReply.isEmpty || normalizedReply.length < 15) {
      return false;
    }

    const nonMaterialReplyMarkers = [
      'lupa melampirkan',
      'mengunggah gambarnya',
      'tidak bisa melihat gambar',
      'tidak dapat melihat gambar',
      'tidak bisa melihat soal',
      'tidak dapat melihat soal',
      'belum bisa melihat gambar',
      'gagal membaca gambar',
      'gambar tidak terbaca',
      'gambar belum masuk',
      'gambar tidak terlihat',
      'kirim ulang',
      'unggah ulang',
      'ketik ulang pertanyaanmu',
      'ketik lebih detail',
      'deskripsikan gambar',
      'mendeskripsikan gambarnya',
      'ceritakan sedikit ya gambar apa',
      'gagal terhubung',
      'tidak dapat terhubung',
      'periksa koneksi',
      'ai tutor hanya aktif saat terhubung internet',
      'sedang dalam mode offline',
      'terjadi kesalahan saat memproses',
      'coba lagi beberapa saat',
      'di luar lingkup',
      'hanya membantu pertanyaan seputar',
      'khusus membahas pelajaran',
      'topik belajar di rbf edu',
      'kembali ke topik pelajaran',
    ];
    for (final marker in nonMaterialReplyMarkers) {
      if (normalizedReply.contains(marker)) {
        return false;
      }
    }

    final cleanPrompt = userPrompt
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (cleanPrompt.isNotEmpty) {
      final words = cleanPrompt.split(' ');
      final isPureCasualPrompt = words.length <= 6 &&
          words.every((w) => _casualWords.contains(w));
      if (isPureCasualPrompt) {
        return false;
      }
    }

    const readinessReplyMarkers = [
      'saya siap membantu',
      'kakak siap membantumu',
      'siap membantu belajarmu',
      'ada yang bisa saya bantu',
      'silakan tanyakan soal',
      'silakan ketik pertanyaan',
    ];
    final isShortReadinessReply = normalizedReply.length < 220 &&
        readinessReplyMarkers.any(normalizedReply.contains);
    if (isShortReadinessReply) {
      return false;
    }

    return true;
  }

  static List<({ChatMessageModel question, ChatMessageModel answer})>
      filterEducationalPairs(List<ChatMessageModel> messages) {
    final pairs = <({ChatMessageModel question, ChatMessageModel answer})>[];
    ChatMessageModel? pendingQuestion;

    for (final msg in messages) {
      if (msg.isUser) {
        pendingQuestion = msg;
      } else {
        final question = pendingQuestion;
        pendingQuestion = null;
        if (question != null &&
            isWorthSavingAsMaterial(question.content, msg.content)) {
          pairs.add((question: question, answer: msg));
        }
      }
    }

    return pairs;
  }

  static const Set<String> _quizStopwords = {
    'yang',
    'dan',
    'atau',
    'dari',
    'untuk',
    'dengan',
    'pada',
    'dalam',
    'adalah',
    'merupakan',
    'yaitu',
    'sebagai',
    'jika',
    'maka',
    'agar',
    'supaya',
    'tentang',
    'materi',
    'soal',
    'berikut',
    'ini',
    'itu',
    'apa',
    'bagaimana',
    'jelaskan',
    'tolong',
    'hitung',
    'cara',
    'nilai',
    'hasil',
    'contoh',
    'sesuai',
    'benar',
    'salah',
  };

  static List<QuizQuestionModel>? parseQuizQuestionsFromJson(
    String rawText, {
    required String topicTitle,
    required String materialText,
  }) {
    var cleaned = rawText.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned
          .replaceFirst(RegExp(r'^```(?:json)?\s*', caseSensitive: false), '')
          .replaceFirst(RegExp(r'\s*```$'), '')
          .trim();
    }
    final startIdx = cleaned.indexOf('[');
    final endIdx = cleaned.lastIndexOf(']');
    if (startIdx == -1 || endIdx <= startIdx) return null;

    dynamic decoded;
    try {
      decoded = jsonDecode(cleaned.substring(startIdx, endIdx + 1));
    } catch (_) {
      return null;
    }
    if (decoded is! List || decoded.isEmpty) return null;

    final parsed = <QuizQuestionModel>[];
    for (final item in decoded) {
      if (item is! Map) continue;
      final qText = TextSanitizer.clean(item['question']?.toString() ?? '').trim();
      if (qText.isEmpty) continue;

      final typeRaw = item['type']?.toString().toLowerCase() ?? 'multiplechoice';
      final isTf = typeRaw == 'truefalse' || typeRaw == 'true_false';
      final type =
          isTf ? QuizQuestionType.trueFalse : QuizQuestionType.multipleChoice;

      List<String> options;
      if (isTf) {
        options = const ['Benar', 'Salah'];
      } else {
        final rawOpts = item['options'];
        if (rawOpts is! List) continue;
        options = rawOpts
            .map((e) => TextSanitizer.clean(e.toString()).trim())
            .where((e) => e.isNotEmpty)
            .toList();
        if (options.length < 2) continue;
        if (options.length > 4) options = options.take(4).toList();
      }

      final rawIdx = item['correctIndex'];
      final correctIndex = rawIdx is num ? rawIdx.toInt() : 0;
      if (correctIndex < 0 || correctIndex >= options.length) continue;

      final expRaw =
          TextSanitizer.clean(item['explanation']?.toString() ?? '').trim();
      final explanation =
          expRaw.isNotEmpty ? expRaw : 'Sesuai materi $topicTitle.';

      parsed.add(
        QuizQuestionModel(
          id: '${parsed.length + 1}',
          lessonId: '',
          type: type,
          question: qText,
          options: options,
          correctIndex: correctIndex,
          explanation: explanation,
        ),
      );
      if (parsed.length >= 10) break;
    }

    if (parsed.length < 4) return null;

    final keywords = '$topicTitle $materialText'
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 3 && !_quizStopwords.contains(w))
        .toSet();
    if (keywords.isNotEmpty) {
      int alignedCount = 0;
      for (final q in parsed) {
        final qHay =
            '${q.question} ${q.options.join(' ')} ${q.explanation}'.toLowerCase();
        if (keywords.any(qHay.contains)) {
          alignedCount++;
        }
      }
      if (alignedCount * 2 < parsed.length) {
        return null;
      }
    }

    if (parsed.length < 10) {
      final topUp = MaterialQuizBuilder.buildFromMaterial(
        topicTitle: topicTitle,
        materialText: materialText,
        count: 10,
      );
      final existingQuestions =
          parsed.map((e) => e.question.toLowerCase()).toSet();
      for (final extra in topUp) {
        if (parsed.length >= 10) break;
        if (existingQuestions.add(extra.question.toLowerCase())) {
          parsed.add(
            QuizQuestionModel(
              id: '${parsed.length + 1}',
              lessonId: '',
              type: extra.type,
              question: extra.question,
              options: extra.options,
              correctIndex: extra.correctIndex,
              explanation: extra.explanation,
            ),
          );
        }
      }
    }

    return parsed;
  }

  Future<List<QuizQuestionModel>?> _generateQuizzesWithGemini({
    required String topicTitle,
    required String materialText,
    required String subjectName,
    required String jenjang,
    required int kelas,
  }) async {
    final cleanTopic = MaterialQuizBuilder.cleanTopicLabel(topicTitle);
    final clippedMaterial = materialText.length > 3500
        ? materialText.substring(0, 3500)
        : materialText;

    final quizPrompt = '''
Buatkan TEPAT 10 soal kuis berdasarkan HANYA isi materi di bawah ini.
Topik materi: $cleanTopic
Mata pelajaran penyimpanan: $subjectName ($jenjang Kelas $kelas)

Isi materi:
$clippedMaterial

ATURAN WAJIB:
1. SEMUA 10 soal, pilihan jawaban, dan pembahasan HARUS membahas topik "$cleanTopic" dan isi materi di atas secara langsung.
2. DILARANG mengambil soal dari materi atau bab lain di mata pelajaran $subjectName jika tidak ada di isi materi (misalnya jika materi membahas AHP walaupun disimpan di Matematika, semua soal wajib membahas AHP, bukan pecahan/aljabar/trigonometri).
3. Campurkan 8 soal multipleChoice (4 opsi) dan 2 soal trueFalse (opsi ["Benar", "Salah"]).
4. DILARANG menggunakan tanda bintang (* atau **) atau pagar (#).
5. Keluarkan HANYA array JSON valid tanpa teks pengantar atau penutup:
[{"type":"multipleChoice","question":"...","options":["...","...","...","..."],"correctIndex":0,"explanation":"..."}]
''';

    String? raw = await _askDirectGemini(
      prompt: quizPrompt,
      jenjang: jenjang,
      kelas: kelas,
      subjectName: subjectName,
      historyPayload: const [],
      systemInstructionOverride:
          'Kamu adalah pembuat soal evaluasi pendidikan. Keluarkan HANYA JSON array valid berisi 10 soal kuis yang 100% sesuai isi materi yang diberikan, tanpa markdown fence, tanpa bintang (*), dan tanpa pagar (#).',
      temperature: 0.25,
      maxOutputTokens: 3072,
    );

    if (raw == null && MysqlApiService.instance.isRemoteConfigured) {
      try {
        final res = await MysqlApiService.instance.post(
          '/api/ai/ask',
          {
            'prompt': quizPrompt,
            'jenjang': jenjang,
            'kelas': kelas,
            'subjectName': subjectName,
            'history': const [],
          },
          timeout: const Duration(seconds: 25),
        );
        raw = res?['reply']?.toString();
      } catch (_) {}
    }

    if (raw == null && AppConstants.aiTutorEndpoint.isNotEmpty) {
      try {
        final res = await _httpClient
            .post(
              Uri.parse(AppConstants.aiTutorEndpoint),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'prompt': quizPrompt,
                'jenjang': jenjang,
                'kelas': kelas,
                'subjectTag': subjectName,
                'history': const [],
              }),
            )
            .timeout(const Duration(seconds: 25));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          raw = data['reply']?.toString();
        }
      } catch (_) {}
    }

    if (raw == null || raw.trim().isEmpty) return null;
    return parseQuizQuestionsFromJson(
      raw,
      topicTitle: cleanTopic,
      materialText: clippedMaterial,
    );
  }

  Future<AiSessionSummaryResult?> analyzeAndSummarizeSession({
    required List<ChatMessageModel> messages,
    required List<SubjectModel> availableSubjects,
    required String jenjang,
    required int kelas,
    bool isOnline = false,
  }) async {
    final validPairs = filterEducationalPairs(messages);
    if (validPairs.isEmpty || availableSubjects.isEmpty) {
      return null;
    }

    final validText = validPairs
        .map((p) => '${p.question.content}\n${p.answer.content}')
        .join('\n');
    final detectedSubject =
        _LocalCurriculumTutor.detectSubject(validText, availableSubjects) ??
            availableSubjects.first;

    final rawFirstQuestion = validPairs.first.question.content
        .replaceAll('\n', ' ')
        .replaceAll('[Gambar Soal]', '')
        .trim();
    final fallbackTitle = 'Materi ${detectedSubject.name}';
    final baseTitle =
        rawFirstQuestion.isNotEmpty ? rawFirstQuestion : fallbackTitle;
    final cleanTitle =
        baseTitle.length > 48 ? '${baseTitle.substring(0, 45)}...' : baseTitle;

    final keyPoints = StringBuffer();
    keyPoints.writeln('Judul: ${TextSanitizer.clean(cleanTitle)}\n');
    keyPoints.writeln(
        'Ringkasan materi ${detectedSubject.name} ($jenjang Kelas $kelas).\n');
    for (int i = 0; i < validPairs.length; i++) {
      final pair = validPairs[i];
      final questionText = TextSanitizer.clean(pair.question.content);
      final answerText = TextSanitizer.clean(pair.answer.content);
      if (validPairs.length > 1) {
        keyPoints.writeln('Pembahasan ${i + 1}');
      }
      if (questionText.isNotEmpty) {
        keyPoints.writeln('Pertanyaan: $questionText');
      }
      keyPoints.writeln(answerText);
      if (i < validPairs.length - 1) {
        keyPoints.writeln('\n---\n');
      }
    }

    final summaryText =
        'Rangkuman ${validPairs.length} pembahasan ${detectedSubject.name}.';

    List<QuizQuestionModel>? aiQuizzes;
    if (isOnline) {
      aiQuizzes = await _generateQuizzesWithGemini(
        topicTitle: cleanTitle,
        materialText: validText,
        subjectName: detectedSubject.name,
        jenjang: jenjang,
        kelas: kelas,
      );
    }

    final qaTexts = validPairs
        .map((p) => (question: p.question.content, answer: p.answer.content))
        .toList();

    final quizzes = aiQuizzes ??
        _LocalCurriculumTutor.generate10Quizzes(
          topicTitle: cleanTitle,
          conversationText: validText,
          qaPairs: qaTexts,
          subjectName: detectedSubject.name,
          jenjang: jenjang,
          kelas: kelas,
        );

    return AiSessionSummaryResult(
      detectedSubject: detectedSubject,
      title: TextSanitizer.clean(cleanTitle),
      summary: summaryText,
      contentMarkdown: keyPoints.toString(),
      quizQuestions: quizzes,
      isAiGeneratedQuiz: aiQuizzes != null,
    );
  }

  List<QuizQuestionModel> alignQuizzesForTitle({
    required String newTitle,
    required SubjectModel targetSubject,
    required AiSessionSummaryResult analysis,
  }) {
    if (analysis.isAiGeneratedQuiz) {
      return analysis.quizQuestions;
    }
    if (MaterialQuizBuilder.cleanTopicLabel(newTitle) ==
        MaterialQuizBuilder.cleanTopicLabel(analysis.title)) {
      return analysis.quizQuestions;
    }
    return _LocalCurriculumTutor.generate10Quizzes(
      topicTitle: newTitle,
      conversationText: analysis.contentMarkdown,
      subjectName: targetSubject.name,
      jenjang: targetSubject.jenjang,
      kelas: targetSubject.kelas,
    );
  }
}

class _LocalCurriculumTutor {
  static SubjectModel? detectSubject(
      String text, List<SubjectModel> subjects) {
    if (subjects.isEmpty) return null;
    final q = text.toLowerCase();

    for (final s in subjects) {
      final sName = s.name.trim().toLowerCase();
      if (sName.length >= 3 && q.contains(sName)) {
        return s;
      }
    }

    String? targetKeyword;
    if (q.contains('matematika wajib')) {
      targetKeyword = 'matematika wajib';
    } else if (q.contains('matematika lanjut') ||
        q.contains('matematika peminatan') ||
        q.contains('turunan') ||
        q.contains('limit') ||
        q.contains('integral') ||
        q.contains('matriks') ||
        q.contains('vektor')) {
      targetKeyword = 'matematika lanjut';
    } else if (q.contains('matematika') ||
        q.contains('pecahan') ||
        q.contains('barisan') ||
        q.contains('deret') ||
        q.contains('aritmatika') ||
        q.contains('geometri') ||
        q.contains('trigonometri') ||
        q.contains('sin') ||
        q.contains('cos') ||
        q.contains('logaritma') ||
        q.contains('statistika') ||
        q.contains('peluang') ||
        q.contains('aljabar') ||
        q.contains('pythagoras') ||
        q.contains('kuadrat') ||
        q.contains('persamaan') ||
        q.contains('segitiga') ||
        q.contains('luas') ||
        q.contains('keliling') ||
        (q.contains('x') && q.contains('='))) {
      targetKeyword = 'matematika';
    } else if (q.contains('fisika') ||
        q.contains('newton') ||
        q.contains('gaya') ||
        q.contains('glbb') ||
        q.contains('kecepatan') ||
        q.contains('kalor') ||
        q.contains('listrik')) {
      targetKeyword = 'fisika';
    } else if (q.contains('kimia') ||
        q.contains('atom') ||
        q.contains('mol') ||
        q.contains('stoikiometri') ||
        q.contains('asam')) {
      targetKeyword = 'kimia';
    } else if (q.contains('biologi') ||
        q.contains('sel') ||
        q.contains('fotosintesis') ||
        q.contains('dna') ||
        q.contains('enzim') ||
        q.contains('pernapasan')) {
      targetKeyword = 'biologi';
    } else if (q.contains('bahasa inggris') ||
        q.contains('tense') ||
        q.contains('grammar') ||
        q.contains('english') ||
        q.contains('exposition') ||
        q.contains('narrative')) {
      targetKeyword = 'bahasa inggris';
    } else if (q.contains('bahasa indonesia') ||
        q.contains('paragraf') ||
        q.contains('puisi') ||
        q.contains('kalimat') ||
        q.contains('ide pokok') ||
        q.contains('editorial')) {
      targetKeyword = 'bahasa indonesia';
    } else if (q.contains('informatika') ||
        q.contains('algoritma') ||
        q.contains('komputer') ||
        q.contains('koding') ||
        q.contains('pemrograman')) {
      targetKeyword = 'informatika';
    } else if (q.contains('ekonomi') ||
        q.contains('inflasi') ||
        q.contains('permintaan')) {
      targetKeyword = 'ekonomi';
    } else if (q.contains('sejarah') ||
        q.contains('proklamasi') ||
        q.contains('kerajaan')) {
      targetKeyword = 'sejarah';
    } else if (q.contains('geografi') || q.contains('litosfer') || q.contains('peta')) {
      targetKeyword = 'geografi';
    } else if (q.contains('sosiologi') || q.contains('interaksi sosial')) {
      targetKeyword = 'sosiologi';
    } else if (q.contains('pancasila') || q.contains('uud')) {
      targetKeyword = 'pancasila';
    }

    if (targetKeyword != null) {
      for (final s in subjects) {
        if (s.name.toLowerCase().contains(targetKeyword)) return s;
      }
      if (targetKeyword == 'matematika lanjut' ||
          targetKeyword == 'matematika wajib') {
        for (final s in subjects) {
          if (s.name.toLowerCase().contains('matematika')) return s;
        }
      }
      if (targetKeyword == 'fisika' || targetKeyword == 'biologi') {
        for (final s in subjects) {
          if (s.name.toLowerCase().contains('ipa')) return s;
        }
      }
    }
    return null;
  }

  static String _slugForSubjectName(String subjectName, String jenjang) {
    final s = subjectName.toLowerCase();
    if (s.contains('wajib')) return 'mat_wajib';
    if (s.contains('lanjut') || s.contains('peminatan')) return 'mat_minat';
    if (s.contains('matematika')) return 'matematika';
    if (s.contains('ipa fisika')) return 'ipa_fisika';
    if (s.contains('ipa biologi')) return 'ipa_biologi';
    if (s.contains('fisika')) return 'fisika';
    if (s.contains('kimia')) return 'kimia';
    if (s.contains('biologi')) return 'biologi';
    if (s.contains('ipa')) return 'ipa';
    if (s.contains('ips sejarah')) return 'ips_sejarah';
    if (s.contains('ips geografi')) return 'ips_geografi';
    if (s.contains('sejarah')) return 'sejarah';
    if (s.contains('geografi')) return 'geografi';
    if (s.contains('ekonomi')) return 'ekonomi';
    if (s.contains('sosiologi')) return 'sosiologi';
    if (s.contains('ips')) return 'ips';
    if (s.contains('inggris')) return 'bing';
    if (s.contains('indonesia')) return 'bindo';
    if (s.contains('pancasila')) return 'pancasila';
    if (s.contains('informatika')) return 'informatika';
    if (s.contains('seni')) return 'seni';
    if (s.contains('pjok')) return 'pjok';
    if (s.contains('prakarya')) return 'prakarya';
    if (s.contains('daerah')) return 'b_daerah';
    if (s.contains('literasi')) return 'literasi';
    return jenjang == 'SMA' ? 'mat_wajib' : 'matematika';
  }

  static List<QuizQuestionModel> generate10Quizzes({
    required String topicTitle,
    String conversationText = '',
    List<({String question, String answer})> qaPairs = const [],
    required String subjectName,
    required String jenjang,
    required int kelas,
  }) {
    final slug = _slugForSubjectName(subjectName, jenjang);
    final exactSeeds = SubjectQuizBank.findExactTopicMatch(
      jenjang,
      slug,
      topicTitle: topicTitle,
      conversationText: conversationText,
    );

    if (exactSeeds != null && exactSeeds.isNotEmpty) {
      return List<QuizQuestionModel>.generate(exactSeeds.length, (index) {
        final seed = exactSeeds[index];
        return QuizQuestionModel(
          id: '${index + 1}',
          lessonId: '',
          type: seed.type,
          question: TextSanitizer.clean(seed.question),
          options: seed.options.map(TextSanitizer.clean).toList(),
          correctIndex: seed.correctIndex,
          explanation: TextSanitizer.clean(seed.explanation),
        );
      });
    }

    return MaterialQuizBuilder.buildFromMaterial(
      topicTitle: topicTitle,
      materialText: conversationText,
      qaPairs: qaPairs,
      count: 10,
    );
  }
}
