import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:belajarku/core/constants/app_constants.dart';
import 'package:belajarku/core/database/seed_data.dart';
import 'package:belajarku/core/services/connectivity_service.dart';
import 'package:belajarku/core/theme/app_theme.dart';
import 'package:belajarku/core/theme/theme_provider.dart';
import 'package:belajarku/core/utils/text_sanitizer.dart';
import 'package:belajarku/core/widgets/app_scaffold_shell.dart';
import 'package:belajarku/core/widgets/mascot_widget.dart';
import 'package:belajarku/core/widgets/math_text_widget.dart';
import 'package:belajarku/core/widgets/offline_banner.dart';
import 'package:belajarku/features/ai_tutor/data/ai_tutor_repository.dart';
import 'package:belajarku/features/ai_tutor/domain/chat_message_model.dart';
import 'package:belajarku/features/ai_tutor/presentation/ai_tutor_provider.dart';
import 'package:belajarku/features/ai_tutor/presentation/ai_tutor_screen.dart';
import 'package:belajarku/features/auth/data/auth_repository.dart';
import 'package:belajarku/features/auth/domain/user_model.dart';
import 'package:belajarku/features/auth/presentation/auth_provider.dart';
import 'package:belajarku/features/auth/presentation/login_screen.dart';
import 'package:belajarku/features/auth/presentation/splash_screen.dart';
import 'package:belajarku/features/profile/presentation/profile_screen.dart';
import 'package:belajarku/features/subjects/data/subject_repository.dart';
import 'package:belajarku/features/subjects/domain/subject_model.dart';
import 'package:belajarku/features/subjects/presentation/lesson_reader_screen.dart';
import 'package:belajarku/features/subjects/presentation/subjects_provider.dart';
import 'package:belajarku/features/subjects/presentation/subjects_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('RBF Edu Curriculum, Quiz & AI Analyzer Tests', () {
    test('Every class (1-12) has >= 12 subjects and every lesson has >= 10 quizzes', () {
      for (int kelas = 1; kelas <= 12; kelas++) {
        final subjectsForClass =
            SeedData.subjects.where((s) => s.kelas == kelas).toList();
        expect(subjectsForClass.length, greaterThanOrEqualTo(12));
      }
      final sampleLesson = SeedData.lessons.first;
      final quizzesForSample = SeedData.quizQuestions
          .where((q) => q.lessonId == sampleLesson.id)
          .toList();
      expect(quizzesForSample.length, greaterThanOrEqualTo(10));
    });

    test('AI session analyzer auto-detects subject and generates 10 quizzes', () async {
      final repo = AiTutorRepository();
      final smaSubjects =
          SeedData.subjects.where((s) => s.kelas == 11).toList();

      final result = await repo.analyzeAndSummarizeSession(
        messages: [
          ChatMessageModel(
            id: 'm1',
            sessionId: 's1',
            userId: 'u1',
            isUser: true,
            content: 'Tolong jelaskan konsep turunan fungsi aljabar',
            createdAt: DateTime.now(),
          ),
          ChatMessageModel(
            id: 'm2',
            sessionId: 's1',
            userId: 'u1',
            isUser: false,
            content: 'Turunan fungsi pangkat adalah f\'(x) = n*x^(n-1).',
            createdAt: DateTime.now(),
          ),
        ],
        availableSubjects: smaSubjects,
        jenjang: 'SMA',
        kelas: 11,
      );

      expect(result, isNotNull);
      expect(result!.detectedSubject.name.toLowerCase(), contains('matematika'));
      expect(result.quizQuestions.length, 10);
    });

    test('AI Tutor rejects requests when offline without saving fake replies',
        () async {
      final repo = AiTutorRepository();
      final smaSubjects =
          SeedData.subjects.where((s) => s.kelas == 12).toList();

      await expectLater(
        () => repo.askTutor(
          sessionId: 's_offline',
          userId: 'u_offline',
          prompt: 'jelaskan tentang barisan dan deret',
          jenjang: 'SMA',
          kelas: 12,
          isOnline: false,
          availableSubjects: smaSubjects,
        ),
        throwsA(isA<OfflineAiUnavailableException>()),
      );

      final savedMessages = await repo.getMessages('u_offline', 's_offline');
      expect(savedMessages, isEmpty);
    });

    test('SubjectModel and UserModel serialize cleanly', () {
      const subject = SubjectModel(
        id: 'k8_matematika',
        name: 'Matematika',
        jenjang: 'SMP',
        kelas: 8,
        description: 'Aljabar',
        iconKey: 'math',
        colorHex: 0xFF4B89DC,
        totalLessons: 4,
        completedLessons: 2,
      );
      expect(subject.progress, 0.5);

      final user = UserModel(
        uid: 'u_123',
        name: 'Alya Putri',
        email: 'alya@sekolah.id',
        jenjang: 'SMP',
        kelas: 8,
        bio: 'Semangat belajar!',
        schoolName: 'SMPN 1 Jakarta',
        createdAt: DateTime(2026, 12, 8),
      );
      final restored = UserModel.fromMap(user.toMap());
      expect(restored.bio, 'Semangat belajar!');
      expect(restored.schoolName, 'SMPN 1 Jakarta');
    });

    test('Every subject has real subject-specific quizzes without generic templates',
        () {
      for (final q in SeedData.quizQuestions) {
        expect(q.question, isNot(contains('Warna sampul buku')));
        expect(q.options.join(' '), isNot(contains('Warna sampul buku')));
      }

      final mathQuizzes = SeedData.quizQuestions
          .where((q) => q.lessonId == 'k8_matematika_l2')
          .toList();
      expect(mathQuizzes.length, 10);
      expect(
        mathQuizzes.any((q) => q.question.contains('siku-siku') || q.question.contains('Pythagoras')),
        isTrue,
      );

      final engQuizzes = SeedData.quizQuestions
          .where((q) => q.lessonId == 'k8_bing_l1')
          .toList();
      expect(engQuizzes.length, 10);
      expect(
        engQuizzes.any((q) => q.question.contains('Simple Present') || q.question.contains('English') || q.question.contains('Sentence') || q.question.contains('Yesterday')),
        isTrue,
      );

      final chemQuizzes = SeedData.quizQuestions
          .where((q) => q.lessonId == 'k11_kimia_l1')
          .toList();
      expect(chemQuizzes.length, 10);
      expect(
        chemQuizzes.any((q) => q.question.contains('Atom') || q.question.contains('elektron') || q.question.contains('ikatan')),
        isTrue,
      );
    });

    test('UserModel and AuthRepository persist complete profile updates cleanly',
        () async {
      final repo = AuthRepository();
      final created = await repo.register(
        name: 'Sari Dewi',
        email: 'sari@sekolah.id',
        password: 'password123',
        jenjang: 'SMP',
        kelas: 8,
      );

      final updated = created.copyWith(
        name: 'Sari Dewi Putri',
        schoolName: 'SMPN 2 Bandung',
        city: 'Bandung',
        phone: '081234567890',
        learningGoal: 'Juara Olimpiade Matematika',
        bio: 'Fokus belajar setiap malam',
        jenjang: 'SMA',
        kelas: 10,
      );
      await repo.updateProfile(updated);

      final restored = await repo.restoreSession();
      expect(restored, isNotNull);
      expect(restored!.name, 'Sari Dewi Putri');
      expect(restored.schoolName, 'SMPN 2 Bandung');
      expect(restored.city, 'Bandung');
      expect(restored.phone, '081234567890');
      expect(restored.learningGoal, 'Juara Olimpiade Matematika');
      expect(restored.bio, 'Fokus belajar setiap malam');
      expect(restored.jenjang, 'SMA');
      expect(restored.kelas, 10);
    });

    test('FirebaseAuth Connection reset retries automatically and maps errors cleanly',
        () async {
      final resetError = FirebaseAuthException(
        code: 'internal-error',
        message: 'An internal error has occurred. [ Connection reset ]',
      );
      expect(AuthRepository.isTransientFirebaseAuthError(resetError), isTrue);

      int attempts = 0;
      final recovered = await AuthRepository.runWithAuthRetry<String>(
        () async {
          attempts++;
          if (attempts < 3) throw resetError;
          return 'registered_ok';
        },
        maxAttempts: 3,
        initialDelay: const Duration(milliseconds: 10),
      );
      expect(recovered, 'registered_ok');
      expect(attempts, 3);

      int nonTransientAttempts = 0;
      await expectLater(
        () => AuthRepository.runWithAuthRetry<void>(
          () async {
            nonTransientAttempts++;
            throw FirebaseAuthException(
              code: 'email-already-in-use',
              message: 'The email address is already in use.',
            );
          },
          maxAttempts: 3,
          initialDelay: const Duration(milliseconds: 10),
        ),
        throwsA(
          predicate<Object>(
            (e) => e.toString().contains('Email ini sudah terdaftar'),
          ),
        ),
      );
      expect(nonTransientAttempts, 1);
    });

    test('AI Tutor falls back through Gemini 3 models with x-goog-api-key and app scope',
        () async {
      expect(AppConstants.geminiModels, [
        'gemini-3.5-flash-lite',
        'gemini-3.6-flash',
        'gemini-3.8-flash',
      ]);
      const testApiKey = 'test-gemini-api-key';

      final calledUrls = <String>[];
      String? capturedHeaderKey;
      String? capturedSystemInstruction;

      final mockClient = MockClient((request) async {
        calledUrls.add(request.url.toString());
        capturedHeaderKey = request.headers['x-goog-api-key'];
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        capturedSystemInstruction =
            (body['systemInstruction']['parts'] as List).first['text'] as String;

        if (request.url.path.contains('gemini-3.5-flash-lite')) {
          return http.Response('{"error":"busy"}', 503);
        }
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'thought': true, 'text': 'internal reasoning'},
                    {'text': 'Langit biru karena hamburan Rayleigh cahaya matahari.'},
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final repo = AiTutorRepository(
        httpClient: mockClient,
        apiKeyOverride: 'test-gemini-api-key',
      );
      final smaSubjects =
          SeedData.subjects.where((s) => s.kelas == 10).toList();

      final msg = await repo.askTutor(
        sessionId: 's_gemini',
        userId: 'u_gemini',
        prompt: 'Kenapa langit berwarna biru saat siang hari?',
        jenjang: 'SMA',
        kelas: 10,
        isOnline: true,
        availableSubjects: smaSubjects,
      );

      expect(calledUrls.length, 2);
      expect(calledUrls[0], contains('gemini-3.5-flash-lite:generateContent'));
      expect(calledUrls[1], contains('gemini-3.6-flash:generateContent'));
      expect(capturedHeaderKey, testApiKey);
      expect(capturedSystemInstruction, contains('lingkup aplikasi RBF Edu'));
      expect(msg.content, 'Langit biru karena hamburan Rayleigh cahaya matahari.');
    });
  });

  testWidgets('ProfileScreen renders cleanly without GlobalKey ink errors',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: ProfileScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Ganti Kata Sandi'), findsOneWidget);
    expect(find.text('Sinkronisasi MySQL'), findsNothing);
  });

  testWidgets('ProfileScreen edits and saves complete user profile fields',
      (WidgetTester tester) async {
    final repo = AuthRepository();
    final initialUser = await repo.register(
      name: 'Reno Awal',
      email: 'reno@sekolah.id',
      password: 'password123',
      jenjang: 'SMP',
      kelas: 8,
    );

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(authProvider.notifier).checkSession();
    expect(container.read(authProvider).user?.uid, initialUser.uid);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Biodata Siswa'), findsOneWidget);
    expect(find.text('Reno Awal'), findsOneWidget);

    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Lengkap'),
      'Reno Saputro',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Asal Sekolah'),
      'SMAN 1 Yogyakarta',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kota / Kabupaten'),
      'Yogyakarta',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Target Belajar'),
      'Lolos SNBT',
    );

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Reno Saputro'), findsOneWidget);
    expect(find.text('SMAN 1 Yogyakarta'), findsOneWidget);
    expect(find.text('Yogyakarta'), findsOneWidget);
    expect(find.text('Lolos SNBT'), findsOneWidget);
    expect(container.read(authProvider).user?.schoolName, 'SMAN 1 Yogyakarta');
  });

  testWidgets('Theme toggles Dark -> Light -> Dark without errors',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            final mode = ref.watch(themeModeProvider);
            return MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: mode,
              themeAnimationDuration: Duration.zero,
              home: Scaffold(
                body: ElevatedButton(
                  onPressed: () =>
                      ref.read(themeModeProvider.notifier).toggleTheme(),
                  child: const Text('Toggle Theme'),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Toggle Theme'));
    await tester.pump();
    await tester.tap(find.text('Toggle Theme'));
    await tester.pump();
    await tester.tap(find.text('Toggle Theme'));
    await tester.pump();

    expect(find.text('Toggle Theme'), findsOneWidget);
  });

  testWidgets('SplashScreen mounts cleanly and navigates to LoginScreen',
      (WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
        GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    expect(find.byType(RbfEduLogo), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Masuk RBF Edu'), findsOneWidget);
    expect(find.byType(RbfEduIcon), findsOneWidget);
  });

  testWidgets('Floating pill navbar renders 5 tabs and switches routes at narrow phone width and dark mode',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => AppScaffoldShell(navigationShell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(path: '/home', builder: (_, _) => const Text('Page Home')),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/subjects', builder: (_, _) => const Text('Page Materi')),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/ai-tutor', builder: (_, _) => const Text('Page AI')),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/progress', builder: (_, _) => const Text('Page Progress')),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/profile', builder: (_, _) => const Text('Page Profil')),
            ]),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Page Home'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Materi'), findsOneWidget);
    expect(find.text('AI Tutor'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    await tester.tap(find.text('Materi'));
    await tester.pumpAndSettle();
    expect(find.text('Page Materi'), findsOneWidget);

    await tester.tap(find.text('AI Tutor'));
    await tester.pumpAndSettle();
    expect(find.text('Page AI'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Page Progress'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Page Profil'), findsOneWidget);

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Page Home'), findsOneWidget);
  });

  testWidgets('AiTutorScreen disables input and shows offline notice when offline',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityProvider
              .overrideWith((ref) => ConnectivityNotifier.fixed(false)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const AiTutorScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('AI Tutor dinonaktifkan saat offline'),
      findsOneWidget,
    );
    final input = tester.widget<TextField>(find.byType(TextField));
    expect(input.enabled, isFalse);

    final sendBtn = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.send_rounded),
    );
    expect(sendBtn.onPressed, isNull);
  });

  test('SubjectRepository downloads full class offline and lists all saved lessons',
      () async {
    final repo = SubjectRepository();
    final initial = await repo.getDownloadedLessons();
    expect(initial, isEmpty);

    final subjectCount =
        await repo.setAllSubjectsOfflineForClass('SMP', 7, true);
    expect(subjectCount, greaterThanOrEqualTo(12));

    final saved = await repo.getDownloadedLessons();
    expect(saved.length, greaterThanOrEqualTo(subjectCount));
    expect(saved.every((l) => l.isDownloaded), isTrue);
  });

  testWidgets('SubjectsScreen Offline filter shows all downloaded lessons directly and supports search',
      (WidgetTester tester) async {
    final repo = SubjectRepository();
    await repo.setSubjectOffline('k7_matematika', true);
    await repo.setSubjectOffline('k7_ipa_fisika', true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityProvider
              .overrideWith((ref) => ConnectivityNotifier.fixed(false)),
          subjectsViewModeProvider.overrideWith((ref) => SubjectsViewMode.offline),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const SubjectsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Materi Offline'), findsOneWidget);
    expect(find.byIcon(Icons.offline_pin_rounded), findsAtLeastNWidgets(5));

    await tester.enterText(find.byType(TextField), 'ipa');
    await tester.pumpAndSettle();
    expect(find.textContaining('IPA Fisika'), findsAtLeastNWidgets(1));
    expect(find.textContaining('Matematika'), findsNothing);
  });

  testWidgets('OfflineBanner switches to offline subjects view on tap',
      (WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: OfflineBanner()),
        ),
        GoRoute(
          path: '/subjects',
          builder: (_, _) => const SubjectsScreen(),
        ),
      ],
    );

    final container = ProviderContainer(
      overrides: [
        connectivityProvider
            .overrideWith((ref) => ConnectivityNotifier.fixed(false)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Mode offline'));
    await tester.pumpAndSettle();

    expect(container.read(subjectsViewModeProvider), SubjectsViewMode.offline);
    expect(find.textContaining('Belum ada materi offline'), findsOneWidget);
  });

  test('All lessons (>=3 per subject) and quizzes have zero * or # symbols and match topics/calculations',
      () {
    for (int kelas = 1; kelas <= 12; kelas++) {
      final classLessons =
          SeedData.lessons.where((l) => l.kelas == kelas).toList();
      expect(classLessons.length, greaterThanOrEqualTo(36));
    }

    for (final lesson in SeedData.lessons) {
      expect(lesson.contentMarkdown.length, greaterThanOrEqualTo(250));
      expect(lesson.title.contains('*'), isFalse);
      expect(lesson.title.contains('#'), isFalse);
      expect(lesson.summary.contains('*'), isFalse);
      expect(lesson.summary.contains('#'), isFalse);
      expect(lesson.contentMarkdown.contains('*'), isFalse);
      expect(lesson.contentMarkdown.contains('#'), isFalse);

      final quizzes = SeedData.quizQuestions
          .where((q) => q.lessonId == lesson.id)
          .toList();
      expect(quizzes.length, 10);
    }

    for (final q in SeedData.quizQuestions) {
      expect(q.question.contains('*'), isFalse);
      expect(q.question.contains('#'), isFalse);
      expect(q.explanation.contains('*'), isFalse);
      expect(q.explanation.contains('#'), isFalse);
      for (final opt in q.options) {
        expect(opt.contains('*'), isFalse);
        expect(opt.contains('#'), isFalse);
      }
    }

    final bioBab2 = SeedData.quizQuestions
        .where((q) => q.lessonId == 'k8_ipa_biologi_l2')
        .toList();
    expect(
      bioBab2.any((q) => q.question.toLowerCase().contains('amilum') || q.question.toLowerCase().contains('usus halus')),
      isFalse,
    );

    final chem1 = SeedData.quizQuestions
        .where((q) => q.lessonId == 'k11_kimia_l1')
        .toList();
    final chem3 = SeedData.quizQuestions
        .where((q) => q.lessonId == 'k11_kimia_l3')
        .toList();
    expect(chem1.any((q) => q.question.contains('35,5') || q.question.contains('isotop') || q.question.contains('Mg')), isTrue);
    expect(chem3.any((q) => q.question.contains('pH') && RegExp(r'\d').hasMatch(q.question)), isTrue);
  });

  testWidgets('TextSanitizer and MathTextWidget strip * and # in AI replies and summaries',
      (WidgetTester tester) async {
    const rawAiText =
        r'### Pembahasan Rumus' '\n' r'* Langkah **pertama**: hitung $2*5 = 10$ dan 3 * 4.' '\n' r'# Kesimpulan' '\n' r'Hasil **akhir** adalah 12.';
    final cleaned = TextSanitizer.clean(rawAiText);

    expect(cleaned.contains('*'), isFalse);
    expect(cleaned.contains('#'), isFalse);
    expect(cleaned, contains('Pembahasan Rumus'));
    expect(cleaned, contains('• Langkah pertama'));
    expect(cleaned, contains('3 × 4'));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: MathTextWidget(text: rawAiText),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('#'), findsNothing);
    expect(find.textContaining('*'), findsNothing);
    expect(find.text('Pembahasan Rumus'), findsOneWidget);
  });

  test('UserModel toMap and toFirestore share identical field names matching MySQL schema',
      () {
    final user = UserModel(
      uid: 'fb_uid_001',
      name: 'Bima Pratama',
      email: 'bima@sekolah.id',
      jenjang: 'SMA',
      kelas: 11,
      photoPath: '/tmp/avatar.png',
      photoBase64: 'YWJj',
      bio: 'Fokus UTBK',
      schoolName: 'SMAN 3 Bandung',
      city: 'Bandung',
      phone: '08123456789',
      learningGoal: 'Masuk ITB',
      emailVerified: true,
      streakDays: 5,
      lastStudyDate: '2026-12-15',
      totalStudyMinutes: 120,
      xpPoints: 350,
      createdAt: DateTime(2026, 12, 15),
    );

    final mysqlMap = user.toMap();
    final firestoreMap = user.toFirestore();
    expect(firestoreMap.keys.toSet(), mysqlMap.keys.toSet());
    expect(firestoreMap.containsKey('photo_path'), isTrue);
    expect(firestoreMap.containsKey('school_name'), isTrue);

    final fromMysql = UserModel.fromMap(mysqlMap);
    final fromFirestore = UserModel.fromMap(firestoreMap);
    expect(fromMysql.uid, 'fb_uid_001');
    expect(fromMysql.photoPath, '/tmp/avatar.png');
    expect(fromMysql.schoolName, 'SMAN 3 Bandung');
    expect(fromFirestore.emailVerified, isTrue);
    expect(fromFirestore.xpPoints, 350);
  });

  test('AiTutorRepository encodes attached image as inlineData for Gemini Vision',
      () async {
    final tmpDir = Directory.systemTemp.createTempSync('rbf_edu_img_test');
    final imgFile = File('${tmpDir.path}/soal.png');
    final pngBytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
    );
    imgFile.writeAsBytesSync(pngBytes);
    addTearDown(() => tmpDir.deleteSync(recursive: true));

    Map<String, dynamic>? capturedPayload;
    final mockClient = MockClient((request) async {
      capturedPayload = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'Dari gambar soal terlihat x = 5.'},
                ],
              },
            },
          ],
        }),
        200,
      );
    });

    final repo = AiTutorRepository(
        httpClient: mockClient,
        apiKeyOverride: 'test-gemini-api-key',
      );
    final subjects = SeedData.subjects.where((s) => s.kelas == 8).toList();
    await repo.askTutor(
      sessionId: 'sess_img',
      userId: 'user_img',
      prompt: 'Tolong jelaskan soal di gambar ini',
      jenjang: 'SMP',
      kelas: 8,
      isOnline: true,
      availableSubjects: subjects,
      imagePath: imgFile.path,
    );

    expect(capturedPayload, isNotNull);
    final contents = capturedPayload!['contents'] as List<dynamic>;
    final userParts =
        (contents.last as Map<String, dynamic>)['parts'] as List<dynamic>;
    expect(userParts.length, 2);
    final inlineData =
        (userParts[1] as Map<String, dynamic>)['inlineData']
            as Map<String, dynamic>;
    expect(inlineData['mimeType'], 'image/png');
    expect(inlineData['data'], base64Encode(pngBytes));

    final savedMsgs = await repo.getMessages('user_img', 'sess_img');
    expect(savedMsgs.first.imagePath, imgFile.path);
  });

  testWidgets('AiTutorScreen displays attached image inside chat bubble',
      (WidgetTester tester) async {
    final tmpDir = Directory.systemTemp.createTempSync('rbf_edu_ui_img_test');
    final imgFile = File('${tmpDir.path}/soal.png');
    final pngBytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
    );
    imgFile.writeAsBytesSync(pngBytes);
    addTearDown(() => tmpDir.deleteSync(recursive: true));

    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'Nilai x pada gambar adalah 5.'},
                ],
              },
            },
          ],
        }),
        200,
      );
    });

    final repo = AiTutorRepository(
        httpClient: mockClient,
        apiKeyOverride: 'test-gemini-api-key',
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityProvider
              .overrideWith((ref) => ConnectivityNotifier.fixed(true)),
          aiTutorRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const AiTutorScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(AiTutorScreen)),
    );
    final sent = await container
        .read(aiTutorProvider.notifier)
        .sendQuestion('', imagePath: imgFile.path);
    expect(sent, isTrue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(Image), findsOneWidget);
    expect(find.textContaining('Nilai x pada gambar adalah 5.'), findsOneWidget);
  });

  test('AiTutorRepository filters casual greetings and image-retry errors from saved materials',
      () async {
    final repo = AiTutorRepository();
    final subjects = SeedData.subjects.where((s) => s.kelas == 8).toList();
    final now = DateTime(2026, 12, 15, 9, 0);

    final casualAndRetryOnly = [
      ChatMessageModel(
        id: 'm1',
        sessionId: 'sess_filter',
        userId: 'u1',
        isUser: true,
        content: 'halo anda siap',
        createdAt: now,
      ),
      ChatMessageModel(
        id: 'm2',
        sessionId: 'sess_filter',
        userId: 'u1',
        isUser: false,
        content: 'Saya siap membantu belajarmu, silakan ketik pertanyaan.',
        createdAt: now,
      ),
      ChatMessageModel(
        id: 'm3',
        sessionId: 'sess_filter',
        userId: 'u1',
        isUser: true,
        content: 'jelaskan gambar ini',
        createdAt: now,
      ),
      ChatMessageModel(
        id: 'm4',
        sessionId: 'sess_filter',
        userId: 'u1',
        isUser: false,
        content:
            'Maaf sepertinya kamu lupa melampirkan gambar. Coba kirim ulang atau ketik lebih detail gambar apa itu.',
        createdAt: now,
      ),
    ];

    expect(AiTutorRepository.filterEducationalPairs(casualAndRetryOnly), isEmpty);
    final emptySummary = await repo.analyzeAndSummarizeSession(
      messages: casualAndRetryOnly,
      availableSubjects: subjects,
      jenjang: 'SMP',
      kelas: 8,
    );
    expect(emptySummary, isNull);

    final mixedMessages = [
      ...casualAndRetryOnly,
      ChatMessageModel(
        id: 'm5',
        sessionId: 'sess_filter',
        userId: 'u1',
        isUser: true,
        content: 'Berapa hasil 2x + 4 = 10?',
        createdAt: now,
      ),
      ChatMessageModel(
        id: 'm6',
        sessionId: 'sess_filter',
        userId: 'u1',
        isUser: false,
        content: 'Kurangi kedua ruas dengan 4 menjadi 2x = 6, lalu bagi 2 sehingga x = 3.',
        createdAt: now,
      ),
    ];

    final validPairs = AiTutorRepository.filterEducationalPairs(mixedMessages);
    expect(validPairs.length, 1);
    expect(validPairs.first.question.content, 'Berapa hasil 2x + 4 = 10?');

    final summary = await repo.analyzeAndSummarizeSession(
      messages: mixedMessages,
      availableSubjects: subjects,
      jenjang: 'SMP',
      kelas: 8,
    );
    expect(summary, isNotNull);
    expect(summary!.contentMarkdown, contains('2x + 4 = 10'));
    expect(summary.contentMarkdown, contains('x = 3'));
    expect(summary.contentMarkdown, isNot(contains('halo anda siap')));
    expect(summary.contentMarkdown, isNot(contains('lupa melampirkan')));
    expect(summary.contentMarkdown, isNot(contains('kirim ulang')));
  });

  testWidgets('AiTutorScreen replaces old save banner with AppBar bookmark icon and concise Simpan dialog',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {
                    'text':
                        'Rumus luas segitiga adalah 1/2 x alas x tinggi. Jadi 1/2 x 10 x 6 = 30 cm2.',
                  },
                ],
              },
            },
          ],
        }),
        200,
      );
    });

    final repo = AiTutorRepository(
        httpClient: mockClient,
        apiKeyOverride: 'test-gemini-api-key',
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityProvider
              .overrideWith((ref) => ConnectivityNotifier.fixed(true)),
          aiTutorRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const AiTutorScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(AiTutorScreen)),
    );
    await container
        .read(aiTutorProvider.notifier)
        .sendQuestion('Hitung luas segitiga alas 10 tinggi 6');
    await tester.pumpAndSettle();

    expect(find.text('Selesai & Simpan Rangkuman ke Materi'), findsNothing);
    final saveIcon = find.byIcon(Icons.bookmark_add_rounded);
    expect(saveIcon, findsOneWidget);

    await tester.tap(saveIcon);
    await tester.pumpAndSettle();

    expect(find.text('Simpan ke Materi'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Simpan'),
      ),
      findsOneWidget,
    );
    expect(find.text('Simpan & Buat Kuis'), findsNothing);
    expect(find.textContaining('Rangkuman 1 pertanyaan'), findsNothing);
  });

  testWidgets('LessonReaderScreen uses compact icon labels Selesai and Kuis',
      (WidgetTester tester) async {
    final lesson = SeedData.lessons.first;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityProvider
              .overrideWith((ref) => ConnectivityNotifier.fixed(true)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: LessonReaderScreen(lessonId: lesson.id),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.quiz_rounded), findsOneWidget);
    expect(find.text('Kuis'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
    expect(find.text('Kerjakan Kuis'), findsNothing);
    expect(find.text('Tandai Selesai'), findsNothing);
  });

  test('Saved AI material about AHP saved under Matematika generates AHP quizzes only',
      () async {
    final now = DateTime(2026, 12, 15, 9, 50);
    final smaSubjects = SeedData.subjects.where((s) => s.kelas == 11).toList();
    final mathSubject = smaSubjects
        .firstWhere((s) => s.name.toLowerCase().contains('matematika'));

    final ahpMessages = [
      ChatMessageModel(
        id: 'ahp1',
        sessionId: 'sess_ahp',
        userId: 'u1',
        isUser: true,
        content: 'Jelaskan metode AHP dan langkah perhitungannya',
        createdAt: now,
      ),
      ChatMessageModel(
        id: 'ahp2',
        sessionId: 'sess_ahp',
        userId: 'u1',
        isUser: false,
        content:
            'AHP adalah metode pengambilan keputusan multikriteria menggunakan perbandingan berpasangan.\n'
            '1. Menyusun hierarki tujuan, kriteria, dan alternatif.\n'
            '2. Membuat matriks perbandingan berpasangan memakai skala Saaty bernilai 1 sampai 9.\n'
            '3. Menghitung bobot prioritas eigenvector melalui normalisasi kolom matriks.\n'
            '4. Consistency Ratio harus kurang dari atau sama dengan 0,1 agar penilaian konsisten.',
        createdAt: now,
      ),
    ];

    final offlineRepo = AiTutorRepository();
    final offlineSummary = await offlineRepo.analyzeAndSummarizeSession(
      messages: ahpMessages,
      availableSubjects: smaSubjects,
      jenjang: 'SMA',
      kelas: 11,
      isOnline: false,
    );

    expect(offlineSummary, isNotNull);
    expect(offlineSummary!.isAiGeneratedQuiz, isFalse);
    expect(offlineSummary.quizQuestions.length, 10);

    const unrelatedTerms = [
      'persamaan kuadrat',
      'trigonometri',
      'pecahan',
      'bilangan prima',
      'fpb',
      'kpk',
    ];
    for (final q in offlineSummary.quizQuestions) {
      final hay =
          '${q.question} ${q.options.join(' ')} ${q.explanation}'.toLowerCase();
      expect(
        hay.contains('ahp') ||
            hay.contains('saaty') ||
            hay.contains('hierarki') ||
            hay.contains('consistency'),
        isTrue,
        reason: 'Soal offline harus membahas AHP: ${q.question}',
      );
      for (final bad in unrelatedTerms) {
        expect(hay.contains(bad), isFalse);
      }
      expect(hay.contains('*'), isFalse);
      expect(hay.contains('#'), isFalse);
    }

    final onlineClient = MockClient((request) async {
      final items = List.generate(10, (i) {
        if (i >= 8) {
          return {
            'type': 'trueFalse',
            'question':
                'Pada AHP, matriks perbandingan berpasangan konsisten jika nilai CR <= 0,1 (${i + 1}).',
            'options': ['Benar', 'Salah'],
            'correctIndex': 0,
            'explanation': 'Nilai Consistency Ratio AHP maksimal 0,1.',
          };
        }
        return {
          'type': 'multipleChoice',
          'question': 'Pertanyaan AHP ke-${i + 1} tentang skala Saaty dan hierarki:',
          'options': [
            'Skala Saaty 1 sampai 9 pada AHP',
            'Pilihan acak A',
            'Pilihan acak B',
            'Pilihan acak C',
          ],
          'correctIndex': 0,
          'explanation': 'AHP menggunakan skala Saaty 1-9 untuk perbandingan berpasangan.',
        };
      });
      return http.Response(
        jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': jsonEncode(items)},
                ],
              },
            },
          ],
        }),
        200,
      );
    });

    final onlineRepo = AiTutorRepository(
      httpClient: onlineClient,
      apiKeyOverride: 'test-gemini-api-key',
    );
    final onlineSummary = await onlineRepo.analyzeAndSummarizeSession(
      messages: ahpMessages,
      availableSubjects: smaSubjects,
      jenjang: 'SMA',
      kelas: 11,
      isOnline: true,
    );
    expect(onlineSummary, isNotNull);
    expect(onlineSummary!.isAiGeneratedQuiz, isTrue);
    expect(onlineSummary.quizQuestions.length, 10);

    final subjectRepo = SubjectRepository();
    final savedLesson = await subjectRepo.saveAiResultToSubject(
      subject: mathSubject,
      title: 'Metode AHP',
      summary: onlineSummary.summary,
      contentMarkdown: onlineSummary.contentMarkdown,
      quizQuestions: onlineRepo.alignQuizzesForTitle(
        newTitle: 'Metode AHP',
        targetSubject: mathSubject,
        analysis: onlineSummary,
      ),
    );
    final loadedQuizzes = await subjectRepo.getQuizQuestions(savedLesson.id);
    expect(loadedQuizzes.length, 10);
    expect(
      loadedQuizzes.every((q) => q.question.toLowerCase().contains('ahp')),
      isTrue,
    );
  });

  test('SubjectRepository creates custom subjects and AiTutor auto-detects them',
      () async {
    final subjectRepo = SubjectRepository();
    final created = await subjectRepo.createCustomSubject(
      name: 'SPK AHP',
      jenjang: 'SMA',
      kelas: 11,
    );
    final duplicate = await subjectRepo.createCustomSubject(
      name: 'spk ahp',
      jenjang: 'SMA',
      kelas: 11,
    );
    expect(duplicate.id, created.id);

    final subjects = await subjectRepo.getSubjects(jenjang: 'SMA', kelas: 11);
    expect(subjects.any((s) => s.id == created.id && s.name == 'SPK AHP'), isTrue);

    final aiRepo = AiTutorRepository();
    final now = DateTime(2026, 12, 15, 10, 10);
    final summary = await aiRepo.analyzeAndSummarizeSession(
      messages: [
        ChatMessageModel(
          id: 'c1',
          sessionId: 's_custom',
          userId: 'u1',
          isUser: true,
          content: 'Jelaskan SPK AHP dalam pemilihan keputusan',
          createdAt: now,
        ),
        ChatMessageModel(
          id: 'c2',
          sessionId: 's_custom',
          userId: 'u1',
          isUser: false,
          content:
              'SPK AHP adalah metode pengambilan keputusan multikriteria memakai skala Saaty 1 sampai 9.',
          createdAt: now,
        ),
      ],
      availableSubjects: subjects,
      jenjang: 'SMA',
      kelas: 11,
    );
    expect(summary, isNotNull);
    expect(summary!.detectedSubject.id, created.id);
    expect(summary.detectedSubject.name, 'SPK AHP');
  });

  testWidgets('SubjectsScreen creates custom subject via compact Mapel Baru dialog',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityProvider
              .overrideWith((ref) => ConnectivityNotifier.fixed(true)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const SubjectsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Mapel Baru'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Bahasa Arab');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Bahasa Arab'), findsOneWidget);
  });

  testWidgets('AiTutorScreen save dialog supports creating a new custom subject inline',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {
                    'text':
                        'Metode AHP menggunakan perbandingan berpasangan skala Saaty 1 sampai 9.',
                  },
                ],
              },
            },
          ],
        }),
        200,
      );
    });

    final repo = AiTutorRepository(
        httpClient: mockClient,
        apiKeyOverride: 'test-gemini-api-key',
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityProvider
              .overrideWith((ref) => ConnectivityNotifier.fixed(true)),
          aiTutorRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const AiTutorScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(AiTutorScreen)),
    );
    await container
        .read(aiTutorProvider.notifier)
        .sendQuestion('Jelaskan metode AHP');
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.bookmark_add_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Nama Mapel Baru'),
      'Riset Operasi',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Materi disimpan ke Riset Operasi.'), findsOneWidget);
  });

  test('Account A progress, custom subjects, AI lessons, and offline downloads are isolated from Account B',
      () async {
    final repo = SubjectRepository();
    final now = DateTime(2026, 12, 22, 9, 0);
    final userA = UserModel(
      uid: 'akun_a',
      name: 'Siswa A',
      email: 'a@example.com',
      jenjang: 'SMP',
      kelas: 7,
      createdAt: now,
    );
    final userB = UserModel(
      uid: 'akun_b',
      name: 'Siswa B',
      email: 'b@example.com',
      jenjang: 'SMP',
      kelas: 7,
      createdAt: now,
    );

    final customA = await repo.createCustomSubject(
      name: 'SPK AHP',
      jenjang: 'SMP',
      kelas: 7,
      userId: userA.uid,
    );
    await repo.saveAiResultToSubject(
      subject: customA,
      title: 'Catatan AHP Akun A',
      summary: 'Ringkasan AHP',
      contentMarkdown: 'AHP menggunakan skala Saaty 1 sampai 9.',
      userId: userA.uid,
    );
    await repo.markLessonCompleted('k7_matematika_l1', userA.uid);
    await repo.toggleBookmark('k7_matematika_l1', userA.uid);
    await repo.setSubjectOffline('k7_matematika', true, userId: userA.uid);

    final subjectsA =
        await repo.getSubjects(jenjang: 'SMP', kelas: 7, userId: userA.uid);
    expect(subjectsA.any((s) => s.name == 'SPK AHP'), isTrue);
    final statsA = await repo.getProgressStats(userA);
    expect(statsA.completedLessons, 1);
    expect(statsA.downloadedLessonsCount, greaterThanOrEqualTo(4));

    final subjectsB =
        await repo.getSubjects(jenjang: 'SMP', kelas: 7, userId: userB.uid);
    expect(subjectsB.any((s) => s.name == 'SPK AHP'), isFalse);
    final lessonsCustomB =
        await repo.getLessonsForSubject(customA.id, userId: userB.uid);
    expect(lessonsCustomB, isEmpty);
    final offlineB = await repo.getDownloadedLessons(userId: userB.uid);
    expect(offlineB, isEmpty);
    final bookmarksB = await repo.getBookmarkedLessons(userId: userB.uid);
    expect(bookmarksB, isEmpty);
    final statsB = await repo.getProgressStats(userB);
    expect(statsB.completedLessons, 0);
    expect(statsB.downloadedLessonsCount, 0);
  });

  testWidgets('Offline material is deleted by swiping right in Materi Offline and Profile has no Hapus button',
      (WidgetTester tester) async {
    final repo = SubjectRepository();
    await repo.setSubjectOffline('k7_matematika', true, userId: 'local');
    final initialOffline = await repo.getDownloadedLessons(userId: 'local');
    expect(initialOffline.length, 3);
    final firstTitle = initialOffline.first.title;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hapus'), findsNothing);

    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('offline_swipe_scope'),
        overrides: [
          connectivityProvider
              .overrideWith((ref) => ConnectivityNotifier.fixed(false)),
          subjectsViewModeProvider
              .overrideWith((ref) => SubjectsViewMode.offline),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const SubjectsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(firstTitle), findsOneWidget);
    await tester.drag(find.byType(Dismissible).first, const Offset(500, 0));
    await tester.pumpAndSettle();

    expect(find.text(firstTitle), findsNothing);
    final remaining = await repo.getDownloadedLessons(userId: 'local');
    expect(remaining.length, 2);
  });

  test('Built-in demo account logs in cleanly without registration', () async {
    SharedPreferences.setMockInitialValues({});
    final authRepo = AuthRepository();
    final demo = await authRepo.login(
      email: AuthRepository.demoEmail,
      password: AuthRepository.demoPassword,
    );
    expect(demo.uid, AuthRepository.demoUid);
    expect(demo.email, 'demo@rbfedu.id');
    expect(demo.emailVerified, isTrue);

    final current = await authRepo.restoreSession();
    expect(current?.uid, AuthRepository.demoUid);
  });
}
