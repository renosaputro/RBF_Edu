import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_repository.dart';
import '../domain/user_model.dart';

class AuthState {
  final bool isLoading;
  final bool isInitialized;
  final UserModel? user;
  final String? errorMessage;
  final bool needsEmailVerification;
  final String? pendingEmail;

  const AuthState({
    this.isLoading = false,
    this.isInitialized = false,
    this.user,
    this.errorMessage,
    this.needsEmailVerification = false,
    this.pendingEmail,
  });

  bool get isAuthenticated => user != null && user!.emailVerified;

  AuthState copyWith({
    bool? isLoading,
    bool? isInitialized,
    UserModel? user,
    bool clearUser = false,
    String? errorMessage,
    bool clearError = false,
    bool? needsEmailVerification,
    String? pendingEmail,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      user: clearUser ? null : (user ?? this.user),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      needsEmailVerification:
          needsEmailVerification ?? this.needsEmailVerification,
      pendingEmail: pendingEmail ?? this.pendingEmail,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repo) : super(const AuthState());

  final AuthRepository _repo;

  Future<void> checkSession() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repo.restoreSession();
      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        user: user,
        clearUser: user == null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        clearUser: true,
        errorMessage: e.toString(),
      );
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      needsEmailVerification: false,
    );
    try {
      final user = await _repo.login(email: email, password: password);
      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        user: user,
        needsEmailVerification: false,
      );
      return true;
    } on EmailNotVerifiedException catch (e) {
      state = state.copyWith(
        isLoading: false,
        needsEmailVerification: true,
        pendingEmail: e.email,
        errorMessage: e.toString(),
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _cleanError(e),
      );
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String jenjang,
    required int kelas,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      needsEmailVerification: false,
    );
    try {
      final user = await _repo.register(
        name: name,
        email: email,
        password: password,
        jenjang: jenjang,
        kelas: kelas,
      );
      if (!user.emailVerified) {
        state = state.copyWith(
          isLoading: false,
          isInitialized: true,
          clearUser: true,
          needsEmailVerification: true,
          pendingEmail: user.email,
        );
        return false;
      }
      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        user: user,
        needsEmailVerification: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _cleanError(e),
      );
      return false;
    }
  }

  Future<bool> resendVerification() async {
    try {
      await _repo.resendVerificationEmail(email: state.pendingEmail);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: _cleanError(e));
      return false;
    }
  }

  Future<bool> checkEmailVerified() async {
    try {
      return await _repo.checkEmailVerifiedAndRefresh();
    } catch (_) {
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repo.sendPasswordReset(email);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _cleanError(e),
      );
      return false;
    }
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _repo.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return null;
    } catch (e) {
      return _cleanError(e);
    }
  }

  Future<String?> updateUserProfile(UserModel updated) async {
    try {
      final saved = await _repo.updateProfile(updated);
      state = state.copyWith(user: saved);
      return null;
    } catch (e) {
      return _cleanError(e);
    }
  }

  Future<void> addStudyReward({required int minutes, required int xp}) async {
    final current = state.user;
    if (current == null) return;
    final updated = current.copyWith(
      totalStudyMinutes: current.totalStudyMinutes + minutes,
      xpPoints: current.xpPoints + xp,
    );
    await updateUserProfile(updated);
  }

  Future<void> logout() async {
    await _repo.logout();
    state = state.copyWith(
      clearUser: true,
      clearError: true,
      needsEmailVerification: false,
    );
  }

  String _cleanError(Object e) {
    if (e is FirebaseAuthException) {
      return AuthRepository.mapFirebaseAuthException(e);
    }
    return e.toString().replaceFirst('Exception: ', '');
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});
