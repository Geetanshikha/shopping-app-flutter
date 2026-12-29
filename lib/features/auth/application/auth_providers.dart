import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_route_memory.dart';
import '../data/auth_repository.dart';
import '../domain/auth_session.dart';
import '../domain/auth_user.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthState {
  const AuthState({
    this.session,
    this.isLoading = false,
    this.errorMessage,
    this.profile,
    this.isProfileLoading = false,
    this.profileErrorMessage,
  });

  final AuthSession? session;
  final bool isLoading;
  final String? errorMessage;
  final AuthUser? profile;
  final bool isProfileLoading;
  final String? profileErrorMessage;

  bool get isAuthenticated => session != null;

  AuthState copyWith({
    AuthSession? session,
    bool? isLoading,
    String? errorMessage,
    AuthUser? profile,
    bool? isProfileLoading,
    String? profileErrorMessage,
    bool clearError = false,
    bool clearProfileError = false,
  }) {
    return AuthState(
      session: session ?? this.session,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      profile: profile ?? this.profile,
      isProfileLoading: isProfileLoading ?? this.isProfileLoading,
      profileErrorMessage: clearProfileError
          ? null
          : profileErrorMessage ?? this.profileErrorMessage,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final session = await ref.read(authRepositoryProvider).login(
            email: email,
            password: password,
          );
      state = AuthState(session: session);
      return true;
    } catch (error) {
      state = AuthState(
        errorMessage: AuthRepository.toAuthException(error).message,
      );
      return false;
    }
  }

  Future<bool> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final session = await ref.read(authRepositoryProvider).signup(
            name: name,
            email: email,
            password: password,
          );

      state = AuthState(session: session);
      return true;
    } catch (error) {
      state = AuthState(
        errorMessage: AuthRepository.toAuthException(error).message,
      );
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await ref.read(authRepositoryProvider).logout();
    } finally {
      state = const AuthState();
      await AppRouteMemory.clear();
    }
  }

  Future<bool> restoreSession() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final session = await ref.read(authRepositoryProvider).restoreSession();
    if (session == null) {
      state = const AuthState();
      return false;
    }
    state = AuthState(session: session);
    return true;
  }

  Future<AuthUser?> getCurrentUser() async {
    state = state.copyWith(
      isProfileLoading: true,
      clearProfileError: true,
    );

    try {
      final profile = await ref.read(authRepositoryProvider).getCurrentUser();
      state = state.copyWith(
        profile: profile,
        isProfileLoading: false,
      );
      return profile;
    } catch (error) {
      state = state.copyWith(
        isProfileLoading: false,
        profileErrorMessage: AuthRepository.toAuthException(error).message,
      );
      return null;
    }
  }
}
