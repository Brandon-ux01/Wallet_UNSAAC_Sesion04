import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../domain/auth_failure.dart';
import '../domain/auth_user.dart';

abstract interface class AuthRepository {
  Stream<AuthUser?> get authStateChanges;
  Future<AuthUser> login(String email, String password);
  Future<AuthUser> register(String email, String password);
  Future<void> logout();
  Future<void> resetPassword(String email);
}

AuthUser _mapUser(User u) => AuthUser(
      uid: u.uid,
      email: u.email ?? '',
      displayName: u.displayName,
    );

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository([FirebaseAuth? auth])
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Stream<AuthUser?> get authStateChanges =>
      _auth.authStateChanges().map((u) => u == null ? null : _mapUser(u));

  @override
  Future<AuthUser> login(String email, String password) async {
    try {
      final c = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (c.user == null) {
        throw const AuthException(
          AuthFailureReason.unknown,
          'No se recibió el usuario.',
        );
      }
      return _mapUser(c.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        AuthFailureReason.unknown,
        AuthMessages.forCode(e.code, registering: false),
      );
    }
  }

  @override
  Future<AuthUser> register(String email, String password) async {
    try {
      final c = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (c.user == null) {
        throw const AuthException(
          AuthFailureReason.unknown,
          'No se recibió el usuario.',
        );
      }
      return _mapUser(c.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        AuthFailureReason.unknown,
        AuthMessages.forCode(e.code, registering: true),
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        AuthFailureReason.unknown,
        AuthMessages.forCode(e.code, registering: false),
      );
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        AuthFailureReason.unknown,
        AuthMessages.forCode(e.code, registering: false),
      );
    }
  }
}

class InMemoryAuthRepository implements AuthRepository {
  final _controller = StreamController<AuthUser?>.broadcast();
  AuthUser? _current;
  final Map<String, String> _accounts = {
    'estudiante@unsaac.edu.pe': 'wallet123',
  };

  @override
  Stream<AuthUser?> get authStateChanges async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<AuthUser> login(String email, String password) async {
    final e = email.trim().toLowerCase();
    if (_accounts[e] != password) {
      throw const AuthException(
        AuthFailureReason.wrongPassword,
        'Correo o contraseña incorrectos.',
      );
    }
    _current = AuthUser(
      uid: 'local-${e.hashCode}',
      email: e,
      displayName: 'Estudiante UNSAAC',
    );
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<AuthUser> register(String email, String password) async {
    final e = email.trim().toLowerCase();
    if (!e.contains('@')) {
      throw const AuthException(
        AuthFailureReason.invalidEmail,
        'Ingresa un correo válido.',
      );
    }
    if (password.length < 6) {
      throw const AuthException(
        AuthFailureReason.weakPassword,
        'La contraseña debe tener al menos 6 caracteres.',
      );
    }
    if (_accounts.containsKey(e)) {
      throw const AuthException(
        AuthFailureReason.emailAlreadyInUse,
        'Este correo ya tiene una cuenta.',
      );
    }
    _accounts[e] = password;
    _current = AuthUser(
      uid: 'local-${e.hashCode}',
      email: e,
      displayName: 'Estudiante UNSAAC',
    );
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<void> logout() async {
    _current = null;
    _controller.add(null);
  }

  @override
  Future<void> resetPassword(String email) async {
    final e = email.trim().toLowerCase();
    if (!_accounts.containsKey(e)) {
      throw const AuthException(
        AuthFailureReason.unknown,
        'No existe una cuenta con ese correo.',
      );
    }
  }
}
