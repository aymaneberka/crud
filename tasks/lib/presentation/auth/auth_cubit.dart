import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/user.dart';
import '../../domain/repositories/auth_repository.dart';

enum AuthStatus { initial, loading, authenticated, error, loggedOut }

class AuthState extends Equatable {
  final AuthStatus status;
  final User? user;
  final String? token;
  final String? error;
  final bool rememberMe;

  const AuthState({
    required this.status,
    this.user,
    this.token,
    this.error,
    this.rememberMe = false,
  });

  factory AuthState.initial() => const AuthState(status: AuthStatus.initial);

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? token,
    String? error,
    bool? rememberMe,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      token: token ?? this.token,
      error: error,
      rememberMe: rememberMe ?? this.rememberMe,
    );
  }

  bool get isAuthenticated => status == AuthStatus.authenticated;

  @override
  List<Object?> get props => [status, user, token, error, rememberMe];
}

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;

  AuthCubit(this.repository) : super(AuthState.initial());

  Future<void> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading, rememberMe: rememberMe));
    try {
      final user = await repository.login(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          token: repository.getToken(),
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: AuthStatus.error, error: e.toString()));
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading, rememberMe: rememberMe));
    try {
      final user = await repository.register(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          token: repository.getToken(),
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: AuthStatus.error, error: e.toString()));
    }
  }

  Future<void> loadUserFromPrefs() async {
    if (repository.shouldAutoLogin()) {
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          token: repository.getToken(),
        ),
      );
    } else {
      emit(state.copyWith(status: AuthStatus.loggedOut));
    }
  }

  Future<void> logout() async {
    await repository.logout();
    emit(AuthState.initial().copyWith(status: AuthStatus.loggedOut));
  }
}
