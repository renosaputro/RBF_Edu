import '../../features/subjects/domain/quiz_model.dart';
import '../utils/text_sanitizer.dart';

class MaterialQuizBuilder {
  MaterialQuizBuilder._();

  static const int targetQuestionCount = 10;

  static String cleanTopicLabel(String rawTitle, {String fallback = 'Materi Ini'}) {
    var title = TextSanitizer.clean(rawTitle)
        .replaceAll('\n', ' ')
        .replaceAll('...', '')
        .replaceAll('[Gambar Soal]', '')
        .trim();

    final prefixes = RegExp(
      r'^(?:tolong\s+)?(?:jelaskan|terangkan|bahas|apa\s+itu|pengertian|definisi|bagaimana|cara\s+menghitung|cara|tentang|materi|rangkuman|ringkasan|rumus)\s+',
      caseSensitive: false,
    );
    while (prefixes.hasMatch(title)) {
      final next = title.replaceFirst(prefixes, '').trim();
      if (next.length < 3) break;
      title = next;
    }

    title = title.replaceAll(RegExp(r'[?!.:;]+$'), '').trim();
    if (title.isEmpty) return fallback;
    if (title.length > 46) {
      title = title.substring(0, 46).trim();
    }
    return title[0].toUpperCase() + title.substring(1);
  }

  static List<QuizQuestionModel> buildFromMaterial({
    required String topicTitle,
    required String materialText,
    List<({String question, String answer})> qaPairs = const [],
    int count = targetQuestionCount,
  }) {
    final topic = cleanTopicLabel(topicTitle);
    final extracted = _extractFromText(materialText, qaPairs);
    final questions = <QuizQuestionModel>[];
    final seenQuestions = <String>{};

    void addQuestion({
      required QuizQuestionType type,
      required String question,
      required List<String> options,
      required int correctIndex,
      required String explanation,
    }) {
      if (questions.length >= count) return;
      final cleanQ = TextSanitizer.clean(question).trim();
      if (cleanQ.isEmpty || !seenQuestions.add(cleanQ.toLowerCase())) return;
      final cleanOpts = options.map((o) => TextSanitizer.clean(o).trim()).toList();
      if (cleanOpts.length < 2 || cleanOpts.any((o) => o.isEmpty)) return;
      final safeIdx = correctIndex.clamp(0, cleanOpts.length - 1);
      questions.add(
        QuizQuestionModel(
          id: '${questions.length + 1}',
          lessonId: '',
          type: type,
          question: cleanQ,
          options: cleanOpts,
          correctIndex: safeIdx,
          explanation: TextSanitizer.clean(explanation).trim(),
        ),
      );
    }

    for (int i = 0; i < extracted.definitions.length && questions.length < count; i++) {
      final def = extracted.definitions[i];
      final correct = _clip(def.predicate, 110);
      final distractors = _buildMcDistractors(
        correct: correct,
        topic: topic,
        otherFacts: extracted.facts,
        seed: i,
      );
      final targetIdx = questions.length % 4;
      final options = _placeOption(correct, distractors, targetIdx);
      addQuestion(
        type: QuizQuestionType.multipleChoice,
        question: 'Dalam materi $topic, yang dimaksud dengan ${def.term} adalah ...',
        options: options,
        correctIndex: targetIdx,
        explanation: 'Sesuai materi $topic: ${def.raw}.',
      );
    }

    for (int i = 0; i < extracted.steps.length && questions.length < count; i++) {
      final step = _clip(extracted.steps[i], 110);
      final otherSteps = <String>[];
      for (int j = 0; j < extracted.steps.length; j++) {
        if (j != i) otherSteps.add(_clip(extracted.steps[j], 110));
      }
      final distractors = _buildStepDistractors(
        correct: step,
        topic: topic,
        otherSteps: otherSteps,
        seed: i,
      );
      final targetIdx = questions.length % 4;
      final options = _placeOption(step, distractors, targetIdx);
      final prompt = i == 0
          ? 'Langkah awal dalam menerapkan $topic sesuai materi adalah ...'
          : 'Pada tahapan $topic, langkah ke-${i + 1} yang tepat adalah ...';
      addQuestion(
        type: QuizQuestionType.multipleChoice,
        question: prompt,
        options: options,
        correctIndex: targetIdx,
        explanation: 'Tahap ke-${i + 1} pada materi $topic adalah: $step.',
      );
    }

    const stems = [
      'Pernyataan yang sesuai dengan materi {topic} adalah ...',
      'Ketentuan yang benar dalam pembahasan {topic} adalah ...',
      'Hal penting yang berlaku pada konsep {topic} yaitu ...',
      'Fakta utama mengenai {topic} berdasarkan catatan materi adalah ...',
    ];
    for (int i = 0; i < extracted.facts.length && questions.length < count; i++) {
      final fact = _clip(extracted.facts[i], 115);
      final distractors = _buildMcDistractors(
        correct: fact,
        topic: topic,
        otherFacts: extracted.facts,
        seed: i + 3,
      );
      final targetIdx = questions.length % 4;
      final options = _placeOption(fact, distractors, targetIdx);
      final stem = stems[i % stems.length].replaceAll('{topic}', topic);
      addQuestion(
        type: QuizQuestionType.multipleChoice,
        question: stem,
        options: options,
        correctIndex: targetIdx,
        explanation: 'Sesuai materi $topic: $fact',
      );
    }

    for (int i = 0; i < extracted.facts.length && questions.length < count; i++) {
      final fact = extracted.facts[i];
      final makeTrue = i.isEven;
      final statement = makeTrue ? fact : _invertFact(fact, topic);
      final prompt = 'Pada materi $topic, ${_lowerFirst(statement)}';
      addQuestion(
        type: QuizQuestionType.trueFalse,
        question: prompt,
        options: const ['Benar', 'Salah'],
        correctIndex: makeTrue ? 0 : 1,
        explanation: makeTrue
            ? 'Benar. Sesuai materi $topic: $fact'
            : 'Salah. Menurut materi $topic, yang benar adalah: $fact',
      );
    }

    var padIndex = 0;
    final basePool = extracted.facts.isNotEmpty
        ? extracted.facts
        : [
            '$topic membahas konsep inti dan langkah penyelesaiannya secara terstruktur.',
            'Pemahaman definisi dan aturan $topic membantu menyelesaikan soal dengan tepat.',
          ];
    while (questions.length < count) {
      final fact = _clip(basePool[padIndex % basePool.length], 115);
      final isTf = questions.length % 3 == 2;
      if (isTf) {
        final makeTrue = padIndex.isEven;
        final statement = makeTrue ? fact : _invertFact(fact, topic);
        addQuestion(
          type: QuizQuestionType.trueFalse,
          question:
              'Berdasarkan catatan $topic (poin ${padIndex + 1}), ${_lowerFirst(statement)}',
          options: const ['Benar', 'Salah'],
          correctIndex: makeTrue ? 0 : 1,
          explanation: makeTrue
              ? 'Benar. Pernyataan tersebut tercantum pada materi $topic.'
              : 'Salah. Materi $topic menyatakan: $fact',
        );
      } else {
        final distractors = _buildMcDistractors(
          correct: fact,
          topic: topic,
          otherFacts: basePool,
          seed: padIndex + 7,
        );
        final targetIdx = questions.length % 4;
        final options = _placeOption(fact, distractors, targetIdx);
        addQuestion(
          type: QuizQuestionType.multipleChoice,
          question:
              'Manakah simpulan yang tepat mengenai $topic (latihan ${padIndex + 1})?',
          options: options,
          correctIndex: targetIdx,
          explanation: 'Simpulan sesuai materi $topic: $fact',
        );
      }
      padIndex++;
      if (padIndex > 30) break;
    }

    return questions;
  }

  static _ExtractedMaterial _extractFromText(
    String materialText,
    List<({String question, String answer})> qaPairs,
  ) {
    final buffer = StringBuffer();
    if (qaPairs.isNotEmpty) {
      for (final p in qaPairs) {
        buffer.writeln(p.answer);
      }
    } else {
      buffer.writeln(materialText);
    }

    final rawLines = TextSanitizer.clean(buffer.toString())
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final steps = <String>[];
    final facts = <String>[];
    final definitions = <({String term, String predicate, String raw})>[];
    final seenFacts = <String>{};

    final stepPattern = RegExp(r'^(?:\d+[.)]|langkah\s+\d+[:.]?)\s*(.+)$',
        caseSensitive: false);
    final defPattern = RegExp(
      r'^([^.!?\n]{2,52}?)\s+(adalah|merupakan|yaitu|berfungsi untuk|digunakan untuk)\s+([^.!?\n]{12,})$',
      caseSensitive: false,
    );

    void collectSentence(String raw) {
      final s = raw.replaceAll(RegExp(r'^[-•]\s*'), '').trim();
      if (s.length < 18) return;
      final lower = s.toLowerCase();
      if (lower.startsWith('judul:') ||
          lower.startsWith('ringkasan materi') ||
          lower.startsWith('rangkuman otomatis') ||
          lower.startsWith('pertanyaan:') ||
          lower.startsWith('pembahasan ') ||
          s == '---') {
        return;
      }

      if (seenFacts.add(lower)) {
        facts.add(s);
      }

      final defMatch = defPattern.firstMatch(s);
      if (defMatch != null) {
        final term = defMatch.group(1)!.trim();
        final predicate = defMatch.group(3)!.trim();
        if (term.split(' ').length <= 7 && predicate.length >= 12) {
          definitions.add((term: term, predicate: predicate, raw: s));
        }
      }
    }

    for (final line in rawLines) {
      final stepMatch = stepPattern.firstMatch(line);
      if (stepMatch != null) {
        final body = stepMatch.group(1)!.trim();
        if (body.length >= 15) {
          steps.add(body);
        }
        collectSentence(body);
        continue;
      }

      final sentences = line.split(RegExp(r'(?<!\d)\.(?!\d)\s+'));
      for (final sentence in sentences) {
        collectSentence(sentence);
      }
    }

    return _ExtractedMaterial(
      facts: facts,
      steps: steps,
      definitions: definitions,
    );
  }

  static List<String> _buildMcDistractors({
    required String correct,
    required String topic,
    required List<String> otherFacts,
    required int seed,
  }) {
    final result = <String>[];
    final correctLower = correct.toLowerCase();

    void tryAdd(String candidate) {
      final clean = _clip(candidate.trim(), 115);
      if (clean.isEmpty) return;
      final lower = clean.toLowerCase();
      if (lower == correctLower) return;
      if (result.any((e) => e.toLowerCase() == lower)) return;
      result.add(clean);
    }

    tryAdd(_invertFact(correct, topic));

    for (int i = 0; i < otherFacts.length && result.length < 3; i++) {
      final idx = (i + seed) % otherFacts.length;
      final candidate = otherFacts[idx];
      if (candidate.toLowerCase() != correctLower) {
        tryAdd(_invertFact(candidate, topic));
      }
    }

    final topicFallbacks = [
      'Menentukan hasil $topic secara acak tanpa data dan perhitungan.',
      'Mengabaikan seluruh syarat dan langkah utama dalam $topic.',
      'Menganggap semua unsur pada $topic tidak memerlukan evaluasi.',
      'Menyelesaikan $topic tanpa memperhatikan tujuan atau kriteria awal.',
    ];
    for (int i = 0; i < topicFallbacks.length && result.length < 3; i++) {
      tryAdd(topicFallbacks[(i + seed) % topicFallbacks.length]);
    }

    return result.take(3).toList();
  }

  static List<String> _buildStepDistractors({
    required String correct,
    required String topic,
    required List<String> otherSteps,
    required int seed,
  }) {
    final result = <String>[];
    final correctLower = correct.toLowerCase();

    for (final s in otherSteps) {
      if (result.length >= 2) break;
      if (s.toLowerCase() != correctLower &&
          !result.any((e) => e.toLowerCase() == s.toLowerCase())) {
        result.add(s);
      }
    }

    final fallbacks = [
      'Langsung menyimpulkan hasil $topic tanpa memeriksa konsistensi atau data.',
      'Melewatkan penyusunan kriteria dan tujuan utama $topic.',
      'Mengabaikan urutan proses analisis pada $topic.',
    ];
    for (int i = 0; i < fallbacks.length && result.length < 3; i++) {
      final candidate = fallbacks[(i + seed) % fallbacks.length];
      if (candidate.toLowerCase() != correctLower &&
          !result.any((e) => e.toLowerCase() == candidate.toLowerCase())) {
        result.add(candidate);
      }
    }

    return result.take(3).toList();
  }

  static String _invertFact(String fact, String topic) {
    final replacements = <(RegExp, String)>[
      (RegExp(r'\bkurang dari atau sama dengan\b', caseSensitive: false), 'harus lebih besar dari'),
      (RegExp(r'\blebih besar dari atau sama dengan\b', caseSensitive: false), 'harus kurang dari'),
      (RegExp(r'\btidak konsisten\b', caseSensitive: false), 'selalu konsisten'),
      (RegExp(r'\bkonsisten\b', caseSensitive: false), 'tidak konsisten'),
      (RegExp(r'\btidak boleh\b', caseSensitive: false), 'wajib selalu'),
      (RegExp(r'\btidak perlu\b', caseSensitive: false), 'mutlak dilarang'),
      (RegExp(r'\bharus\b', caseSensitive: false), 'tidak perlu'),
      (RegExp(r'\bwajib\b', caseSensitive: false), 'tidak boleh'),
      (RegExp(r'\badalah\b', caseSensitive: false), 'bukan merupakan'),
      (RegExp(r'\bmerupakan\b', caseSensitive: false), 'bukan bagian dari'),
      (RegExp(r'\bmenggunakan\b', caseSensitive: false), 'mengabaikan'),
      (RegExp(r'\bmemakai\b', caseSensitive: false), 'menghindari'),
      (RegExp(r'\bmenghitung\b', caseSensitive: false), 'mengabaikan perhitungan'),
      (RegExp(r'\bmenyusun\b', caseSensitive: false), 'menghapus'),
      (RegExp(r'\bpertama\b', caseSensitive: false), 'terakhir'),
      (RegExp(r'\bterbesar\b', caseSensitive: false), 'terkecil'),
      (RegExp(r'\bterkecil\b', caseSensitive: false), 'terbesar'),
      (RegExp(r'\bmeningkat\b', caseSensitive: false), 'selalu menurun'),
      (RegExp(r'\bmenurun\b', caseSensitive: false), 'selalu meningkat'),
    ];

    for (final (pattern, replacement) in replacements) {
      if (pattern.hasMatch(fact)) {
        return fact.replaceFirst(pattern, replacement);
      }
    }

    return 'Dalam $topic, ketentuan "${_lowerFirst(_clip(fact, 70))}" tidak berlaku dan harus diabaikan.';
  }

  static List<String> _placeOption(
    String correct,
    List<String> distractors,
    int targetIndex,
  ) {
    final opts = List<String>.from(distractors.take(3));
    while (opts.length < 3) {
      opts.add('Pernyataan tidak sesuai konteks materi (${opts.length + 1})');
    }
    final clamped = targetIndex.clamp(0, opts.length);
    opts.insert(clamped, correct);
    return opts;
  }

  static String _clip(String text, int maxLen) {
    final t = text.trim();
    if (t.length <= maxLen) return t;
    return '${t.substring(0, maxLen - 3).trim()}...';
  }

  static String _lowerFirst(String text) {
    if (text.isEmpty) return text;
    if (text.length > 1 && text[1].toUpperCase() == text[1] && text[0].toUpperCase() == text[0]) {
      return text;
    }
    return text[0].toLowerCase() + text.substring(1);
  }
}

class _ExtractedMaterial {
  final List<String> facts;
  final List<String> steps;
  final List<({String term, String predicate, String raw})> definitions;

  const _ExtractedMaterial({
    required this.facts,
    required this.steps,
    required this.definitions,
  });
}
