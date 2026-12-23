import '../../features/subjects/domain/lesson_model.dart';
import '../../features/subjects/domain/quiz_model.dart';
import '../../features/subjects/domain/subject_model.dart';
import '../theme/app_colors.dart';
import 'subject_quiz_bank.dart';

class _SubjectTemplate {
  final String slug;
  final String name;
  final String iconKey;
  final int colorHex;
  final List<String> topics;
  final String formulaHint;

  const _SubjectTemplate({
    required this.slug,
    required this.name,
    required this.iconKey,
    required this.colorHex,
    required this.topics,
    required this.formulaHint,
  });
}

class SeedData {
  SeedData._();

  static final List<_SubjectTemplate> _sdTemplates = [
    _SubjectTemplate(
      slug: 'matematika',
      name: 'Matematika',
      iconKey: 'math',
      colorHex: AppColors.mathColor.toARGB32(),
      topics: [
        'Bilangan & Operasi Hitung Campuran',
        'Pecahan, Desimal & Persen',
        'Keliling, Luas & Volume Bangun',
      ],
      formulaHint: r'$$L = p \times l, \quad L_{\triangle} = \frac{1}{2} \times a \times t, \quad V = p \times l \times t$$',
    ),
    _SubjectTemplate(
      slug: 'bindo',
      name: 'Bahasa Indonesia',
      iconKey: 'indonesian',
      colorHex: AppColors.indonesianColor.toARGB32(),
      topics: [
        'Ide Pokok & Ringkasan Paragraf',
        'Kalimat Efektif, Ejaan & Kata Baku',
        'Puisi, Pantun & Teks Petunjuk',
      ],
      formulaHint: '> Rumus cepat: Kalimat Utama + Kalimat Penjelas = Paragraf Utuh.',
    ),
    _SubjectTemplate(
      slug: 'ipa',
      name: 'IPA',
      iconKey: 'science',
      colorHex: AppColors.scienceColor.toARGB32(),
      topics: [
        'Makhluk Hidup & Ekosistem',
        'Perubahan Wujud & Sifat Benda',
        'Gaya, Energi & Tata Surya',
      ],
      formulaHint: '> Energi tidak dapat diciptakan atau dimusnahkan, hanya berubah bentuk.',
    ),
    _SubjectTemplate(
      slug: 'ips',
      name: 'IPS',
      iconKey: 'social',
      colorHex: AppColors.socialColor.toARGB32(),
      topics: [
        'Lingkungan, Peta & Skala',
        'Kegiatan Ekonomi & Sumber Daya Alam',
        'Keragaman Budaya & Peninggalan Sejarah',
      ],
      formulaHint: r'> Produksi $\rightarrow$ Distribusi $\rightarrow$ Konsumsi.',
    ),
    _SubjectTemplate(
      slug: 'pancasila',
      name: 'Pendidikan Pancasila',
      iconKey: 'civics',
      colorHex: AppColors.civicsColor.toARGB32(),
      topics: [
        'Nilai-Nilai & Lambang Pancasila',
        'Hak, Kewajiban & Aturan Bersama',
        'Persatuan dalam Keberagaman Indonesia',
      ],
      formulaHint: '> Bhinneka Tunggal Ika: Berbeda-beda tetapi tetap satu jua.',
    ),
    _SubjectTemplate(
      slug: 'bing',
      name: 'Bahasa Inggris',
      iconKey: 'english',
      colorHex: AppColors.englishColor.toARGB32(),
      topics: [
        'Daily Greetings, Numbers & Colors',
        'Family, School Objects & Simple Present',
        'Daily Activities & Simple Instructions',
      ],
      formulaHint: '> Pola dasar kalimat: Subject + Verb + Object.',
    ),
    _SubjectTemplate(
      slug: 'seni',
      name: 'Seni Budaya',
      iconKey: 'art',
      colorHex: AppColors.artColor.toARGB32(),
      topics: [
        'Unsur Seni Rupa & Pencampuran Warna',
        'Alat Musik, Irama & Lagu Daerah',
        'Tari Daerah & Menggambar Bentuk',
      ],
      formulaHint: '> Warna primer (pokok): Merah, Kuning, Biru.',
    ),
    _SubjectTemplate(
      slug: 'pjok',
      name: 'PJOK',
      iconKey: 'sport',
      colorHex: AppColors.sportColor.toARGB32(),
      topics: [
        'Gerak Dasar Lokomotor & Nonlokomotor',
        'Gerak Manipulatif & Permainan Bola',
        'Kebugaran Jasmani & Pola Hidup Sehat',
      ],
      formulaHint: r'> Pemanasan $\rightarrow$ Latihan Inti $\rightarrow$ Pendinginan.',
    ),
    _SubjectTemplate(
      slug: 'informatika',
      name: 'Informatika Dasar',
      iconKey: 'informatics',
      colorHex: AppColors.informaticsColor.toARGB32(),
      topics: [
        'Perangkat Keras & Lunak Komputer',
        'Urutan Langkah (Algoritma) & Pola Bilangan',
        'Pengolahan Data & Etika Komputer',
      ],
      formulaHint: r'> Input $\rightarrow$ Proses $\rightarrow$ Output.',
    ),
    _SubjectTemplate(
      slug: 'b_daerah',
      name: 'Bahasa Daerah',
      iconKey: 'local_lang',
      colorHex: AppColors.localLangColor.toARGB32(),
      topics: [
        'Unggah-Ungguh & Kosakata Santun',
        'Cerita Rakyat & Legenda Nusantara',
        'Lagu Daerah, Aksara & Tradisi Lokal',
      ],
      formulaHint: '> Melestarikan bahasa daerah berarti menjaga warisan budaya bangsa.',
    ),
    _SubjectTemplate(
      slug: 'prakarya',
      name: 'Prakarya',
      iconKey: 'craft',
      colorHex: AppColors.craftColor.toARGB32(),
      topics: [
        'Kerajinan Bahan Alam & Tanah Liat',
        'Prinsip 3R & Daur Ulang Kreatif',
        'Pengemasan & Karya Sederhana',
      ],
      formulaHint: '> Prinsip 3R: Reduce, Reuse, Recycle.',
    ),
    _SubjectTemplate(
      slug: 'literasi',
      name: 'Literasi Digital',
      iconKey: 'literacy',
      colorHex: AppColors.literacyColor.toARGB32(),
      topics: [
        'Keamanan Internet & Data Pribadi',
        'Membaca Informasi Akurat & Anti Hoaks',
        'Etika Digital & Kesehatan Memakai Gawai',
      ],
      formulaHint: '> Saring sebelum sharing: cek sumber sebelum percaya dan menyebarkan.',
    ),
  ];

  static final List<_SubjectTemplate> _smpTemplates = [
    _SubjectTemplate(
      slug: 'matematika',
      name: 'Matematika',
      iconKey: 'math',
      colorHex: AppColors.mathColor.toARGB32(),
      topics: [
        'Persamaan & Pertidaksamaan Linear (PLSV)',
        'Teorema Pythagoras',
        'Aritmatika Sosial, Perbandingan & Lingkaran',
      ],
      formulaHint: r'$$ax + b = c, \quad c^2 = a^2 + b^2, \quad L_{\bigcirc} = \pi r^2$$',
    ),
    _SubjectTemplate(
      slug: 'ipa_fisika',
      name: 'IPA Fisika',
      iconKey: 'science',
      colorHex: AppColors.scienceColor.toARGB32(),
      topics: [
        'Hukum Newton, Gaya & Berat',
        'Suhu, Kalor & Pemuaian',
        'Usaha, Energi & Pesawat Sederhana',
      ],
      formulaHint: r'$$F = m \times a, \quad Q = m \cdot c \cdot \Delta T, \quad W = F \times s$$',
    ),
    _SubjectTemplate(
      slug: 'ipa_biologi',
      name: 'IPA Biologi',
      iconKey: 'science',
      colorHex: AppColors.sportColor.toARGB32(),
      topics: [
        'Struktur Sel, Jaringan & Mikroskop',
        'Sistem Pernapasan & Fotosintesis',
        'Sistem Pencernaan & Peredaran Darah',
      ],
      formulaHint: r'$$6CO_2 + 6H_2O \rightarrow C_6H_{12}O_6 + 6O_2$$',
    ),
    _SubjectTemplate(
      slug: 'bindo',
      name: 'Bahasa Indonesia',
      iconKey: 'indonesian',
      colorHex: AppColors.indonesianColor.toARGB32(),
      topics: [
        'Teks Deskripsi & Teks Eksposisi',
        'Teks Berita (ADIKSIMBA) & Persuasi',
        'Teks Prosedur, Puisi & Kata Baku',
      ],
      formulaHint: '> Rumus berita: ADIKSIMBA (Apa, Di mana, Kapan, Siapa, Mengapa, Bagaimana).',
    ),
    _SubjectTemplate(
      slug: 'bing',
      name: 'Bahasa Inggris',
      iconKey: 'english',
      colorHex: AppColors.englishColor.toARGB32(),
      topics: [
        'Simple Present & Past Tense',
        'Descriptive & Narrative Text',
        'Procedure Text & Comparison Degrees',
      ],
      formulaHint: '> Present: S + V1(s/es) | Past: S + V2.',
    ),
    _SubjectTemplate(
      slug: 'ips_sejarah',
      name: 'IPS Sejarah',
      iconKey: 'social',
      colorHex: AppColors.socialColor.toARGB32(),
      topics: [
        'Kerajaan Hindu, Buddha & Islam Nusantara',
        'Masa Kolonial & Pergerakan Nasional',
        'Proklamasi Kemerdekaan & Mempertahankan NKRI',
      ],
      formulaHint: '> Kebangkitan Nasional: 20 Mei 1908 | Sumpah Pemuda: 28 Oktober 1928.',
    ),
    _SubjectTemplate(
      slug: 'ips_geografi',
      name: 'IPS Geografi',
      iconKey: 'literacy',
      colorHex: AppColors.literacyColor.toARGB32(),
      topics: [
        'Letak Astronomis, Geografis & Zona Waktu',
        'Dinamika Iklim, Cuaca & Sumber Daya Alam',
        'Interaksi Keruangan & Negara ASEAN',
      ],
      formulaHint: r'$$\text{Skala} = \frac{\text{Jarak pada Peta}}{\text{Jarak Sebenarnya}}$$',
    ),
    _SubjectTemplate(
      slug: 'pancasila',
      name: 'Pendidikan Pancasila',
      iconKey: 'civics',
      colorHex: AppColors.civicsColor.toARGB32(),
      topics: [
        'Perumusan Pancasila & Norma Masyarakat',
        'UUD NRI 1945 & Kedaulatan Rakyat',
        'Keberagaman & Persatuan NKRI',
      ],
      formulaHint: '> Konstitusi tertinggi Indonesia adalah UUD NRI Tahun 1945.',
    ),
    _SubjectTemplate(
      slug: 'informatika',
      name: 'Informatika',
      iconKey: 'informatics',
      colorHex: AppColors.informaticsColor.toARGB32(),
      topics: [
        'Berpikir Komputasional & Flowchart',
        'Sistem Bilangan Biner & Desimal',
        'Jaringan Komputer, File & Keamanan Data',
      ],
      formulaHint: '> 4 Pilar: Dekomposisi, Pengenalan Pola, Abstraksi, Algoritma.',
    ),
    _SubjectTemplate(
      slug: 'seni',
      name: 'Seni Budaya',
      iconKey: 'art',
      colorHex: AppColors.artColor.toARGB32(),
      topics: [
        'Gambar Perspektif, Arsir & Ilustrasi',
        'Desain Poster & Prinsip Komposisi',
        'Ansambel Musik Tradisional Nusantara',
      ],
      formulaHint: '> Prinsip desain: Kesatuan, Keseimbangan, Irama, Kontras.',
    ),
    _SubjectTemplate(
      slug: 'pjok',
      name: 'PJOK',
      iconKey: 'sport',
      colorHex: AppColors.craftColor.toARGB32(),
      topics: [
        'Permainan Bola Besar (Basket & Voli)',
        'Kebugaran Jasmani & Denyut Nadi Latihan',
        'Atletik, P3K & Kebersihan Diri',
      ],
      formulaHint: '> Denyut nadi latihan ideal: 60% sampai 80% dari (220 - usia).',
    ),
    _SubjectTemplate(
      slug: 'prakarya',
      name: 'Prakarya & Kewirausahaan',
      iconKey: 'local_lang',
      colorHex: AppColors.localLangColor.toARGB32(),
      topics: [
        'Kerajinan Bahan Lunak Alam & Buatan',
        'Teknik Pengolahan Pangan Lokal',
        'Pengemasan & Perhitungan Harga Jual',
      ],
      formulaHint: '> Harga Jual = (Harga Pokok Total + Target Laba) / Jumlah Produk.',
    ),
  ];

  static final List<_SubjectTemplate> _smaTemplates = [
    _SubjectTemplate(
      slug: 'mat_wajib',
      name: 'Matematika Wajib',
      iconKey: 'math',
      colorHex: AppColors.mathColor.toARGB32(),
      topics: [
        'Persamaan & Fungsi Kuadrat',
        'Trigonometri & Aturan Segitiga',
        'Barisan, Deret, Statistika & Peluang',
      ],
      formulaHint: r'$$x_{1,2} = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}, \quad U_n = a + (n-1)b$$',
    ),
    _SubjectTemplate(
      slug: 'mat_minat',
      name: 'Matematika Lanjut',
      iconKey: 'math',
      colorHex: AppColors.artColor.toARGB32(),
      topics: [
        'Limit Fungsi Aljabar & Trigonometri',
        'Turunan Fungsi & Aplikasinya',
        'Integral Tak Tentu & Integral Tentu',
      ],
      formulaHint: r'$$\lim_{x \to c} f(x), \quad \frac{d}{dx}(x^n) = n x^{n-1}, \quad \int x^n dx = \frac{1}{n+1}x^{n+1}+C$$',
    ),
    _SubjectTemplate(
      slug: 'fisika',
      name: 'Fisika',
      iconKey: 'science',
      colorHex: AppColors.informaticsColor.toARGB32(),
      topics: [
        'Kinematika GLBB & Vektor',
        'Listrik Dinamis, Hukum Ohm & Daya',
        'Usaha, Energi Mekanik & Momentum',
      ],
      formulaHint: r'$$v_t = v_0 + a \cdot t, \quad V = I \cdot R, \quad E_k = \frac{1}{2}mv^2$$',
    ),
    _SubjectTemplate(
      slug: 'kimia',
      name: 'Kimia',
      iconKey: 'science',
      colorHex: AppColors.scienceColor.toARGB32(),
      topics: [
        'Struktur Atom, Ion & Ikatan Kimia',
        'Stoikiometri, Konsep Mol & Molaritas',
        'Larutan Asam-Basa, pH & Termokimia',
      ],
      formulaHint: r'$$n = \frac{m}{M_r}, \quad M = \frac{n}{V}, \quad \text{pH} = -\log[H^+]$$',
    ),
    _SubjectTemplate(
      slug: 'biologi',
      name: 'Biologi',
      iconKey: 'science',
      colorHex: AppColors.sportColor.toARGB32(),
      topics: [
        'Metabolisme, Enzim & Respirasi Sel',
        'Genetika, DNA & Persilangan Mendel',
        'Mutasi, Evolusi & Bioteknologi',
      ],
      formulaHint: r'> Dogma sentral: DNA $\rightarrow$ mRNA $\rightarrow$ Protein.',
    ),
    _SubjectTemplate(
      slug: 'ekonomi',
      name: 'Ekonomi',
      iconKey: 'social',
      colorHex: AppColors.craftColor.toARGB32(),
      topics: [
        'Permintaan, Penawaran & Keseimbangan Pasar',
        'Pendapatan Nasional, Inflasi & Pertumbuhan',
        'Kebijakan Moneter, Fiskal & Akuntansi Dasar',
      ],
      formulaHint: r'$$GDP = C + I + G + (X - M), \quad \text{Aset} = \text{Liabilitas} + \text{Ekuitas}$$',
    ),
    _SubjectTemplate(
      slug: 'sejarah',
      name: 'Sejarah',
      iconKey: 'social',
      colorHex: AppColors.socialColor.toARGB32(),
      topics: [
        'Konsep Berpikir Sejarah & Pergerakan Nasional',
        'Proklamasi Kemerdekaan & Perjuangan Diplomasi',
        'Orde Baru, Reformasi 1998 & Peran Global',
      ],
      formulaHint: '> 3 unsur utama sejarah: Manusia, Ruang, dan Waktu.',
    ),
    _SubjectTemplate(
      slug: 'geografi',
      name: 'Geografi',
      iconKey: 'literacy',
      colorHex: AppColors.literacyColor.toARGB32(),
      topics: [
        'Prinsip Geografi, Litosfer & Atmosfer',
        'Siklus Hidrologi & Mitigasi Bencana',
        'Penginderaan Jauh, Peta & SIG',
      ],
      formulaHint: '> Prinsip geografi: Persebaran, Interelasi, Deskripsi, Korologi.',
    ),
    _SubjectTemplate(
      slug: 'sosiologi',
      name: 'Sosiologi',
      iconKey: 'civics',
      colorHex: AppColors.civicsColor.toARGB32(),
      topics: [
        'Interaksi Sosial, Sosialisasi & Nilai Norma',
        'Struktur, Stratifikasi & Mobilitas Sosial',
        'Konflik, Integrasi & Perubahan Sosial Global',
      ],
      formulaHint: '> Syarat interaksi sosial: Kontak Sosial dan Komunikasi.',
    ),
    _SubjectTemplate(
      slug: 'bindo',
      name: 'Bahasa Indonesia',
      iconKey: 'indonesian',
      colorHex: AppColors.indonesianColor.toARGB32(),
      topics: [
        'Teks Editorial & Fakta-Opini',
        'Karya Ilmiah, Sistematika & Daftar Pustaka',
        'Kalimat Efektif, Kata Serapan & Paragraf',
      ],
      formulaHint: '> Struktur Karya Ilmiah: Pendahuluan, Tinjauan Pustaka, Metode, Hasil, Simpulan.',
    ),
    _SubjectTemplate(
      slug: 'bing',
      name: 'Bahasa Inggris',
      iconKey: 'english',
      colorHex: AppColors.englishColor.toARGB32(),
      topics: [
        'Analytical Exposition & Passive Voice',
        'Conditional Sentences (Type 1, 2, 3)',
        'Discussion Text, Connectors & Reading',
      ],
      formulaHint: '> Type 1: If + S + V1, S + will + V1.',
    ),
    _SubjectTemplate(
      slug: 'informatika',
      name: 'Informatika',
      iconKey: 'informatics',
      colorHex: AppColors.localLangColor.toARGB32(),
      topics: [
        'Struktur Data (Stack, Queue, Binary Tree)',
        'Algoritma Pencarian & Kompleksitas Big-O',
        'Basis Data SQL & Keamanan Jaringan',
      ],
      formulaHint: r'> Kompleksitas pencarian biner (Binary Search): $O(\log n)$.',
    ),
  ];

  static List<_SubjectTemplate> _templatesFor(String jenjang) {
    switch (jenjang) {
      case 'SD':
        return _sdTemplates;
      case 'SMA':
        return _smaTemplates;
      default:
        return _smpTemplates;
    }
  }

  static String _jenjangForKelas(int kelas) {
    if (kelas <= 6) return 'SD';
    if (kelas <= 9) return 'SMP';
    return 'SMA';
  }

  static final List<SubjectModel> subjects = _buildSubjects();
  static final List<LessonModel> lessons = _buildLessons();
  static final List<QuizQuestionModel> quizQuestions = _buildQuizzes();

  static List<SubjectModel> _buildSubjects() {
    final result = <SubjectModel>[];
    for (int kelas = 1; kelas <= 12; kelas++) {
      final jenjang = _jenjangForKelas(kelas);
      final templates = _templatesFor(jenjang);
      for (final tpl in templates) {
        result.add(
          SubjectModel(
            id: 'k${kelas}_${tpl.slug}',
            name: tpl.name,
            jenjang: jenjang,
            kelas: kelas,
            description: '${tpl.topics.first} & ${tpl.topics.last}',
            iconKey: tpl.iconKey,
            colorHex: tpl.colorHex,
          ),
        );
      }
    }
    return result;
  }

  static List<LessonModel> _buildLessons() {
    final result = <LessonModel>[];
    for (int kelas = 1; kelas <= 12; kelas++) {
      final jenjang = _jenjangForKelas(kelas);
      final templates = _templatesFor(jenjang);
      for (final tpl in templates) {
        final subjectId = 'k${kelas}_${tpl.slug}';
        for (int i = 0; i < tpl.topics.length; i++) {
          final topic = tpl.topics[i];
          result.add(
            LessonModel(
              id: '${subjectId}_l${i + 1}',
              subjectId: subjectId,
              title: topic,
              jenjang: jenjang,
              kelas: kelas,
              orderIndex: i + 1,
              durationMinutes: 12 + (i * 3),
              summary: 'Pembahasan lengkap $topic untuk $jenjang Kelas $kelas beserta contoh soal.',
              contentMarkdown: SubjectQuizBank.lessonMarkdown(
                jenjang: jenjang,
                kelas: kelas,
                slug: tpl.slug,
                topicIndex: i,
                topicTitle: topic,
                formulaHint: tpl.formulaHint,
              ),
            ),
          );
        }
      }
    }
    return result;
  }

  static List<QuizQuestionModel> _buildQuizzes() {
    final result = <QuizQuestionModel>[];
    for (int kelas = 1; kelas <= 12; kelas++) {
      final jenjang = _jenjangForKelas(kelas);
      final templates = _templatesFor(jenjang);
      for (final tpl in templates) {
        final subjectId = 'k${kelas}_${tpl.slug}';
        for (int i = 0; i < tpl.topics.length; i++) {
          final lessonId = '${subjectId}_l${i + 1}';
          result.addAll(
            SubjectQuizBank.buildForLesson(
              lessonId: lessonId,
              jenjang: jenjang,
              slug: tpl.slug,
              topicIndex: i,
            ),
          );
        }
      }
    }
    return result;
  }
}
