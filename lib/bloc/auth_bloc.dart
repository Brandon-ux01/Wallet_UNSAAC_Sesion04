import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';
import '../domain/auth_user.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested(this.email, this.password);
  final String email;
  final String password;
  @override
  List<Object?> get props => [email];
}

class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested(this.email, this.password);
  final String email;
  final String password;
  @override
  List<Object?> get props => [email];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user, {this.message});
  final AuthUser user;
  final String? message;
  @override
  List<Object?> get props => [user, message];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({this.message});
  final String? message;
  @override
  List<Object?> get props => [message];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this.repository) : super(const AuthInitial()) {
    on<AuthStarted>((event, emit) async {
      await emit.forEach<AuthUser?>(
        repository.authStateChanges,
        onData: (user) => user == null
            ? const AuthUnauthenticated()
            : AuthAuthenticated(user),
        onError: (error, stackTrace) =>
            const AuthUnauthenticated(message: 'No se pudo recuperar la sesión.'),
      );
    });

    on<AuthLoginRequested>((event, emit) async {
      emit(const AuthLoading());
      try {
        await repository.login(event.email, event.password);
      } catch (error) {
        emit(AuthUnauthenticated(message: error.toString()));
      }
    });

    on<AuthRegisterRequested>((event, emit) async {
      emit(const AuthLoading());
      try {
        await repository.register(event.email, event.password);
      } catch (error) {
        emit(AuthUnauthenticated(message: error.toString()));
      }
    });

    on<AuthLogoutRequested>((event, emit) async {
      final current = state;
      if (current is AuthAuthenticated) {
        emit(const AuthLoading());
        try {
          await repository.logout();
          emit(const AuthUnauthenticated());
        } catch (error) {
          emit(AuthAuthenticated(current.user, message: error.toString()));
        }
      }
    });
  }

  final AuthRepository repository;
}
