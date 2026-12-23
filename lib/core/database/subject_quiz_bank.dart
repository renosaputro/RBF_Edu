import '../../features/subjects/domain/quiz_model.dart';
import '../utils/text_sanitizer.dart';
import 'lesson_bodies_sd.dart';
import 'lesson_bodies_sma.dart';
import 'lesson_bodies_smp.dart';
import 'quiz_bank_sd.dart';
import 'quiz_bank_sma.dart';
import 'quiz_bank_smp.dart';
import 'quiz_seed.dart';

export 'quiz_seed.dart';

class SubjectQuizBank {
  SubjectQuizBank._();

  static final Map<String, String> _lessonBodies = {
    ...lessonBodiesSd,
    ...lessonBodiesSmp,
    ...lessonBodiesSma,
  };

  static final Map<String, List<QuizSeed>> _banks = {
    ...quizBankSd,
    ...quizBankSmp,
    ...quizBankSma,
  };

  static List<QuizQuestionModel> buildForLesson({
    required String lessonId,
    required String jenjang,
    required String slug,
    required int topicIndex,
  }) {
    final key = '${jenjang.toLowerCase()}_${slug}_${topicIndex + 1}';
    final seeds = _banks[key] ??
        _banks['${jenjang.toLowerCase()}_${slug}_1'] ??
        _fallbackBySlug(slug);

    return List<QuizQuestionModel>.generate(seeds.length, (idx) {
      final s = seeds[idx];
      return QuizQuestionModel(
        id: 'q_${lessonId}_${idx + 1}',
        lessonId: lessonId,
        type: s.type,
        question: TextSanitizer.clean(s.question),
        options: s.options.map(TextSanitizer.clean).toList(),
        correctIndex: s.correctIndex,
        explanation: TextSanitizer.clean(s.explanation),
      );
    });
  }

  static List<QuizSeed>? findExactTopicMatch(
    String jenjang,
    String slug, {
    required String topicTitle,
    String conversationText = '',
  }) {
    final j = jenjang.toLowerCase();
    final titleLower = topicTitle.toLowerCase();
    final bodyLower = conversationText.toLowerCase();
    final hasGenericTitle = titleLower.trim().isEmpty ||
        titleLower.contains('gambar') ||
        titleLower.startsWith('materi ');
    final primaryHint = hasGenericTitle ? '$titleLower $bodyLower' : titleLower;

    final topicNum = _detectExactTopicNumber(slug, primaryHint);
    if (topicNum == null) return null;
    return _banks['${j}_${slug}_$topicNum'];
  }

  static List<QuizSeed> forSubjectSlug(
    String jenjang,
    String slug, {
    String contextHint = '',
  }) {
    final j = jenjang.toLowerCase();
    final exact = findExactTopicMatch(
      jenjang,
      slug,
      topicTitle: contextHint,
      conversationText: contextHint,
    );
    if (exact != null) return exact;

    return _banks['${j}_${slug}_1'] ??
        _banks['${j}_$slug'] ??
        _fallbackBySlug(slug);
  }

  static int? _detectExactTopicNumber(String slug, String hint) {
    bool hasAny(List<String> keys) => keys.any(hint.contains);

    if (slug == 'matematika') {
      if (hasAny(['operasi hitung campuran', 'fpb', 'kpk', 'bilangan prima', 'bilangan bulat'])) {
        return 1;
      }
      if (hasAny(['plsv', 'persamaan linear', 'pertidaksamaan linear'])) return 1;
      if (hasAny(['pecahan', 'desimal', 'persen', 'pythagoras', 'segitiga siku'])) {
        return 2;
      }
      if (hasAny(['luas persegi', 'keliling persegi', 'luas segitiga', 'volume kubus', 'volume balok', 'lingkaran', 'aritmatika sosial', 'perbandingan senilai'])) {
        return 3;
      }
      return null;
    } else if (slug == 'mat_wajib') {
      if (hasAny(['persamaan kuadrat', 'fungsi kuadrat', 'diskriminan'])) return 1;
      if (hasAny(['trigonometri', 'sinus', 'cosinus', 'aturan sinus', 'aturan cosinus'])) return 2;
      if (hasAny(['barisan', 'deret', 'aritmatika', 'geometri', 'statistika', 'peluang'])) {
        return 3;
      }
      return null;
    } else if (slug == 'mat_minat') {
      if (hasAny(['limit fungsi', 'limit aljabar', 'limit trigonometri'])) return 1;
      if (hasAny(['turunan', 'gradien', 'stasioner'])) return 2;
      if (hasAny(['integral', 'antiturunan'])) return 3;
      return null;
    } else if (slug == 'kimia') {
      if (hasAny(['struktur atom', 'ikatan kimia', 'konfigurasi elektron'])) return 1;
      if (hasAny(['mol', 'stoikiometri', 'molaritas'])) return 2;
      if (hasAny(['asam basa', 'asam-basa', 'termokimia', 'entalpi'])) return 3;
      return null;
    } else if (slug == 'fisika' || slug == 'ipa_fisika') {
      if (hasAny(['hukum newton', 'glbb', 'kinematika'])) return 1;
      if (hasAny(['kalor', 'pemuaian', 'listrik dinamis', 'hukum ohm'])) return 2;
      if (hasAny(['usaha dan energi', 'energi mekanik', 'momentum', 'pesawat sederhana'])) return 3;
      return null;
    } else if (slug == 'ipa_biologi') {
      if (hasAny(['struktur sel', 'organel sel', 'mikroskop'])) return 1;
      if (hasAny(['pernapasan', 'fotosintesis', 'alveolus'])) return 2;
      if (hasAny(['pencernaan', 'peredaran darah', 'jantung'])) return 3;
      return null;
    } else if (slug == 'biologi') {
      if (hasAny(['metabolisme', 'enzim', 'respirasi sel'])) return 1;
      if (hasAny(['genetika', 'dna', 'mendel'])) return 2;
      if (hasAny(['mutasi', 'evolusi', 'bioteknologi'])) return 3;
      return null;
    } else if (slug == 'informatika') {
      if (hasAny(['berpikir komputasional', 'flowchart', 'perangkat keras', 'binary tree', 'stack', 'queue'])) return 1;
      if (hasAny(['bilangan biner', 'binary search', 'big-o'])) return 2;
      if (hasAny(['jaringan komputer', 'basis data', 'keamanan jaringan'])) return 3;
      return null;
    }
    return null;
  }

  static String lessonMarkdown({
    required String jenjang,
    required int kelas,
    required String slug,
    required int topicIndex,
    required String topicTitle,
    required String formulaHint,
  }) {
    final key = '${jenjang.toLowerCase()}_${slug}_${topicIndex + 1}';
    final detail = _lessonBodies[key];
    final cleanHint = TextSanitizer.clean(formulaHint);

    if (detail != null) {
      return TextSanitizer.clean('''
Judul: $topicTitle

Materi $jenjang Kelas $kelas

$detail

Bagian: Ringkasan Inti
$cleanHint
''');
    }

    return TextSanitizer.clean('''
Judul: $topicTitle

Materi $jenjang Kelas $kelas

Bagian: Ringkasan Inti
$cleanHint
''');
  }

  static List<QuizSeed> _fallbackBySlug(String slug) {
    for (final entry in _banks.entries) {
      if (entry.key.contains(slug)) return entry.value;
    }
    return _banks['smp_matematika_1']!;
  }
}
