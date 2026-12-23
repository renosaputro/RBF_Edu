import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'
    show EmailAuthProvider, FirebaseAuthException;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/services/mysql_api_service.dart';
import '../domain/user_model.dart';

class EmailNotVerifiedException implements Exception {
  final String email;
  EmailNotVerifiedException(this.email);

  @override
  String toString() =>
      'Email $email belum dikonfirmasi. Periksa kotak masuk atau folder spam emailmu.';
}

class AuthRepository {
  static const String demoEmail = 'demo@rbfedu.id';
  static const String demoPassword = 'demo1234';
  static const String demoUid = 'demo_rbf_edu_user';

  final _uuid = const Uuid();

  static bool isTransientFirebaseAuthError(FirebaseAuthException e) {
    final code = e.code.toLowerCase();
    if (code == 'network-request-failed') return true;

    if (code == 'internal-error' || code == 'unknown') {
      final msg = (e.message ?? '').toLowerCase();
      const transientPatterns = [
        'connection reset',
        'reset by peer',
        'econnreset',
        'socketexception',
        'timed out',
        'timeout',
        'unable to resolve host',
        'failed to connect',
        'connection abort',
        'broken pipe',
        'unexpected end of stream',
        'network error',
      ];
      return transientPatterns.any(msg.contains);
    }
    return false;
  }

  static String mapFirebaseAuthException(FirebaseAuthException e) {
    if (isTransientFirebaseAuthError(e)) {
      return 'Koneksi ke server Firebase terputus (Connection reset). '
          'Pastikan internet aktif, matikan VPN/Proxy/Private DNS, atau '
          'lakukan Cold Boot pada Android Emulator lalu coba lagi.';
    }

    final code = e.code.toLowerCase();
    final msg = (e.message ?? '').toUpperCase();

    if (code == 'operation-not-allowed' ||
        msg.contains('CONFIGURATION_NOT_FOUND') ||
        msg.contains('OPERATION_NOT_ALLOWED')) {
      return 'Metode masuk Email/Password belum diaktifkan di Firebase Console '
          '(Authentication > Sign-in method).';
    }

    switch (code) {
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk atau gunakan Lupa Sandi.';
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Tunggu beberapa saat lalu coba lagi.';
      case 'requires-recent-login':
        return 'Sesi keamanan habis. Silakan keluar lalu masuk kembali.';
      default:
        return 'Gagal memproses autentikasi (${e.code}). Silakan coba lagi.';
    }
  }

  static Future<T> runWithAuthRetry<T>(
    Future<T> Function() action, {
    int maxAttempts = 3,
    Duration initialDelay = const Duration(milliseconds: 600),
  }) async {
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        return await action();
      } on FirebaseAuthException catch (e) {
        final canRetry =
            attempt < maxAttempts && isTransientFirebaseAuthError(e);
        if (canRetry) {
          await Future<void>.delayed(initialDelay * attempt);
          continue;
        }
        throw Exception(mapFirebaseAuthException(e));
      }
    }
    throw Exception('Permintaan autentikasi gagal diproses.');
  }

  Future<Map<String, dynamic>> _readUsersMap() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefUsersJson);
    if (raw == null || raw.isEmpty) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> _saveUserToCache(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _readUsersMap();
    users[user.uid] = user.toMap();
    await prefs.setString(AppConstants.prefUsersJson, jsonEncode(users));
  }

  UserModel _mergeUsers(UserModel primary, UserModel secondary) {
    String? pickText(String? a, String? b) {
      if (a != null && a.trim().isNotEmpty) return a;
      if (b != null && b.trim().isNotEmpty) return b;
      return null;
    }

    return primary.copyWith(
      name: primary.name.trim().isNotEmpty ? primary.name : secondary.name,
      photoPath: pickText(primary.photoPath, secondary.photoPath),
      photoBase64: pickText(primary.photoBase64, secondary.photoBase64),
      bio: pickText(primary.bio, secondary.bio),
      schoolName: pickText(primary.schoolName, secondary.schoolName),
      city: pickText(primary.city, secondary.city),
      phone: pickText(primary.phone, secondary.phone),
      learningGoal: pickText(primary.learningGoal, secondary.learningGoal),
      emailVerified: primary.emailVerified || secondary.emailVerified,
      streakDays: primary.streakDays >= secondary.streakDays
          ? primary.streakDays
          : secondary.streakDays,
      totalStudyMinutes:
          primary.totalStudyMinutes >= secondary.totalStudyMinutes
              ? primary.totalStudyMinutes
              : secondary.totalStudyMinutes,
      xpPoints: primary.xpPoints >= secondary.xpPoints
          ? primary.xpPoints
          : secondary.xpPoints,
    );
  }

  Future<void> _syncUserToFirestore(UserModel user) async {
    final firestore = FirebaseService.instance.firestore;
    if (firestore == null) return;
    try {
      await firestore
          .collection('users')
          .doc(user.uid)
          .set(user.toFirestore(), SetOptions(merge: true))
          .timeout(const Duration(seconds: 6));
    } catch (_) {}
  }

  Future<UserModel?> _syncUserToMysql(
    UserModel user, {
    String? password,
  }) async {
    final mysql = MysqlApiService.instance;
    if (!mysql.isRemoteConfigured) return null;
    try {
      final res = await mysql.post('/api/users/sync-firebase', {
        ...user.toMap(),
        if (password != null && password.isNotEmpty) 'password': password,
      });
      if (res != null && res['token'] != null) {
        await mysql.saveToken(res['token'] as String);
      }
      if (res != null && res['user'] != null) {
        final remoteUser = UserModel.fromMap(res['user'] as Map<String, dynamic>);
        return _mergeUsers(user, remoteUser);
      }
    } catch (_) {}
    return null;
  }

  Future<UserModel?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final fbAuth = FirebaseService.instance.auth;
    final firestore = FirebaseService.instance.firestore;
    final mysql = MysqlApiService.instance;

    final fbUser = fbAuth?.currentUser;
    if (fbUser != null && !fbUser.emailVerified) {
      return null;
    }

    final uid = fbUser?.uid ?? prefs.getString(AppConstants.prefCurrentUserId);
    if (uid == null || uid.isEmpty) return null;

    UserModel? resolved;
    final users = await _readUsersMap();
    if (users.containsKey(uid)) {
      resolved = UserModel.fromMap(users[uid] as Map<String, dynamic>);
    }

    if (firestore != null) {
      try {
        final doc = await firestore
            .collection('users')
            .doc(uid)
            .get()
            .timeout(const Duration(seconds: 5));
        if (doc.exists && doc.data() != null) {
          final fsUser = UserModel.fromMap(doc.data()!);
          resolved = resolved == null ? fsUser : _mergeUsers(fsUser, resolved);
        }
      } catch (_) {}
    }

    if (mysql.isRemoteConfigured) {
      try {
        final token = await mysql.getToken();
        if (token != null) {
          final res = await mysql.get('/api/users/me');
          if (res != null && res['user'] != null) {
            final sqlUser = UserModel.fromMap(res['user'] as Map<String, dynamic>);
            resolved = resolved == null ? sqlUser : _mergeUsers(resolved, sqlUser);
          }
        } else if (resolved != null) {
          final synced = await _syncUserToMysql(resolved);
          if (synced != null) resolved = synced;
        }
      } catch (_) {}
    }

    if (resolved != null) {
      await _saveUserToCache(resolved);
    }
    return resolved;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail == demoEmail && password == demoPassword) {
      final cachedUsers = await _readUsersMap();
      UserModel demoUser;
      if (cachedUsers.containsKey(demoUid)) {
        demoUser =
            UserModel.fromMap(cachedUsers[demoUid] as Map<String, dynamic>);
      } else {
        demoUser = UserModel(
          uid: demoUid,
          name: 'Akun Demo RBF Edu',
          email: demoEmail,
          jenjang: 'SMA',
          kelas: 11,
          schoolName: 'SMA Negeri 1 Bandar Lampung',
          city: 'Bandar Lampung',
          learningGoal: 'Belajar mandiri dan persiapan ujian',
          emailVerified: true,
          createdAt: DateTime(2026, 1, 1),
        );
      }
      await _saveUserToCache(demoUser);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.prefCurrentUserId, demoUser.uid);
      return demoUser;
    }

    final mysql = MysqlApiService.instance;
    final fbAuth = FirebaseService.instance.auth;
    final firestore = FirebaseService.instance.firestore;

    if (fbAuth != null) {
      try {
        final cred = await runWithAuthRetry(
          () => fbAuth.signInWithEmailAndPassword(
            email: cleanEmail,
            password: password,
          ),
        );
        try {
          await runWithAuthRetry(() => cred.user!.reload(), maxAttempts: 2);
        } catch (_) {}

        final current = fbAuth.currentUser;
        if (current != null && !current.emailVerified) {
          try {
            await runWithAuthRetry(
              () => current.sendEmailVerification(),
              maxAttempts: 2,
            );
          } catch (_) {}
          throw EmailNotVerifiedException(cleanEmail);
        }

        final uid = cred.user!.uid;
        UserModel? user;
        if (firestore != null) {
          try {
            final doc = await firestore
                .collection('users')
                .doc(uid)
                .get()
                .timeout(const Duration(seconds: 5));
            if (doc.exists && doc.data() != null) {
              user = UserModel.fromMap(doc.data()!);
            }
          } catch (_) {}
        }
        final cachedUsers = await _readUsersMap();
        if (cachedUsers.containsKey(uid)) {
          final cached =
              UserModel.fromMap(cachedUsers[uid] as Map<String, dynamic>);
          user = user == null ? cached : _mergeUsers(user, cached);
        }
        user ??= UserModel(
          uid: uid,
          name: cred.user?.displayName ?? cleanEmail.split('@').first,
          email: cleanEmail,
          jenjang: 'SMP',
          kelas: 7,
          emailVerified: true,
          createdAt: DateTime.now(),
        );
        user = user.copyWith(emailVerified: true);

        final syncedMysql = await _syncUserToMysql(user, password: password);
        if (syncedMysql != null) {
          user = syncedMysql;
        }
        await _syncUserToFirestore(user);
        await _saveUserToCache(user);
        await _saveSession(user.uid);
        return await _refreshStreak(user);
      } catch (fbError) {
        if (fbError is EmailNotVerifiedException) rethrow;

        if (mysql.isRemoteConfigured) {
          try {
            final res = await mysql.post('/api/auth/login', {
              'email': cleanEmail,
              'password': password,
            });
            if (res != null && res['user'] != null) {
              await mysql.saveToken(res['token'] as String);
              var user =
                  UserModel.fromMap(res['user'] as Map<String, dynamic>);
              await _syncUserToFirestore(user);
              await _saveUserToCache(user);
              await _saveSession(user.uid);
              return await _refreshStreak(user);
            }
          } catch (_) {}
        }
        rethrow;
      }
    }

    if (mysql.isRemoteConfigured) {
      final res = await mysql.post('/api/auth/login', {
        'email': cleanEmail,
        'password': password,
      });
      if (res != null && res['user'] != null) {
        await mysql.saveToken(res['token'] as String);
        final user = UserModel.fromMap(res['user'] as Map<String, dynamic>);
        if (!user.emailVerified) {
          throw EmailNotVerifiedException(cleanEmail);
        }
        await _syncUserToFirestore(user);
        await _saveUserToCache(user);
        await _saveSession(user.uid);
        return await _refreshStreak(user);
      }
    }

    final users = await _readUsersMap();
    for (final entry in users.values) {
      final map = entry as Map<String, dynamic>;
      if ((map['email'] as String).toLowerCase() == cleanEmail) {
        final user = UserModel.fromMap(map);
        await _saveSession(user.uid);
        return await _refreshStreak(user);
      }
    }

    throw Exception('Email belum terdaftar atau kata sandi salah.');
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String jenjang,
    required int kelas,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final mysql = MysqlApiService.instance;
    final fbAuth = FirebaseService.instance.auth;

    String uid;
    bool verified = true;
    if (fbAuth != null) {
      final cred = await runWithAuthRetry(
        () => fbAuth.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        ),
      );
      if (cred.user != null) {
        try {
          await runWithAuthRetry(
            () => cred.user!.updateDisplayName(name.trim()),
            maxAttempts: 2,
          );
        } catch (_) {}
        try {
          await runWithAuthRetry(
            () => cred.user!.sendEmailVerification(),
            maxAttempts: 2,
          );
        } catch (_) {}
      }
      uid = cred.user!.uid;
      verified = cred.user?.emailVerified ?? false;
    } else {
      uid = 'user_${_uuid.v4()}';
    }

    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    var user = UserModel(
      uid: uid,
      name: name.trim(),
      email: cleanEmail,
      jenjang: jenjang,
      kelas: kelas,
      emailVerified: verified,
      streakDays: 1,
      lastStudyDate: today,
      totalStudyMinutes: 0,
      xpPoints: 0,
      createdAt: DateTime.now(),
    );

    if (mysql.isRemoteConfigured) {
      if (fbAuth != null) {

        try {
          final res = await mysql.post('/api/auth/register', {
            'uid': uid,
            'name': user.name,
            'email': cleanEmail,
            'password': password,
            'jenjang': jenjang,
            'kelas': kelas,
            'email_verified': verified ? 1 : 0,
          });
          if (res != null && res['token'] != null) {
            await mysql.saveToken(res['token'] as String);
          }
          if (res != null && res['user'] != null) {
            user = _mergeUsers(
              user,
              UserModel.fromMap(res['user'] as Map<String, dynamic>),
            );
          }
        } catch (_) {
          final synced = await _syncUserToMysql(user, password: password);
          if (synced != null) user = synced;
        }
      } else {
        final res = await mysql.post('/api/auth/register', {
          'uid': uid,
          'name': user.name,
          'email': cleanEmail,
          'password': password,
          'jenjang': jenjang,
          'kelas': kelas,
        });
        if (res != null && res['user'] != null) {
          await mysql.saveToken(res['token'] as String);
          user = UserModel.fromMap(res['user'] as Map<String, dynamic>);
        }
      }
    }

    await _saveUserToCache(user);
    await _syncUserToFirestore(user);
    if (user.emailVerified) {
      await _saveSession(user.uid);
    }
    return user;
  }

  Future<void> resendVerificationEmail({String? email}) async {
    final fbAuth = FirebaseService.instance.auth;
    final currentUser = fbAuth?.currentUser;
    if (currentUser != null) {
      await runWithAuthRetry(
        () => currentUser.sendEmailVerification(),
      );
      return;
    }
    final mysql = MysqlApiService.instance;
    if (mysql.isRemoteConfigured && email != null) {
      await mysql.post('/api/auth/resend-verification', {'email': email});
    }
  }

  Future<bool> checkEmailVerifiedAndRefresh() async {
    final fbAuth = FirebaseService.instance.auth;
    final currentUser = fbAuth?.currentUser;
    if (currentUser != null) {
      await runWithAuthRetry(
        () => currentUser.reload(),
        maxAttempts: 2,
      );
      return fbAuth?.currentUser?.emailVerified ?? false;
    }
    return true;
  }

  Future<void> sendPasswordReset(String email) async {
    final cleanEmail = email.trim().toLowerCase();
    final fbAuth = FirebaseService.instance.auth;
    if (fbAuth != null) {
      await runWithAuthRetry(
        () => fbAuth.sendPasswordResetEmail(email: cleanEmail),
      );
      return;
    }
    final mysql = MysqlApiService.instance;
    if (mysql.isRemoteConfigured) {
      await mysql.post('/api/auth/forgot-password', {'email': cleanEmail});
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final fbAuth = FirebaseService.instance.auth;
    final user = fbAuth?.currentUser;
    if (user != null) {
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await runWithAuthRetry(() => user.reauthenticateWithCredential(cred));
      await runWithAuthRetry(() => user.updatePassword(newPassword));
      final mysql = MysqlApiService.instance;
      if (mysql.isRemoteConfigured && (await mysql.getToken()) != null) {
        try {
          await mysql.post(
            '/api/auth/change-password',
            {
              'currentPassword': currentPassword,
              'newPassword': newPassword,
            },
            withAuth: true,
          );
        } catch (_) {}
      }
      return;
    }

    final mysql = MysqlApiService.instance;
    if (mysql.isRemoteConfigured) {
      await mysql.post(
        '/api/auth/change-password',
        {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
        withAuth: true,
      );
    }
  }

  Future<UserModel> updateProfile(UserModel updated) async {
    await _saveUserToCache(updated);
    await _saveSession(updated.uid);

    final fbAuth = FirebaseService.instance.auth;
    final currentFbUser = fbAuth?.currentUser;
    if (currentFbUser != null && currentFbUser.displayName != updated.name) {
      try {
        await currentFbUser
            .updateDisplayName(updated.name)
            .timeout(const Duration(seconds: 5));
      } catch (_) {}
    }

    final mysql = MysqlApiService.instance;
    if (mysql.isRemoteConfigured) {
      try {
        if (await mysql.getToken() == null) {
          await _syncUserToMysql(updated);
        } else {
          final res = await mysql.put('/api/users/me', updated.toMap());
          if (res == null) {
            await _syncUserToMysql(updated);
          }
        }
      } catch (_) {}
    }

    await _syncUserToFirestore(updated);
    return updated;
  }

  Future<void> logout() async {
    final fbAuth = FirebaseService.instance.auth;
    if (fbAuth != null) {
      await fbAuth.signOut();
    }
    await MysqlApiService.instance.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefCurrentUserId);
  }

  Future<void> _saveSession(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefCurrentUserId, uid);
  }

  Future<UserModel> _refreshStreak(UserModel user) async {
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    if (user.lastStudyDate == todayStr) return user;

    final yesterdayStr = DateFormat('yyyy-MM-dd')
        .format(DateTime.now().subtract(const Duration(days: 1)));
    final nextStreak =
        user.lastStudyDate == yesterdayStr ? user.streakDays + 1 : 1;

    final updated = user.copyWith(
      streakDays: nextStreak,
      lastStudyDate: todayStr,
    );
    return updateProfile(updated);
  }
}
